// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 lnxperson and mohamadaltailouny-ux
//
// KWin effect that rounds only the bottom corners of foreign application
// windows. The title bar keeps the square lower edge drawn by the OpenFlow
// decoration; this effect leaves the top half alone and clips just the two
// lower corners of the window frame.

#include <QByteArray>
#include <QSet>
#include <QVector2D>
#include <memory>

#include <effect/effect.h>
#include <effect/effecthandler.h>
#include <effect/effectwindow.h>
#include <effect/offscreeneffect.h>
#include <opengl/glshader.h>
#include <opengl/glshadermanager.h>

namespace
{
constexpr int cornerRadius = 12;

// position0 is the quad position in frame coordinates. KWin's window textures
// are premultiplied, so scaling every channel by the same alpha keeps the
// antialiased edge correct.
const QByteArray fragmentShader = R"(#version 140
uniform sampler2D sampler;
uniform vec2 windowSize;

in vec2 texcoord0;
in vec2 position0;
out vec4 fragColor;

void main()
{
    vec4 texel = texture(sampler, texcoord0);
    float radius = 12.0;
    vec2 point = position0;
    float alpha = 1.0;

    if (point.x < radius && point.y > windowSize.y - radius) {
        vec2 center = vec2(radius, windowSize.y - radius);
        alpha = clamp(radius - distance(point, center) + 0.5, 0.0, 1.0);
    } else if (point.x > windowSize.x - radius && point.y > windowSize.y - radius) {
        vec2 center = vec2(windowSize.x - radius, windowSize.y - radius);
        alpha = clamp(radius - distance(point, center) + 0.5, 0.0, 1.0);
    }

    fragColor = texel * alpha;
}
)";
}

namespace OpenFlow
{
class BottomCornersEffect final : public KWin::OffscreenEffect
{
    Q_OBJECT

public:
    BottomCornersEffect()
    {
        const auto traits = KWin::ShaderTrait::MapTexture | KWin::ShaderTrait::RoundedCorners;
        m_shader = KWin::ShaderManager::instance()->generateCustomShader(
            traits, QByteArray(), fragmentShader);
        if (!m_shader) {
            qWarning("OpenFlow: failed to compile the bottom-corners shader");
            return;
        }
        m_windowSizeLocation = m_shader->uniformLocation("windowSize");

        connect(KWin::effects, &KWin::EffectsHandler::windowAdded,
                this, &BottomCornersEffect::windowAdded);
        connect(KWin::effects, &KWin::EffectsHandler::windowDeleted,
                this, &BottomCornersEffect::windowDeleted);

        const auto windows = KWin::effects->stackingOrder();
        for (KWin::EffectWindow *window : windows) {
            windowAdded(window);
        }
    }

    [[nodiscard]] bool isActive() const override
    {
        return m_shader != nullptr;
    }

    [[nodiscard]] int requestedEffectChainPosition() const override
    {
        return 100;
    }

    bool drawWindow(const KWin::RenderTarget &renderTarget,
                    const KWin::RenderViewport &viewport,
                    KWin::EffectWindow *window,
                    int mask,
                    const KWin::Region &deviceRegion,
                    KWin::WindowPaintData &data) override
    {
        if (m_shader && shouldRound(window)) {
            const auto size = window->frameGeometry().size();
            // glUniform*() applies to the currently bound program. Bind our
            // shader just long enough to store the window size in it; the
            // uniform stays with the program after the binder pops it.
            {
                KWin::ShaderBinder binder(m_shader.get());
                m_shader->setUniform(m_windowSizeLocation,
                                     QVector2D(static_cast<float>(size.width()),
                                               static_cast<float>(size.height())));
            }
            setShader(window, m_shader.get());
        }
        return KWin::OffscreenEffect::drawWindow(renderTarget, viewport, window,
                                                 mask, deviceRegion, data);
    }

private Q_SLOTS:
    void windowAdded(KWin::EffectWindow *window)
    {
        connect(window, &KWin::EffectWindow::windowMaximizedStateChanged,
                this, &BottomCornersEffect::windowMaximizedStateChanged);
        if (m_shader && shouldRound(window)) {
            redirect(window);
        }
    }

    void windowDeleted(KWin::EffectWindow *window)
    {
        m_maximized.remove(window);
    }

    void windowMaximizedStateChanged(KWin::EffectWindow *window,
                                     bool horizontal, bool vertical)
    {
        if (horizontal || vertical) {
            m_maximized.insert(window);
        } else {
            m_maximized.remove(window);
        }

        // A maximized window must meet the screen edge squarely. Drop or
        // regain the offscreen redirect as its state changes.
        if (m_shader && shouldRound(window)) {
            redirect(window);
        } else {
            unredirect(window);
        }
    }

private:
    [[nodiscard]] bool shouldRound(KWin::EffectWindow *window) const
    {
        return window && window->isNormalWindow() && window->isManaged()
            && window->hasDecoration() && !window->isFullScreen()
            && !m_maximized.contains(window)
            && window->frameGeometry().width() > cornerRadius * 2
            && window->frameGeometry().height() > cornerRadius * 2;
    }

    std::unique_ptr<KWin::GLShader> m_shader;
    int m_windowSizeLocation = -1;
    QSet<KWin::EffectWindow *> m_maximized;
};

KWIN_EFFECT_FACTORY_SUPPORTED(BottomCornersEffect,
                              "metadata.json",
                              return KWin::OffscreenEffect::supported();)
} // namespace OpenFlow

#include "plugin.moc"
