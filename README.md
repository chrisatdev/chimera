# Chimera

A root-refusing Arch Linux installer for a personal pentesting workstation: Hyprland themed with [HyDE](https://github.com/HyDE-Project/HyDE), a terminal-heavy toolchain, and a security lab setup in one script.

The name is deliberate: a chimera is a hybrid creature, and this setup fuses HyDE's Wayland desktop, offensive security tooling, and a software development stack into one reproducible machine.

```text
   ⠀⠀⣠⣶⣿⢿⣶⣦⡀
   ⢀⣾⡿⠁⠀⠀⠈⢻⣷
   ⢸⣿⠁⠀⠀⠀⠀⣸⡿⠀⠀⠀⠀⠀⠐⠋⠉⠙⠻⢷⣦⡀⠘⣦
   ⢿⣿⠀⠀⠀⠀⣾⠋⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠻⣿⣄⢸⣧
   ⢸⣿⣧⠀⠀⠀⠻⣄⣀⣀⣀⡀⠀⠀⠀⠀⠀⠘⢶⣶⣤⣿⣿⣾⣿⡄
   ⠀⢻⣿⣧⡀⠀⠀⠈⠉⠛⠛⠛⠳⠄⠀⠀⠀⠀⢠⣿⣿⣿⣿⣿⣽⣿⣄
   ⠀⠀⠹⣿⣿⣦⣀⠀⠀⠀⠀⣀⣀⣀⠀⠀⠀⠀⣿⣿⣿⣿⣿⠿⣿⣿⣿⡇
   ⠀⠀⠀⠈⠻⣿⣿⣷⣄⣰⣿⠟⠛⠻⣿⣆⠀⠸⣿⣿⣿⣿⡇⠀⠺⠏⠁
   ⠀⠀⠀⠀⠀⠈⠻⣿⣿⣿⠁⠀⠀⠀⠸⣿⡇⢸⣿⣿⣿⠿⣛⣀⣤⣤⣀⡀
   ⠀⠀⠀⠀⠀⠀⠀⢻⣿⣿⡀⠀⠀⠀⢀⣿⡇⢸⣿⡿⣨⣿⣿⢟⣿⣿⣿⣿⣦⣄
   ⠀⠀⠀⠀⠀⠀⠀⣸⣿⣿⠁⠀⠀⢀⣾⣿⣧⡼⣫⢾⣿⣿⣿⣾⣿⣿⣿⣿⣿⣿⣿⣿⣶
   ⠀⠀⠀⠀⠀⣀⣼⣿⣿⡟⣀⣠⣴⣿⣿⣿⣿⣿⣷⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠛⢿⠟
   ⠀⠀⢀⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣀⡄
   ⠀⣰⣿⡿⠋⣡⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡏⠉⢿⡿⠃
   ⢠⣿⡟⠀⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
   ⠈⣿⣷⣤⣼⣿⣿⣿⣿⡟⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠃⠉
   ⠀⠈⢛⣿⣿⣿⣿⡿⠟⠈⠻⣿⣿⣿⡇⠉⣹⣿⣿⣿⣿⠿⢿⣫⣾⣿⣷⡄
   ⠀⢠⣿⣿⠟⠉⠁⠀⠀⠀⣰⣿⣿⠟⠁⠀⠘⢿⣿⣿⣿⠀⠈⠻⢿⣿⣿⣿⡄
   ⠀⣼⣿⡏⠀⠀⠀⠀⠀⠀⠙⢿⣿⣄⠀⠀⠀⠀⢻⣿⣿⣇⠀⠀⠀⠙⠻⣿⣿⣦
   ⠀⣿⣿⣿⣶⡄⠀⠀⠀⠀⠀⠈⠻⢿⣿⡿⠆⠀⠀⢿⣿⣿⣦⣤⡀⠀⠀⠙⠻⣿⣿⣿⣷⡄
   ⠀⠈⠉⠉⠁⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠻⠿⠿⠿⠟⠀⠀⠀⠀⠀⠉⠉
```

## Quick path

1. Install a minimal Arch Linux system, log in as your regular user (not root), and clone this repo.
2. Run the installer from an interactive terminal — HyDE's restore step may ask a couple of questions:

   ```bash
   chmod +x chimera.sh
   ./chimera.sh
   ```

3. Log out and back in (group membership + zsh), then reboot before the first Hyprland session.
4. Start the desktop from a TTY with:

   ```bash
   Hyprland -c ${XDG_DATA_HOME:-$HOME/.local/share}/hypr/hyde.lua
   # or
   start-hyprland
   ```

## What it installs

| Area | Highlights |
|------|------------|
| Desktop | Hyprland + HyDE restore, Waybar, hyprpaper, hyprlock, hypridle, wlogout, screenshot/clipboard tools |
| Keybindings | `SUPER+Left/Right` workspaces, `SUPER+hjkl` focus, `SUPER+Shift+1..9` move window, `SUPER+Shift+q` close, `SUPER+b` Firefox, `SUPER+Enter` Alacritty + tmux, `SUPER+e` Yazi, `SUPER+Shift+e` Dolphin, `SUPER+Space` layout toggle, `Ctrl+Space` app launcher |
| Terminal | Alacritty, tmux + TPM, zsh (autosuggestions, syntax highlighting, completions), starship, fzf, zoxide, bat, eza, ripgrep, fd, lazygit, zellij, fastfetch |
| Files | Yazi with previews (chafa, ffmpegthumbnailer, poppler) + Dolphin (GUI); `y` wrapper cds to the last visited directory |
| Editor | Neovim with [chrisatdev/neovim-config](https://github.com/chrisatdev/neovim-config) |
| Development | Python, Go, Rust, Node.js, npm, uv, pipx, gopls, rust-analyzer, opencode |
| Pentest | nmap, ffuf, gobuster, dirb, nikto, whatweb, sqlmap, hashcat, impacket, netexec, responder, bettercap, metasploit, zaproxy, hydra, john, wireshark-qt, tcpdump, trufflehog, bloodhound, evil-winrm-py, SecLists, Burp Suite, pwncat-cs |
| Labs | QEMU + libvirt + virt-manager, Docker, WireGuard, OpenVPN |
| Host security | KeePassXC, Tor, proxychains-ng, usbguard, firejail, LibreWolf |
| Browsers | Firefox, Google Chrome, LibreWolf |

## Details that matter

- **Never run as root.** The script exits if `EUID` is 0 and uses `sudo` only where required.
- **AUR** is handled by `yay-bin`, bootstrapped automatically on first run.
- **HyDE** is installed with `(cd ~/HyDE/Scripts && ./install.sh -r)` — the restore step only, which avoids the invasive pre-install that rewrites the bootloader, pacman, or display manager.
- **Hyprland overrides** live in `~/.config/hypr/hyprland.lua` (loaded last by HyDE); colliding HyDE defaults are unbound before the custom binds are added.
- **Root mirrors your shell.** `sudo -i` gets zsh as login shell plus symlinks to your zsh, starship, neovim, tmux, alacritty, fastfetch, bat, yazi, and lazygit configs. Root history and zcompdump stay isolated in `/root/.config/zsh`.
- **Fastfetch** is configured in `~/.config/fastfetch/config.jsonc` with `logo/chimera.txt` (lion + goat horns/beard + serpent tail). HyDE restores its config with *preserve*, so this custom config survives future `install.sh -r` runs.
- **Interactive terminal required.** HyDE's restore step may prompt; run the script in a real terminal, not a pipe.

## Verify

- `bash -n chimera.sh` passes.
- After install, open a new shell: `zsh`, `starship`, `tmux`, `nvim`, and `fastfetch` (Chimera logo) should all work.
- `sudo -i` should show the same prompt and configs.
- Keybindings match the table above.

## Troubleshooting

- **Package downloads fail or time out:** refresh the Arch mirror list and re-run — completed downloads stay cached:
  ```bash
  sudo reflector --latest 20 --sort rate --protocol https --save /etc/pacman.d/mirrorlist
  ```
  The script retries failed pacman/yay transactions 3 times and passes `--disable-download-timeout` to pacman.
- **`yay` appears stuck on `neo4j-community` (BloodHound dependency):** its `check()` runs about an hour of Maven integration tests. The script passes `--mflags "--nocheck"` to skip them; partial builds stay cached, so reboot and re-run if it already froze the VM.
- **`rust` conflicts with `rustup`:** the script keeps `rustup` and skips the repo `rust` package automatically.
- **`pacman` asks for a provider:** the script preselects `qt6-multimedia-ffmpeg` and `jdk-openjdk` when no provider is installed yet.

## Next step

Push the initial commit, then keep the script as the single source of truth for the workstation:

```bash
git push -u origin main
```
