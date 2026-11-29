# OpenFlow Android Subsystem (`of_android`)

High-performance native Android multi-window streaming and gaming subsystem for OpenFlow. Written in Rust with a dedicated Android DEX agent (`openflow-agent.dex`) for zero-overhead, hardware-accelerated desktop integration without scrcpy.

---

## Kernvision & Vorteile gegenüber Scrcpy

1. **Kein scrcpy-Ballast:**  
   Keine starren SDL-Fenster, keine Screen-Mirroring-Bugs, kein Cursor-Locking. OpenFlow steuert Android-Fenster direkt über eigene Android-System-APIs.
2. **100 % Smartphone-Rechenleistung:**  
   3D-Rendering, Vulkan/OpenGL und H.264-Video-Encoding laufen auf dem Smartphone (Snapdragon/MediaTek `c2.mtk.avc`). Der PC dekodiert nur den Hardware-Stream.
3. **Echtes Multi-Window (Distributed Window Management):**  
   Jede App erhält ein eigenes, isoliertes `VirtualDisplay`. Mehrere Apps laufen gleichzeitig in unabhängigen Fenstern nebeneinander.
4. **Dynamisches Resizing im laufenden Betrieb:**  
   Wird das Linux-Fenster größer oder breiter gezogen, schickt der Daemon ein 6-Byte-Steuerpaket (`RESIZE: width height dpi`) über den Socket. Das Smartphone skaliert das `VirtualDisplay` on-the-fly (`resizeVirtualDisplay`). Die Android-App schaltet ohne Verzögerung und ohne schwarze Balken ins Tablet-/Desktop-Layout um.
5. **Zielgenaue Eingaben (`injectInputEventToTarget`):**  
   Mausklicks, Scrollen und Tastaturanschläge werden direkt der Ziel-Display-ID zugewiesen. Der echte Handy-Bildschirm bleibt unberührt.

---

## Architektur

```text
       VIVO V2415 (Smartphone)                               OPENFLOW DESKTOP (Linux/PC)
 ┌──────────────────────────────────┐                  ┌────────────────────────────────────────┐
 │  openflow-agent.dex              │                  │  of_android (Rust-Daemon)              │
 │  ├── VirtualDisplay (pro App)    │                  │  ├── ADB Transport / Port-Forwarding   │
 │  ├── MediaCodec (c2.mtk.avc)     │ ── H.264 Stream ──>  ├── Hardware Video Decoder (VA-API)   │
 │  └── Targeted Input Injection    │ <── Mouse/Keys ── │  └── Native Wayland Client             │
 └──────────────────────────────────┘                  │      ├── Echtes KWin-Fenster           │
                                                       │      ├── Liquid-Glass Titelleiste      │
                                                       │      └── Dynamic Resize Engine         │
                                                       └────────────────────────────────────────┘
```

---

## Projektstruktur

```text
OpenFlow/
 ├── of_android/
 │    ├── agent/                       --> Native Android Agent (Java -> DEX)
 │    │    ├── src/com/openflow/agent/ --> VirtualDisplay & MediaCodec Implementation
 │    │    ├── openflow-agent.dex      --> Kompilierte Android-Binary
 │    │    └── build_agent.bat         --> 1-Klick-Compiler für javac + d8
 │    ├── keymaps/                     --> Gaming-Keymapping-Profile (Shooter, MOBA)
 │    ├── src/
 │    │    ├── main.rs                 --> CLI & Daemon Orchestrierung
 │    │    ├── adb.rs                  --> Hotplug, Device-Tuning, DEX Auto-Deploy
 │    │    ├── session.rs              --> Multi-Window Lifecycle & Socket-Stream
 │    │    ├── ipc.rs                  --> Unix Socket Server für Quickshell Dock
 │    │    └── keymap.rs               --> WASD- & Touch-Controller
 │    └── Cargo.toml                   --> Rust Package Konfiguration
 ├── of_desktop/
 │    ├── bin/openflow-android         --> Shell-Wrapper für PATH
 │    └── config/quickshell/
 │         └── common/GlassAndroidDock.qml --> Liquid-Glass Dock
 └── test_native_stream.py             --> End-to-End Verifikations-Skript (Hardware-getestet)
```

---

## Live-Test auf angeschlossenem vivo V2415

Der native Stream wurde erfolgreich auf dem angeschlossenen Gerät verifiziert:

```bash
python test_native_stream.py
```

Ergebnis:
```text
[Host] 1. Forwarding ADB port tcp:8910...
[Host] 2. Spawning openflow-agent on vivo V2415...
[Host] 3. Connecting to openflow-agent socket...
[Host] Handshake OK: Magic=OFVD DisplayId=13 Res=1280x800 DPI=180
[Host] 4. Receiving live H.264 frames from hardware encoder...
       Frame #1: size=31 bytes, PTS=130181959645 us, flags=0x2
       Frame #2: size=1559 bytes, PTS=130181959645 us, flags=0x1
       ...
[Host] 5. Sending dynamic RESIZE command (1600x900 @ 200 DPI)...
       Post-Resize Frame #1: size=277 bytes, PTS=130182040949 us
[Host] 7. TEST PASSED 100%! Native OpenFlow Display & Streaming Engine verified!
```

---

## Kompilierung des Android-Agenten

Falls du Anpassungen am Java-Code in `agent/src/` machst:
```bash
cd of_android/agent
build_agent.bat
```
Dies kompiliert die Sourcen mit `javac` und erzeugt via Android `d8` die fertige `openflow-agent.dex`.
