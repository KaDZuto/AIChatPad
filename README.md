# AIChatPad (iOS 10.3.3 + iPad Mini 2)

<p align="center">
  <b>Modern AI Chat client designed for iOS 10.3.3 Retina tablets, featuring Google Gemini Luxury Dark aesthetic, voice input/output, web image search galleries, and Mermaid diagram rendering.</b>
</p>

---

## 🌟 Key Features

- **Google Gemini Luxury Dark Theme**:
  - Precision color palette (`#131314` deep canvas, `#1E1F20` sidebar, `#1F2022` floating input pill, `#27292C` surface cards).
  - Scaled typography and UI optimized for 7.9" Retina displays (iPad mini 2).
  - Clean vector graphics (pure SVG icons, no emoji placeholders).
- **Dual AI Providers**:
  - **Google Gemini**: Models like `gemini-3.5-flash-lite`, `gemini-2.5-pro` with Google Search Grounding.
  - **OpenRouter**: Access to open-source models (Nemotron, Llama 3, DeepSeek, etc.).
- **Live Voice & Multimodal Audio**:
  - Speech dictation via device `Speech.framework` (iOS 10 native STT fallback) and Gemini Multimodal Audio transcription.
  - **Live Mode**: Interactive spoken conversation pipeline (audio in ➔ voice synthesis out via `gemini-3.8-flash-lite-tts`).
- **Interactive Visual Content**:
  - **Web Image Galleries**: Horizontal scrollable image card carousel rendered directly inside responses.
  - **Mermaid Diagrams**: Automatic rendering of flowcharts, sequence diagrams, and architecture maps.
  - **Inline SVG Rendering**: Clean rasterization and rendering of `<svg>` snippets.
  - **Markdown Support**: Code blocks with dark backplates, headers, inline code, and bold styling.
- **Local Persistence & Settings**:
  - Chat history manager with multi-session support.
  - In-app provider/model switcher and custom API key configuration.

---

## 📱 Hardware & Compatibility

- **Target Device**: iPad mini 2 (`iPad4,5`), iPad Air 1, iPad mini 3, or any device running **iOS 10.0 – 10.3.3** (ARM64).
- **Requirements**: Jailbroken iOS 10 device with AppSync Unified or SSH/ldid signing.

---

## 🛠️ Project Structure

```
├── AIChatPad/
│   ├── main.m                      # Native Objective-C / UIKit client
│   ├── Info.plist                  # Bundle manifest with camera/mic permissions
│   ├── generate_gemini_icons.py    # Vector icon generator for UI
│   └── *.png                       # App icons and vector assets
├── server/
│   ├── server.py                   # Lightweight Python proxy service
│   └── README.md                   # Server setup guide
└── README.md
```

---

## 🚀 Building & Cross-Compiling on Linux

Build without macOS or Xcode using Clang and `iPhoneOS10.3.sdk`:

```bash
# Compile AIChatPad
clang -target arm64-apple-ios10.0 \
  -isysroot /path/to/iPhoneOS10.3.sdk \
  -fobjc-arc -fblocks -O2 \
  main.m -o Payload/AIChatPad.app/AIChatPad \
  -framework UIKit -framework Foundation -framework CoreGraphics \
  -framework AVFoundation -framework Speech

# Sign with ldid
ldid -S Payload/AIChatPad.app/AIChatPad

# Package IPA
zip -r AIChatPad.ipa Payload
```

---

## 🔒 Configuration

By default, the client connects to your self-hosted proxy backend.
You can configure the Proxy URL, Gemini Key, and OpenRouter Key directly in the iPad app settings (tap the gear icon ⚙ in the sidebar).

---

## 📄 License

MITNC-1.0 (MIT + NO CLAUDE). See [LICENSE](LICENSE).
