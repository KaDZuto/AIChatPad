import subprocess

svg = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="48" height="48" fill="none" stroke="#686660" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M12 2a10 10 0 1 0 10 10A10 10 0 0 0 12 2zm0 18a8 8 0 1 1 8-8 8 8 0 0 1-8 8z"/>
  <path d="M4.93 4.93a10 10 0 0 1 14.14 0"/>
  <path d="M7.76 7.76a6 6 0 0 1 8.48 0"/>
  <circle cx="12" cy="12" r="2" fill="#D97757" stroke="none"/>
</svg>"""

with open("btn_live.svg", "w") as f:
    f.write(svg)
subprocess.run(["rsvg-convert", "-w", "24", "-h", "24", "btn_live.svg", "-o", "btn_live.png"])
subprocess.run(["rsvg-convert", "-w", "48", "-h", "48", "btn_live.svg", "-o", "btn_live@2x.png"])
print("Live icon generated")
