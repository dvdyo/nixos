# NixOS Configuration (v2)

Clean, `fufexan`-inspired NixOS flake built around **`flake-parts`**, native **NixOS `programs.*`**, **`hjem`** + **`hjem-impure`** (no Home Manager, no `hjem-rum`), **`disko`**, and standalone **`pkgs/`** exposed via **`self.packages`** (no `nixpkgs` overlay).

## Structure

```text
├── flake.nix          # Thin flake-parts entrypoint (nixpkgs, flake-parts, disko, hjem, hjem-impure)
├── hosts/             # Host entrypoints, hardware, personal identity, SSH keys & overrides
│   └── fa507nur/
├── lib/               # Shared Gruvbox Material Dark palette & helpers
├── modules/           # Reusable parameterized NixOS modules (user + hjem-impure, disko-btrfs)
├── pkgs/              # Standalone callPackage scripts via self.packages (dmenus/*, ocr-screenshot, cliphist-volatile)
├── system/            # Unified NixOS + hjem feature modules
│   ├── core/          # Bootloader, locale, Nix daemon & registry pinning
│   ├── shell/         # Editors, Fish, Git, CLI tools (incl. ADB)
│   ├── desktop/       # Niri Wayland session (foot.nix, gammastep.nix, session.nix, waybar, fuzzel, mako, …)
│   ├── services/      # Audio, libvirt, network, printing (+ opt-in openssh, sunshine)
│   └── apps/          # Btop, Firefox, KeePassXC, media & desktop apps
└── templates/         # Exposed flake templates (wifi-toys)
```

## Quick Start & Verification

```fish
cd ~/nixos-v2
git init && git add .

# Run lint, dead-code, formatting, and full NixOS evaluation/build checks:
nix flake check

# Build without switching & compare closure against your current system:
nix build .#nixosConfigurations.fa507nur.config.system.build.toplevel -o result-v2
nix run nixpkgs#nvd -- diff /run/current-system ./result-v2

# Test live before switching:
nh os test ~/nixos-v2
# Switch permanently:
nh os switch ~/nixos-v2

# Optional: turn hjem symlinks into mutable copies for fast dotfile tweaking
# (reverted on the next rebuild):
hjem-impure
```

## Standalone Packages & Templates

```fish
nix run .#audio-menu
nix run .#tailscale-menu
nix run .#ocr-screenshot
nix flake init -t .#wifi-toys
```

## Forking / Running on Another Machine

1. Copy `hosts/fa507nur/` to `hosts/<your-host>/` and register it in `hosts/default.nix`.
2. Update `my.user.*`, `my.disko.device`, `users.users.<name>.initialPassword`, `hosts/<your-host>/authorized_keys`, `hardware.nix`, and `monitors.kdl`.
3. Shared modules under `system/` contain zero personal keys, emails, or hardware IDs, though a few personal defaults (such as the `Europe/Kyiv` timezone in `system/core/locale.nix` and `us,ua` keyboard layout in `system/desktop/niri/`) are configured and can be overridden per host.
