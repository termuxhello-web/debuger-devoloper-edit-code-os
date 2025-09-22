#!/bin/bash
# Debuger Developer Desktop OS - Pure GUI Desktop ~500MB

set -e

echo "=== Installing Debuger Desktop OS ==="

# 1️⃣ Cài gói cần thiết
pkg update -y && pkg upgrade -y
pkg install x11-repo tigervnc python python-pip nodejs sdl2 sdl2-image sdl2-mixer sdl2-ttf git nano vim htop cowsay figlet nmap hydra sqlmap -y

# 2️⃣ Tạo thư mục OS
OS_DIR="$HOME/debuger-desktop-os"
mkdir -p "$OS_DIR/bin" "$OS_DIR/apps" "$OS_DIR/tmp"

# 3️⃣ Python Desktop Engine (SDL2 + PyGame)
cat << 'EOF' > "$OS_DIR/bin/desktop.py"
#!/usr/bin/env python3
import pygame, subprocess
pygame.init()

# Screen
WIDTH, HEIGHT = 800, 480
screen = pygame.display.set_mode((WIDTH, HEIGHT))
pygame.display.set_caption("Debuger Desktop OS")
font = pygame.font.SysFont(None, 24)

# Colors
BG_COLOR = (30,30,30)
TASKBAR_COLOR = (50,50,50)
ICON_COLOR = (70,130,180)
TEXT_COLOR = (255,255,255)

# App Icons
apps = [
    {"name":"Terminal","cmd":["xterm"],"pos":(20,50)},
    {"name":"Python3","cmd":["python3"],"pos":(120,50)},
    {"name":"NodeJS","cmd":["node"],"pos":(220,50)},
    {"name":"Nano Editor","cmd":["nano"],"pos":(320,50)},
    {"name":"htop","cmd":["htop"],"pos":(420,50)},
    {"name":"Mini Game","cmd":["python3","-c","import pygame; pygame.init(); screen=pygame.display.set_mode((400,300)); pygame.display.set_caption('Mini Game'); import time; time.sleep(5)"],"pos":(520,50)},
]

running = True
while running:
    screen.fill(BG_COLOR)
    # Taskbar
    pygame.draw.rect(screen, TASKBAR_COLOR, (0, HEIGHT-30, WIDTH, 30))
    # Draw icons
    for app in apps:
        pygame.draw.rect(screen, ICON_COLOR, (*app["pos"],80,60))
        label = font.render(app["name"], True, TEXT_COLOR)
        screen.blit(label, (app["pos"][0]+5, app["pos"][1]+20))
    pygame.display.flip()
    for event in pygame.event.get():
        if event.type==pygame.QUIT:
            running=False
        if event.type==pygame.MOUSEBUTTONDOWN:
            mx,my = event.pos
            for app in apps:
                x,y = app["pos"]
                if x<=mx<=x+80 and y<=my<=y+60:
                    subprocess.Popen(app["cmd"])
pygame.quit()
EOF

chmod +x "$OS_DIR/bin/desktop.py"

# 4️⃣ Script Start Desktop + VNC
cat << EOF > "$OS_DIR/bin/start-desktop.sh"
#!/bin/bash
export HOME="$OS_DIR"

# Prompt user tạo password VNC nếu chưa có
VNC_PASS_FILE="\$HOME/.vnc/passwd"
if [ ! -f "\$VNC_PASS_FILE" ]; then
    echo "Nhập password VNC:"
    vncpasswd
fi

# Start VNC server nếu chưa chạy
if ! pgrep Xtigervnc > /dev/null; then
    vncserver :1 -geometry 800x480 -depth 24
    echo "VNC started on port 5901"
fi

# Chạy Desktop GUI
python3 "$OS_DIR/bin/desktop.py"
EOF

chmod +x "$OS_DIR/bin/start-desktop.sh"

echo "=== Debuger Desktop OS Installed ==="
echo "Run: $OS_DIR/bin/start-desktop.sh"
echo "Connect VNC viewer to localhost:5901"
