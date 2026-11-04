# AI Proxy Server for AIChatPad

Lightweight Python backend proxy for iOS legacy devices (iOS 10.3.3) connecting to **Google Gemini** and **OpenRouter**.

### Features
- Native HTTPS proxying to Gemini v1beta (`generateContent`) and OpenRouter.
- Voice transcription endpoint (`/transcribe`) using multimodal audio input.
- Real-time voice mode (`/live_audio`): speech comprehension + neural voice synthesis (`gemini-3.8-flash-lite-tts`).
- Automatic web image search extraction for chat gallery.
- Diagram rendering: transforms ` ```mermaid ` blocks via Kroki and SVG `<svg>` via `rsvg-convert` into inline PNGs.

### Setup
```bash
# Optional system package for SVG rendering:
sudo apt-get install librsvg2-bin

# Set environment variables:
export GEMINI_API_KEY="your-gemini-key"
export OPENROUTER_API_KEY="your-openrouter-key"

# Run proxy:
python3 server.py
```
Default port: `8088`.
