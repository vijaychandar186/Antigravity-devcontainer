# Antigravity in GitHub Codespaces

Run Antigravity in a GitHub Codespace and access it from any browser via noVNC, so you do not need a local Linux desktop install.

## Requirements

- A GitHub account with Codespaces access
- A browser
- A Google account for Antigravity sign-in if prompted

## Repo Structure

```text
antigravity/
├── README.md
├── start.sh                    ← run this after the codespace builds
└── .devcontainer/
    ├── devcontainer.json       ← codespace config
    └── setup.sh                ← installs Antigravity and GUI dependencies
```

## Usage

### 1. Open a Codespace

Open the repo on GitHub, then choose **Code** → **Codespaces** → **Create codespace on main**.

The devcontainer will automatically:

- Install Xvfb, x11vnc, noVNC, Openbox, and supporting desktop packages
- Add the official Antigravity apt repository
- Install the latest `antigravity` package during setup

### 2. Start Antigravity

```bash
bash start.sh
```

### 3. Open it in your browser

```text
https://<your-codespace-name>-6080.app.github.dev/vnc.html
```

VNC password: **password**

### 4. Sign in

Antigravity will open inside the virtual desktop. Complete any Google sign-in or onboarding flow in that window.

## Working with Files

Your workspace is mounted in the Codespace, so you can open files in Antigravity from the same repo directory:

```text
/workspaces/antigravity
```

## Antigravity Package Source

The container installs Antigravity from the official Debian repository:

```bash
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://us-central1-apt.pkg.dev/doc/repo-signing-key.gpg | \
  sudo gpg --dearmor --yes -o /etc/apt/keyrings/antigravity-repo-key.gpg
echo "deb [signed-by=/etc/apt/keyrings/antigravity-repo-key.gpg] https://us-central1-apt.pkg.dev/projects/antigravity-auto-updater-dev/ antigravity-debian main" | \
  sudo tee /etc/apt/sources.list.d/antigravity.list > /dev/null
sudo apt-get update
sudo apt-get install -y antigravity
```

## How It Works

| Component | Role |
|-----------|------|
| `Xvfb` | Virtual display for GUI apps in the container |
| `x11vnc` | Exposes that display over VNC |
| `noVNC + websockify` | Lets you access the VNC session from a browser |
| `openbox` | Lightweight window manager |
| `antigravity` | The desktop application installed from Google's apt repo |

## Antigravity Auto Accept Extension

The **Antigravity Auto Accept** extension is bundled in `.devcontainer/` and installed automatically during setup. It auto-accepts approval prompts and terminal confirmations inside Antigravity.

For the extension to work fully it needs Antigravity to be running with a CDP debug port.

> **Important:** Do not use port `9000`. Antigravity's internal language server already occupies that port, so CDP will silently fail to bind. Use `9222` instead (the standard Chrome DevTools Protocol port).

Two ways to set that up:

### Option A — Save a launcher from the control panel, then run it

1. Open Antigravity in the noVNC browser tab.
2. Click the **Auto Accept Panel** status item in the bottom-right of Antigravity.
3. Set the CDP port to `9222` and click **Save Port**.
4. Click **Save IDE Launcher...** and save it to `/home/vscode/Desktop/`.
5. Open the VS Code terminal and run:

```bash
chmod +x /home/vscode/Desktop/start-antigravity-cdp-9222.sh
/home/vscode/Desktop/start-antigravity-cdp-9222.sh
```

This restarts Antigravity with `--remote-debugging-port=9222` so the extension can connect.

### Option B — `start.sh` already does this (recommended)

`start.sh` already passes `--remote-debugging-port=9222` to Antigravity, so CDP is active every time you run it. Just run `bash start.sh` as usual, then in the Auto Accept control panel set the CDP port to `9222`, click **Save Port**, and turn on **Auto Accept**.

## Notes

- Base image: `mcr.microsoft.com/devcontainers/base:noble`
- Browser access is forwarded on port `6080`
- The VNC password is hardcoded as `password`; update `start.sh` if you want a different one
- Antigravity is also available in the terminal as `antigravity`
