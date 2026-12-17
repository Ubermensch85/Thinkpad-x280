#!/usr/bin/env python3
import os, subprocess, sys, tty, termios, shutil, re, time, signal, select

# ─── PALETTE NORD MINIMAL ─────────────────────────────────────────────────────

RESET   = "\033[0m"
BOLD    = "\033[1m"
DIM     = "\033[38;2;76;86;106m"     # Nord3  #4C566A
FROST   = "\033[38;2;136;192;208m"   # Nord8  #88C0D0
ACCENT  = "\033[38;2;0;168;255m"     # Electric Blue #00A8FF
TEXT    = "\033[38;2;216;222;233m"   # Nord4  #D8DEE9
BRIGHT  = "\033[38;2;236;239;244m"   # Nord6  #ECEFF4

HIDE_CURSOR = "\033[?25l"
SHOW_CURSOR = "\033[?25h"

MAIN_SIZE = (660, 360)
HELP_SIZE = (1020, 770)

RESIZED = False

def _on_winch(signum, frame):
    global RESIZED
    RESIZED = True

# ─── UTILITY ──────────────────────────────────────────────────────────────────

def getch(allow_resize=False):
    global RESIZED
    fd = sys.stdin.fileno()
    old = termios.tcgetattr(fd)
    try:
        tty.setraw(fd)
        while True:
            if allow_resize and RESIZED:
                return None
            r, _, _ = select.select([fd], [], [], 0.1)
            if r:
                return sys.stdin.read(1)
    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, old)

def term_size():
    sz = shutil.get_terminal_size((68, 15))
    return sz.columns, sz.lines

ANSI_ESCAPE = re.compile(r'\x1B(?:[@-Z\\-_]|\[[0-?]*[ -/]*[@-~])')
def vlen(s):
    return len(ANSI_ESCAPE.sub('', s))

def resize_window(w, h):
    try:
        subprocess.run(
            [
                "hyprctl",
                "eval",
                f"hl.dispatch(hl.dsp.window.resize({{ x = {w}, y = {h} }})); hl.dispatch(hl.dsp.window.center())",
            ],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=1,
        )
        time.sleep(0.06)
    except Exception:
        pass

def divider(w):
    return f" {DIM}{'─' * max(10, w - 2)}{RESET}"

# ─── KEYBINDINGS ──────────────────────────────────────────────────────────────

BINDS_LEFT = [
    ("APP", [
        ("SUPER + RETURN",      "Kitty (terminale)"),
        ("SUPER + B / C",       "Firefox / Librewolf HW"),
        ("SUPER + G",           "GeForce NOW"),
        ("SUPER + D / SHIFT+D", "Rofi Drun / Run"),
        ("SUPER + V",           "Clipboard (cliphist)"),
        ("SUPER + N",           "Nemo (file manager)"),
        ("SUPER + M",           "Nota (scratchpad Kitty)"),
        ("SUPER + SHIFT + A",   "Ghostwriter (markdown)"),
        ("SUPER + S",           "Apostrophe (markdown)"),
        ("F9",                  "Edita Hyprland Config"),
    ]),
    ("FINESTRE", [
        ("SUPER + F",           "Fullscreen"),
        ("SUPER + O",           "Toggle Float (centra/resize)"),
        ("SUPER + P",           "Pseudo Tiling"),
        ("SUPER + W",           "Toggle filtro display"),
        ("SUPER + A",           "Toggle Waybar"),
        ("SUPER + SHIFT + S",   "Sposta → special:magic"),
        ("SUPER + `",           "Toggle special:magic"),
        ("SUPER + SHIFT + M",   "Toggle special:notes"),
    ]),
    ("SPOSTAMENTO", [
        ("SUPER + H/J/K/L",     "Sposta finestra (L/D/U/R)"),
        ("SUPER + ALT + HJKL",  "Sposta focus (L/D/U/R)"),
        ("SUPER + LMB / RMB",   "Trascina / Ridimensiona"),
        ("SUPER + scroll",      "Workspace ±1"),
    ]),
]

BINDS_RIGHT = [
    ("AUDIO & LUCE", [
        ("F1 / XF86Mute",       "Mute audio"),
        ("F2 / XF86VolDown",    "Volume giù"),
        ("F3 / XF86VolUp",      "Volume su"),
        ("F4",                  "Toggle microfono"),
        ("F5 / XF86BrightDown", "Luminosità giù"),
        ("F6 / XF86BrightUp",   "Luminosità su"),
        ("F8",                  "Toggle WiFi"),
        ("SUPER + F10",         "Toggle Bluetooth"),
        ("SUPER + F11",         "DPMS off (1s delay)"),
        ("SUPER + F12",         "DPMS on"),
    ]),
    ("SISTEMA", [
        ("SUPER + Q / SHIFT+Q", "Chiudi / Kill finestra"),
        ("SUPER + CTRL + L",    "Blocca schermo (hyprlock)"),
        ("SUPER + E",           "Esci da Hyprland"),
        ("SUPER + ESC",         "Reboot"),
        ("SUPER + DELETE",      "Poweroff"),
        ("SUPER + R",           "Ricarica config Hyprland"),
        ("SUPER + I",           "Controlla batteria (root)"),
        ("SUPER + PRINT",       "Screenshot area (hyprshot)"),
        ("SUPER + SHIFT+PRINT", "Screenshot schermo"),
    ]),
    ("WORKSPACE", [
        ("SUPER + 1-9 / 0",     "Vai al workspace 1-10"),
        ("SUPER + SHIFT + 1-0", "Sposta finestra → WS N"),
    ]),
]

# ─── HELP VIEW ────────────────────────────────────────────────────────────────

def render_section(name, binds, is_last=False):
    lines = [f"{BOLD}{ACCENT}{name}{RESET}"]
    for key, desc in binds:
        pad = max(1, 20 - len(key))
        lines.append(f"{FROST}{key}{RESET}{' ' * pad}{TEXT}{desc}{RESET}")
    if not is_last:
        lines.append("")
    return lines

def show_help():
    resize_window(*HELP_SIZE)
    os.system('clear')
    w, _ = term_size()

    print(f" {BOLD}{BRIGHT}HYPRLAND KEYBINDINGS{RESET}")
    print(divider(w))

    use_two_cols = w >= 96

    if use_two_cols:
        left_lines = []
        for i, (name, binds) in enumerate(BINDS_LEFT):
            left_lines.extend(render_section(name, binds, is_last=(i == len(BINDS_LEFT) - 1)))

        right_lines = []
        for i, (name, binds) in enumerate(BINDS_RIGHT):
            right_lines.extend(render_section(name, binds, is_last=(i == len(BINDS_RIGHT) - 1)))

        max_rows = max(len(left_lines), len(right_lines))
        left_lines  += [""] * (max_rows - len(left_lines))
        right_lines += [""] * (max_rows - len(right_lines))

        col_w = (w - 5) // 2
        sep = f"{DIM}│{RESET}"

        for l, r in zip(left_lines, right_lines):
            padding = " " * max(0, col_w - vlen(l))
            print(f" {l}{padding} {sep} {r}")
    else:
        all_sections = BINDS_LEFT + BINDS_RIGHT
        for i, (name, binds) in enumerate(all_sections):
            for line in render_section(name, binds, is_last=(i == len(all_sections) - 1)):
                print(f" {line}")

    print(divider(w))
    print(f" {DIM}Premi un tasto per tornare{RESET}", end="", flush=True)
    getch()
    resize_window(*MAIN_SIZE)

# ─── MAIN LOOP ────────────────────────────────────────────────────────────────

def main_loop():
    global RESIZED
    signal.signal(signal.SIGWINCH, _on_winch)
    sys.stdout.write(HIDE_CURSOR)
    sys.stdout.flush()
    try:
        time.sleep(0.08)
        while True:
            RESIZED = False
            w, h = term_size()

            content_w = 54
            content_h = 12

            pad_left = max(2, (w - content_w) // 2)
            pad_top  = max(1, (h - content_h) // 2)

            sys.stdout.write(f"\033[2J\033[{pad_top + 1};1H")
            sys.stdout.flush()

            subprocess.run(["fastfetch", "--logo-padding-left", str(pad_left)])

            footer = f"{FROST}[q]{RESET} {DIM}Esci{RESET}   {DIM}·{RESET}   {FROST}[h]{RESET} {DIM}Keybindings{RESET}"
            msg_pad = max(2, (w - vlen(footer)) // 2)
            print()
            print(f"{' ' * msg_pad}{footer}", end="", flush=True)

            ch = getch(allow_resize=True)
            if ch is None:
                continue
            ch = ch.lower()
            if ch in ('q', '\x1b', '\x03'):
                sys.stdout.write("\033[2J\033[H")
                sys.stdout.flush()
                break
            elif ch == 'h':
                show_help()
    finally:
        sys.stdout.write(SHOW_CURSOR)
        sys.stdout.flush()

if __name__ == "__main__":
    if os.environ.get("TERM") != "xterm-kitty":
        subprocess.run([
            'kitty',
            '--class', 'floating_term',
            '--title', 'Arch Info',
            '-o', 'placement_strategy=center',
            'python3', __file__,
        ])
    else:
        main_loop()
