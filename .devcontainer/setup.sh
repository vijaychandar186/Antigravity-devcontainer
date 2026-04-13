#!/bin/bash
set -euo pipefail

echo ">>> Installing desktop and noVNC dependencies..."
sudo apt-get update -q
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
    curl gpg xvfb x11vnc novnc websockify openbox xterm x11-utils dbus-x11 \
    python3-xdg libgtk-3-0 libnss3 libxss1 libasound2t64 libgbm1 xdg-utils \
    software-properties-common gnupg

echo ">>> Installing Firefox ESR..."
sudo add-apt-repository ppa:mozillateam/ppa -y
sudo apt-get update -q
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y firefox-esr
sudo update-alternatives --install /usr/bin/x-www-browser x-www-browser /usr/bin/firefox-esr 100
sudo update-alternatives --set x-www-browser /usr/bin/firefox-esr

echo ">>> Configuring the Antigravity apt repository..."
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://us-central1-apt.pkg.dev/doc/repo-signing-key.gpg | \
    sudo gpg --dearmor --yes -o /etc/apt/keyrings/antigravity-repo-key.gpg
echo "deb [signed-by=/etc/apt/keyrings/antigravity-repo-key.gpg] https://us-central1-apt.pkg.dev/projects/antigravity-auto-updater-dev/ antigravity-debian main" | \
    sudo tee /etc/apt/sources.list.d/antigravity.list > /dev/null

echo ">>> Installing Antigravity..."
sudo apt-get update -q
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y antigravity

echo ">>> Installing Antigravity Auto Accept extension..."
antigravity --install-extension /workspaces/antigravity/.devcontainer/antigravity-auto-accept.vsix --no-sandbox || true

echo ">>> Done. Binary: /usr/bin/antigravity"