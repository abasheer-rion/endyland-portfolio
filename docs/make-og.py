#!/usr/bin/env python3
"""Render the per-page social images (1200x630) to shared/brand/og/NAME.png.
Run from anywhere: python3 docs/make-og.py   (needs Google Chrome; fonts are system serif and sans)."""
import os, subprocess, tempfile, html
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
IMAGES = {
  "home": ("Ayan Basheer", "Electrical engineering student at UT Dallas. RF, hardware and software."),
  "safe-home": ("Safe Home", "Home sensor box, radio mesh and responder map. HackUTD 2026, 3rd place in the State Farm track."),
  "argus": ("Argus", "Computer vision for convenience store cameras. Ayan Basheer worked on it from 2025 to 2026."),
  "parity": ("Parity", "A lab that tests trading strategies against the S&P 500."),
  "rf-direction-finder": ("RF direction finder", "A 5.8 GHz antenna array that finds a signal and steers its beam toward it."),
  "opendiag": ("OpenDiag", "Free open-source OBD-II car diagnostics. Fault codes and live data. By Ayan Basheer."),
  "web-design": ("Web design", "Sites and apps built by Ayan Basheer."),
  "research": ("Research", "RF, a trading strategy lab, a rent model and a spending data search."),
  "startup-work": ("Startup work", "Argus and RION Solutions."),
  "projects": ("Projects", "Hardware, firmware, servers and tools built by Ayan Basheer."),
  "experience": ("Experience", "Verizon network engineering, property management and a food bank."),
  "news": ("News", "Hackathons, Argus and startup programs. From Ayan Basheer's LinkedIn posts."),
  "gallery": ("Gallery", "Photos from hackathons and builds, from Ayan Basheer's LinkedIn posts."),
  # Project, research, startup, web design and experience pages (added 2026-12-26)
  'bench-rig': ('Bench test rig', 'Python scripts drive a function generator and an oscilloscope. A 12-point test went from 45 minutes to 90 seconds.'),
  'cablecraft': ('Cablecraft', 'A side business for custom cable assemblies: quote form, vendor price portal and admin page.'),
  'discord-bridge': ('Discord to Codex bridge', 'A local bridge that lets Codex search the Discord messages you choose to share.'),
  'endyland-infra': ('endyland hosting', 'The hosting, status page and backups behind endyland.com. Cloudflare Pages, Workers and tunnels.'),
  'followlog': ('Followlog', 'Track changes to Instagram follower and following lists from snapshots saved in your browser.'),
  'fpga-risc': ('8-bit RISC on FPGA', 'Five-stage pipeline, 16 instructions, Verilog, 50 MHz on a Xilinx Artix-7.'),
  'gohighlevel-mcp': ('Claude for GoHighLevel', 'An MCP server with 48 tools that lets Claude read and change records in a GoHighLevel CRM.'),
  'rehabflow': ('RehabFlow', 'A smart glove that turns hand rehabilitation into a game. 1st place at Hack MSA, built in 24 hours.'),
  'relocate': ('ReLocate', "Change your iPhone's GPS location by asking ChatGPT or Claude. Free, open source and self-hosted."),
  'sensor-node': ('Low-power sensor node', 'An ESP32 node that went from about 3 days to 6 weeks on one 18650 cell by sleeping between readings.'),
  'ses-mailer': ('Bulk email on SES', 'A desktop app for New Door bulk email through Amazon SES. About $8 a month for 25,000 emails.'),
  'dfw-rent-model': ('DFW rent model', 'Predicts Dallas-Fort Worth rents from 1,200+ listings, with a 6% median error.'),
  'spending-explorer': ('Spending explorer', 'A search tool for county spending records: 250K+ rows cleaned and 40+ duplicate vendors merged.'),
  'argus-dashboard': ('Argus Dashboard', 'The Argus store portal: sales, stock, staff, cameras and alerts on one screen.'),
  'argus-edge-board': ('Argus in-store agent', 'The streaming agent that reads store cameras, and a NanoPi R76S box designed to run it.'),
  'argus-one': ('Argus One', 'The vision engine behind Argus: YOLOv8 detection, tracking and pose on a cloud GPU.'),
  'argus-site': ('useargus.co', 'The Argus marketing site, docs and status page, built in Next.js.'),
  'nexus-command-center': ('NEXUS Command Center', 'An admin dashboard for RION Solutions Stripe payments, and the Node and Postgres server behind it.'),
  'rion-county-api': ('County records API', 'One cached API in front of three county record systems, and client intake from a single entry.'),
  'rion': ('RION Solutions', 'An AI automation agency. Ayan Basheer worked there as an automation engineer from September 2025 to June 2026.'),
  'detail-theory': ('Detail Theory', 'A one-page website with online booking for a mobile car detailer in Dallas-Fort Worth.'),
  'endyland-site': ('endyland.com', 'The code and design of endyland.com. Plain HTML, CSS and JavaScript on Cloudflare Pages.'),
  'new-door': ('New Door Investments', 'Website, inventory page and team tools for a Texas land and real estate investment firm.'),
  'rion-website': ('RION Solutions site', 'The RION Solutions website, moved from Framer into a Next.js repository, with measured Lighthouse results.'),
  'swadesi-mangoes': ('Swadesi Mangoes', 'A storefront for a seasonal mango importer, rebuilt in Next.js with Shopify behind it.'),
  'yotummy': ('YoTummy', 'A marketplace for homemade food from local cooks: website, seller portal, admin panel and phone app.'),
  'exp-argus': ('Argus co-founder', 'Co-Founder and Lead Engineer at Argus, April 2025 to October 2026.'),
  'exp-food-bank': ('Food bank coordinator', 'Led the volunteers who pack food for 400+ families a month at IAA and IACC.'),
  'exp-property-manager': ('Property manager', 'Ran a 23-unit rental property and raised its income 60% in 4 months.'),
  'exp-rion': ('RION Solutions', 'Automation engineer in Plano, TX, September 2025 to June 2026.'),
  'verizon-backups': ('Voice network backups', 'Backup retention automation for session border controllers, built and lab-tested at Verizon.'),
  'verizon-cloud-move': ('Moving off VMware', 'Moving applications to the Verizon internal cloud, an estimated $480K a year in savings.'),
  'verizon-trunk-tool': ('Trunk Provisioning Tool', 'The record system and API behind a $70M-a-year revenue line, built alone at Verizon.'),
  'exp-verizon': ('Verizon', 'Two summers automating network work in Richardson, TX.'),
  "education": ("Education", "B.S. Electrical Engineering at UT Dallas, expected May 2028."),
}
LOGO = '<svg viewBox="0 0 64 64" width="250" height="250"><path fill="none" stroke="#EFE3C8" stroke-width="8" stroke-linecap="round" stroke-linejoin="round" d="M36 12H12V52H20M12 32H28"/><g fill="#D9AE4A"><circle cx="52" cy="12" r="6"/><circle cx="44" cy="32" r="6"/><circle cx="36" cy="52" r="6"/></g></svg>'
TPL = """<!doctype html><meta charset="utf-8"><style>
*{box-sizing:border-box;margin:0}
html,body{width:1200px;height:630px;background:#26180F;overflow:hidden}
body{position:relative;font-family:system-ui,-apple-system,"Helvetica Neue",sans-serif;color:#EFE3C8}
.dots{position:absolute;right:-120px;top:-60px;width:860px;height:760px;color:#5A3A22;
 background-image:radial-gradient(circle at 50% 50%,currentColor 1px,transparent 1.5px);background-size:6px 6px;
 -webkit-mask-image:radial-gradient(closest-side,#000 40%,transparent 100%);mask-image:radial-gradient(closest-side,#000 40%,transparent 100%)}
.logo{position:absolute;right:130px;top:190px}
.t{position:absolute;left:84px;top:150px;width:700px}
h1{font:500 @FS@px/1 "Iowan Old Style","Palatino Linotype",Georgia,serif;letter-spacing:-.02em;color:#F6EEDB}
p{margin-top:34px;font-size:34px;line-height:1.3;color:#D9CBAA;max-width:640px}
.f{position:absolute;left:84px;right:84px;bottom:0;height:78px;border-top:1px solid rgba(184,135,46,.45);padding-top:24px;
 font:italic 500 26px "Iowan Old Style",Georgia,serif;color:#D9AE4A}
</style><div class="dots"></div><div class="logo">@LOGO@</div>
<div class="t"><h1>@H@</h1><p>@P@</p></div><div class="f">endyland.com</div>"""
def main():
    os.makedirs(os.path.join(ROOT, "shared/brand/og"), exist_ok=True)
    for name, (h, p) in IMAGES.items():
        fs = 112 if len(h) <= 13 else 88 if len(h) <= 20 else 72
        src = TPL.replace("@FS@", str(fs)).replace("@LOGO@", LOGO).replace("@H@", html.escape(h)).replace("@P@", html.escape(p))
        with tempfile.TemporaryDirectory() as d:
            f = os.path.join(d, "t.html"); open(f, "w").write(src)
            out = os.path.join(ROOT, "shared/brand/og", name + ".png")
            subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--window-size=1200,630",
                            "--force-device-scale-factor=1", "--virtual-time-budget=2000", "--screenshot=" + out, "file://" + f],
                           check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print(out)

if __name__ == "__main__":
    main()
