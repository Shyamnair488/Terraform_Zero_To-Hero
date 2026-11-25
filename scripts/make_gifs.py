#!/usr/bin/env python3
"""Generate the animated GIFs used in the READMEs.

Usage:  pip install pillow && python3 scripts/make_gifs.py
Output: docs/assets/*.gif
The terminal output shown is abbreviated/illustrative - your real output will have more lines.
"""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "assets")
os.makedirs(OUT, exist_ok=True)


def font(size, bold=False, mono=False):
    if mono:
        names = ["DejaVuSansMono-Bold.ttf"] if bold else ["DejaVuSansMono.ttf"]
    else:
        names = ["DejaVuSans-Bold.ttf"] if bold else ["DejaVuSans.ttf"]
    for base in ("/usr/share/fonts/truetype/dejavu/", "/Library/Fonts/", "C:/Windows/Fonts/"):
        for n in names:
            p = os.path.join(base, n)
            if os.path.exists(p):
                return ImageFont.truetype(p, size)
    return ImageFont.load_default()


BG, FG = (18, 20, 30), (230, 233, 240)
PURPLE, GREEN, RED = (123, 66, 188), (80, 200, 120), (235, 90, 90)
YELLOW, BLUE, GREY = (245, 190, 70), (70, 140, 230), (90, 96, 115)
DARK = (38, 42, 58)
PANEL = (30, 34, 48)


def save(frames, name, durations):
    path = os.path.join(OUT, name)
    frames[0].save(path, save_all=True, append_images=frames[1:], duration=durations, loop=0, optimize=True)
    print("wrote", path, os.path.getsize(path) // 1024, "KB")


def box(d, xy, text, fill, outline=None, f=None, fg=FG):
    d.rounded_rectangle(xy, radius=14, fill=fill, outline=outline, width=3)
    f = f or font(18, True)
    x0, y0, x1, y1 = xy
    lines = text.split("\n")
    h = len(lines) * 24
    for i, line in enumerate(lines):
        w = d.textlength(line, font=f)
        d.text(((x0 + x1) / 2 - w / 2, (y0 + y1) / 2 - h / 2 + i * 24), line, font=f, fill=fg)


def arrow(d, a, b, color=GREY, width=4):
    d.line([a, b], fill=color, width=width)
    ax, ay = b
    if b[0] >= a[0]:
        d.polygon([(ax, ay), (ax - 12, ay - 7), (ax - 12, ay + 7)], fill=color)
    else:
        d.polygon([(ax, ay), (ax + 12, ay - 7), (ax + 12, ay + 7)], fill=color)


# ---------------------------------------------------------------- 1. workflow
def workflow():
    W, H = 960, 460
    steps = [
        ("1. WRITE", "main.tf", "You describe the infrastructure you want in .tf files (HCL).", PURPLE),
        ("2. INIT", "terraform init", "Downloads providers & modules, configures the backend.", BLUE),
        ("3. PLAN", "terraform plan", "Compares code vs. state vs. reality. Shows + create, ~ update, - destroy.", YELLOW),
        ("4. APPLY", "terraform apply", "Executes the plan through cloud APIs and records it in terraform.tfstate.", GREEN),
        ("5. DESTROY", "terraform destroy", "Deletes everything tracked in state (stops the cloud bill).", RED),
    ]
    frames = []
    xs = [30 + i * 185 for i in range(5)]
    for active in range(len(steps)):
        im = Image.new("RGB", (W, H), BG)
        d = ImageDraw.Draw(im)
        d.text((30, 18), "Terraform core workflow:  Write > Init > Plan > Apply > (Destroy)", font=font(22, True), fill=FG)
        for i, (t, cmd, _, c) in enumerate(steps):
            on = i == active
            box(d, (xs[i], 110, xs[i] + 160, 220), f"{t}\n{cmd}", c if on else DARK, outline=c,
                f=font(14, True), fg=(255, 255, 255) if on else (150, 155, 170))
            if i < 4:
                arrow(d, (xs[i] + 162, 165), (xs[i] + 183, 165), c if on else GREY)
        sc = GREEN if active >= 3 else GREY
        box(d, (360, 300, 600, 380), "terraform.tfstate\n(source of truth)", PANEL, outline=sc, f=font(16, True))
        box(d, (690, 300, 930, 380), "Cloud (AWS / GCP ...)\nreal resources", PANEL, outline=sc, f=font(16, True))
        arrow(d, (602, 340), (688, 340), sc)
        if active >= 2:
            d.text((365, 262), "plan reads state + real infra", font=font(14), fill=YELLOW)
        d.rounded_rectangle((30, 405, 930, 445), radius=10, fill=PANEL)
        d.text((45, 414), steps[active][2], font=font(15), fill=FG)
        frames.append(im)
    save(frames, "workflow.gif", [1800] * len(frames))


# ---------------------------------------------------------------- 2. terminal
def terminal():
    W, H = 900, 520
    script = [
        ("$ cat main.tf", [
            'resource "random_pet" "name" { length = 2 }',
            'resource "local_file" "hello" {',
            '  content  = "Hello ${random_pet.name.id}!"',
            '  filename = "hello.txt"',
            '}']),
        ("$ terraform init", ["Initializing provider plugins...", "- Installing hashicorp/random",
                              "- Installing hashicorp/local",
                              "Terraform has been successfully initialized!"]),
        ("$ terraform plan", ["  # random_pet.name will be created", "  # local_file.hello will be created",
                              "Plan: 2 to add, 0 to change, 0 to destroy."]),
        ("$ terraform apply -auto-approve", ["random_pet.name: Creation complete [id=brave-otter]",
                                             "local_file.hello: Creation complete",
                                             "Apply complete! Resources: 2 added, 0 changed, 0 destroyed."]),
        ("$ cat hello.txt", ["Hello brave-otter!"]),
    ]
    frames, durs, lines = [], [], []
    max_lines = (H - 50) // 22

    def render(cur=None):
        im = Image.new("RGB", (W, H), BG)
        d = ImageDraw.Draw(im)
        d.rectangle((0, 0, W, 34), fill=(36, 40, 56))
        for i, c in enumerate((RED, YELLOW, GREEN)):
            d.ellipse((14 + i * 24, 10, 28 + i * 24, 24), fill=c)
        d.text((W // 2 - 140, 8), "terminal - live demo (illustrative output)", font=font(14), fill=(170, 175, 190))
        f = font(15, mono=True)
        show = lines + ([cur] if cur is not None else [])
        show = show[-max_lines:]
        for i, (txt, col) in enumerate(show):
            d.text((16, 46 + i * 22), txt, font=f, fill=col)
        return im

    for cmd, out in script:
        for n in range(0, len(cmd) + 1, 3):
            frames.append(render((cmd[:n] + "_", GREEN)))
            durs.append(70)
        lines.append((cmd, GREEN))
        frames.append(render())
        durs.append(300)
        for o in out:
            if o.startswith(("Apply", "Terraform has", "Plan:", "Hello")):
                col = GREEN
            elif o.startswith("  #"):
                col = YELLOW
            else:
                col = FG
            lines.append((o, col))
            frames.append(render())
            durs.append(450)
        lines.append(("", FG))
    durs[-1] = 3500
    save(frames, "terminal-demo.gif", durs)


# ---------------------------------------------------------------- 3. state lock
def locking():
    W, H = 960, 480
    story = [
        ("Alice runs `terraform apply`", "Alice acquires the lock", "ALICE", "locked by Alice", None),
        ("Bob runs `terraform apply` at the same time", "Error: Error acquiring the state lock", "ALICE", "locked by Alice", "BOB"),
        ("Alice finishes - state updated, lock released", "Lock released", None, "unlocked", None),
        ("Bob retries `terraform apply`", "Bob acquires the lock and sees Alice's changes", "BOB", "locked by Bob", None),
    ]
    frames = []
    for title, msg, holder, lockline, blocked in story:
        im = Image.new("RGB", (W, H), BG)
        d = ImageDraw.Draw(im)
        d.text((30, 18), "Remote state + locking (S3 backend)", font=font(22, True), fill=FG)
        box(d, (40, 110, 220, 190), "Alice", PURPLE if holder == "ALICE" else DARK, outline=PURPLE)
        bob_fill = RED if blocked else (BLUE if holder == "BOB" else DARK)
        box(d, (40, 290, 220, 370), "Bob", bob_fill, outline=BLUE)
        lock_text = "S3 bucket\nterraform.tfstate\n" + ("terraform.tfstate.tflock [%s]" % lockline if holder else "(no lock file)")
        box(d, (480, 150, 920, 330), lock_text, PANEL, outline=YELLOW if holder else GREEN, f=font(16, True))
        if holder == "ALICE":
            arrow(d, (222, 150), (478, 200), GREEN)
        if holder == "BOB":
            arrow(d, (222, 330), (478, 280), GREEN)
        if blocked:
            d.line([(222, 330), (400, 300)], fill=RED, width=4)
            d.text((235, 335), "X  blocked", font=font(16, True), fill=RED)
        d.rounded_rectangle((30, 405, 930, 455), radius=10, fill=PANEL)
        d.text((45, 410), title, font=font(16, True), fill=FG)
        d.text((45, 432), msg, font=font(15), fill=RED if "Error" in msg else GREEN)
        frames.append(im)
    save(frames, "state-locking.gif", [2200] * len(frames))


# ---------------------------------------------------------------- 4. count vs for_each
def count_vs_foreach():
    W, H = 960, 520
    names = ["web-a", "web-b", "web-c"]
    frames = []

    def cell(d, x, y, label, sub, col, strike=False):
        box(d, (x, y, x + 300, y + 70), f"{label}\n{sub}", col, f=font(14, True))
        if strike:
            d.line([(x, y), (x + 300, y + 70)], fill=RED, width=4)

    captions = [
        "Start: both resources are built from the list [web-a, web-b, web-c]",
        "You REMOVE web-b from the list ...",
        "count: indexes shift, [1] now means web-c -> web-c is REPLACED, [2] is destroyed",
        "for_each: keys are stable -> only web-b is destroyed, nothing else changes",
    ]
    for i, cap in enumerate(captions):
        im = Image.new("RGB", (W, H), BG)
        d = ImageDraw.Draw(im)
        d.text((30, 18), "count vs for_each - why for_each is safer for lists that change", font=font(21, True), fill=FG)
        d.text((40, 70), "count = length(list)", font=font(18, True), fill=YELLOW)
        d.text((500, 70), "for_each = toset(list)", font=font(18, True), fill=GREEN)
        if i < 2:
            for j, n in enumerate(names):
                cell(d, 40, 110 + j * 85, f"aws_instance.web[{j}]", n, DARK)
                cell(d, 500, 110 + j * 85, f'aws_instance.web["{n}"]', n, DARK)
        else:
            cell(d, 40, 110, "aws_instance.web[0]", "web-a (unchanged)", (30, 70, 45))
            cell(d, 40, 195, "aws_instance.web[1]", "was web-b, now web-c  (REPLACED)", (90, 60, 20))
            cell(d, 40, 280, "aws_instance.web[2]", "destroyed", (80, 30, 30), strike=True)
            if i == 2:
                cell(d, 500, 110, 'aws_instance.web["web-a"]', "web-a", DARK)
                cell(d, 500, 195, 'aws_instance.web["web-b"]', "web-b", DARK)
                cell(d, 500, 280, 'aws_instance.web["web-c"]', "web-c", DARK)
            else:
                cell(d, 500, 110, 'aws_instance.web["web-a"]', "web-a (unchanged)", (30, 70, 45))
                cell(d, 500, 195, 'aws_instance.web["web-b"]', "destroyed", (80, 30, 30), strike=True)
                cell(d, 500, 280, 'aws_instance.web["web-c"]', "web-c (unchanged)", (30, 70, 45))
        d.rounded_rectangle((30, 450, 930, 495), radius=10, fill=PANEL)
        d.text((45, 461), cap, font=font(15, True), fill=FG)
        frames.append(im)
    save(frames, "count-vs-foreach.gif", [2200, 1500, 3200, 3200])


if __name__ == "__main__":
    workflow()
    terminal()
    locking()
    count_vs_foreach()
