# NixOS Configuration

NixOS flake built with `flake-parts`, native NixOS modules, `hjem` + `hjem-impure`, and `disko`.

## Structure

```text
├── flake.nix          # Flake entrypoint (flake-parts, disko, hjem, hjem-impure)
├── hosts/             # Host configs, hardware, identity, SSH keys & overrides
│   └── fa507nur/
├── lib/               # Gruvbox Material Dark palette & helpers
├── modules/           # Parameterized NixOS modules (user + hjem-impure, disko-btrfs)
├── pkgs/              # Standalone packages exposed via self.packages
├── system/            # System & hjem feature modules
│   ├── core/          # Bootloader, locale, Nix settings & nixpkgs registry pin
│   ├── shell/         # Editors, Fish, Git, CLI tools
│   ├── desktop/       # Niri Wayland session, bar, launcher, notifications, theming
│   ├── services/      # Audio, libvirt, network, printing (+ opt-in openssh, sunshine)
│   └── apps/          # Btop, Firefox, KeePassXC, media & desktop apps
└── templates/         # Flake templates (wifi-toys)
```

## Usage

```fish
# Format Nix files:
nix fmt

# Run statix, deadnix, and formatting checks:
nix flake check

# Build without switching and compare closure against the running system:
nix build .#nixosConfigurations.fa507nur.config.system.build.toplevel -o result
nix run nixpkgs#nvd -- diff /run/current-system ./result

# Test live or switch permanently:
nh os test .
nh os switch .

# Turn hjem symlinks into mutable copies for quick dotfile edits
# (overwritten on the next rebuild via hjem.clobberByDefault = true):
hjem-impure
```

## Standalone Packages & Templates

```fish
nix run .#audio-menu
nix run .#tailscale-menu
nix run .#ocr-screenshot
nix flake init -t .#wifi-toys
```

## Adapting for Another Machine

1. Copy `hosts/fa507nur/` to `hosts/<your-host>/` and register it in `hosts/default.nix`.
2. Update `my.user.*`, `my.disko.device`, `users.users.<name>.initialPassword`, `authorized_keys`, `hardware.nix`, `monitors.kdl`, `windowrules.kdl`, and EasyEffects presets/autoloads (`internal-mic.json`, `headphones-*.json`).
3. Shared modules under `system/` contain no personal keys, emails, or hardware IDs; host-overridable defaults include the `Europe/Kyiv` timezone in `system/core/locale.nix` and `us,ua` keyboard layout in `system/desktop/niri/`.
