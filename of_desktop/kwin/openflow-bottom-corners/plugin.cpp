// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// KWin effect that rounds only the bottom corners of foreign application
// windows. KWin 6 already knows how to clip a whole frame to four independent
// corner radii, so use that instead of rewriting the scene shader. The OpenFlow
// title bar draws its own rounded upper corners; the window frame only needs
// its two lower corners curved.

#include <QSet>

#include <effect/effect.h>
#include <effect/effecthandler.h>
#include <effect/effectwindow.h>
#include <window.h>

namespace OpenFlow
{
class BottomCornersEffect final : public KWin::Effect
{
    Q_OBJECT

public:
    BottomCornersEffect()
    {
        connect(KWin::effects, &KWin::EffectsHandler::windowAdded,
                this, &BottomCornersEffect::windowAdded);
        connect(KWin::effects, &KWin::EffectsHandler::windowDeleted,
                this, &BottomCornersEffect::windowDeleted);

        const auto windows = KWin::effects->stackingOrder();
        for (KWin::EffectWindow *window : windows) {
            windowAdded(window);
        }
    }

    ~BottomCornersEffect() override
    {
        // An unloaded effect must not leave its window shape behind.
        for (KWin::EffectWindow *window : m_rounded) {
            if (!window || !window->window()) {
                continue;
            }
            m_applying.insert(window);
            window->window()->setBorderRadius(KWin::BorderRadius());
            m_applying.remove(window);
        }
    }

private Q_SLOTS:
    void windowAdded(KWin::EffectWindow *window)
    {
        if (!window) {
            return;
        }

        // The internal Window may not exist yet when the effect is loaded, so
        // reapply on every state change that can create or override the radius.
        connect(window, &KWin::EffectWindow::windowMaximizedStateChanged,
                this, [this](KWin::EffectWindow *w, bool, bool) { apply(w); });
        connect(window, &KWin::EffectWindow::windowFullScreenChanged,
                this, [this](KWin::EffectWindow *w) { apply(w); });
        connect(window, &KWin::EffectWindow::windowDecorationChanged,
                this, [this](KWin::EffectWindow *w) { apply(w); });
        connect(window, &KWin::EffectWindow::windowFrameGeometryChanged,
                this, [this](KWin::EffectWindow *w, const KWin::RectF &) { apply(w); });

        if (KWin::Window *internal = window->window()) {
            connect(internal, &KWin::Window::borderRadiusChanged,
                    this, [this, window]() { apply(window); });
        }
        apply(window);
    }

    void windowDeleted(KWin::EffectWindow *window)
    {
        m_applying.remove(window);
        m_rounded.remove(window);
    }

    void apply(KWin::EffectWindow *window)
    {
        KWin::Window *internal = window ? window->window() : nullptr;
        if (!internal || m_applying.contains(window)) {
            return;
        }

        const auto geometry = window->frameGeometry();
        const bool round = window->isNormalWindow() && window->isManaged()
            && window->hasDecoration() && !window->isFullScreen()
            && internal->maximizeMode() == KWin::MaximizeRestore
            && geometry.width() > cornerRadius * 2
            && geometry.height() > cornerRadius * 2;

        const KWin::BorderRadius wanted = round
            ? KWin::BorderRadius(0, 0, cornerRadius, cornerRadius)
            : KWin::BorderRadius();
        if (internal->borderRadius() == wanted) {
            return;
        }

        // setBorderRadius() emits borderRadiusChanged; suppress our own signal
        // handler while writing so we never recurse.
        m_applying.insert(window);
        internal->setBorderRadius(wanted);
        m_applying.remove(window);

        if (round) {
            m_rounded.insert(window);
        } else {
            m_rounded.remove(window);
        }
    }

private:
    static constexpr qreal cornerRadius = 12;
    QSet<KWin::EffectWindow *> m_applying;
    QSet<KWin::EffectWindow *> m_rounded;
};

KWIN_EFFECT_FACTORY_SUPPORTED(BottomCornersEffect, "metadata.json", return true;)
} // namespace OpenFlow

#include "plugin.moc"
