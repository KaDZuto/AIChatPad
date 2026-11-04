import subprocess

# 1. App Icon: Dark luxury background + vibrant 4-point Gemini gradient star
app_icon_svg = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">
  <defs>
    <radialGradient id="spaceGlow" cx="50%" cy="50%" r="55%">
      <stop offset="0%" stop-color="#1A2138"/>
      <stop offset="60%" stop-color="#131314"/>
      <stop offset="100%" stop-color="#0E0E10"/>
    </radialGradient>
    <linearGradient id="geminiStar" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#4E82EE"/>
      <stop offset="35%" stop-color="#9B72CF"/>
      <stop offset="70%" stop-color="#D96570"/>
      <stop offset="100%" stop-color="#F2A359"/>
    </linearGradient>
  </defs>
  <rect width="512" height="512" fill="url(#spaceGlow)"/>
  <!-- 4-point sparkle core -->
  <path d="M 256,70 
           C 256,172 294,210 396,210 
           C 294,210 256,248 256,350 
           C 256,248 218,210 116,210 
           C 218,210 256,172 256,70 Z" 
        fill="url(#geminiStar)"/>
  <!-- Secondary soft blue companion sparkle -->
  <path d="M 370,120 
           C 370,155 385,170 420,170 
           C 385,170 370,185 370,220 
           C 370,185 355,170 320,170 
           C 355,170 370,155 370,120 Z" 
        fill="#5686F5" opacity="0.85"/>
</svg>"""

with open("/home/alexius/Projects/LinuxiOSBuilder-full-starter/LinuxiOSBuilder/AIChatPad/icon.svg", "w") as f:
    f.write(app_icon_svg)

for sz, name in [(512, "icon.png"), (152, "AppIcon76x76@2x~ipad.png"), (167, "AppIcon83.5x83.5@2x~ipad.png"), (76, "AppIcon76x76~ipad.png")]:
    subprocess.run(["rsvg-convert", "-w", str(sz), "-h", str(sz), "/home/alexius/Projects/LinuxiOSBuilder-full-starter/LinuxiOSBuilder/AIChatPad/icon.svg", "-o", f"/home/alexius/Projects/LinuxiOSBuilder-full-starter/LinuxiOSBuilder/AIChatPad/{name}"])

# 2. UI Icons: plus (new chat), mic, live, attach, settings in clean white/light gray
icons = {
    "btn_attach.svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="48" height="48" fill="none" stroke="#C4C7C5" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M21.44 11.05l-9.19 9.19a6 6 0 0 1-8.49-8.49l9.19-9.19a4 4 0 0 1 5.66 5.66l-9.2 9.19a2 2 0 0 1-2.83-2.83l8.49-8.48"/>
</svg>""",

    "btn_mic.svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="48" height="48" fill="none" stroke="#C4C7C5" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M12 1a3 3 0 0 0-3 3v8a3 3 0 0 0 6 0V4a3 3 0 0 0-3-3z"/>
  <path d="M19 10v2a7 7 0 0 1-14 0v-2"/>
  <line x1="12" y1="19" x2="12" y2="23"/>
  <line x1="8" y1="23" x2="16" y2="23"/>
</svg>""",

    "btn_mic_rec.svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="48" height="48" fill="none" stroke="#E25555" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
  <rect x="9" y="2" width="6" height="12" rx="3" fill="#E25555"/>
  <path d="M19 10v2a7 7 0 0 1-14 0v-2"/>
  <line x1="12" y1="19" x2="12" y2="23"/>
  <line x1="8" y1="23" x2="16" y2="23"/>
</svg>""",

    "btn_live.svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="48" height="48" fill="none" stroke="#4E82EE" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M12 2a10 10 0 1 0 10 10A10 10 0 0 0 12 2zm0 18a8 8 0 1 1 8-8 8 8 0 0 1-8 8z"/>
  <circle cx="12" cy="12" r="3" fill="#4E82EE" stroke="none"/>
</svg>""",

    "ic_newchat.svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="48" height="48" fill="none" stroke="#E3E3E3" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="5" x2="12" y2="19"/>
  <line x1="5" y1="12" x2="19" y2="12"/>
</svg>""",

    "ic_settings.svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="48" height="48" fill="none" stroke="#C4C7C5" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="12" cy="12" r="3"/>
  <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"/>
</svg>"""
}

base_dir = "/home/alexius/Projects/LinuxiOSBuilder-full-starter/LinuxiOSBuilder/AIChatPad"
for name, svg in icons.items():
    svg_path = f"{base_dir}/{name}"
    with open(svg_path, "w") as f:
        f.write(svg)
    base = name.replace(".svg", "")
    subprocess.run(["rsvg-convert", "-w", "26", "-h", "26", svg_path, "-o", f"{base_dir}/{base}.png"])
    subprocess.run(["rsvg-convert", "-w", "52", "-h", "52", svg_path, "-o", f"{base_dir}/{base}@2x.png"])

print("All Gemini Dark UI assets generated!")
