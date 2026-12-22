# dotfiles — ROG Mech

Hyprland desktop on Debian, themed after
`hypr/wallpapers/magnetic-mastery-venom-jade-mint-hud-3840x2160.png`:
the ROG eye in mint, pressed into a sea of jade particles with venom green
running through it.

## Palette

| Role        | Hex       | Where it comes from                   |
|-------------|-----------|---------------------------------------|
| crust       | `#000805` | darkest hollows                       |
| base        | `#000c07` | green-black backdrop                  |
| mantle      | `#02170e` | deep troughs                          |
| surface0    | `#062217` | particles in shadow                   |
| surface1    | `#0d3325` | shaded particles                      |
| surface2    | `#164a38` | emerald swell                         |
| overlay     | `#1f644c` | dim ridges                            |
| steel       | `#49af8d` | jade                                  |
| subtext     | `#8fcfb8` | pale jade                             |
| text        | `#bdf7e9` | light mint                            |
| chrome      | `#e6fff8` | specular highlights                   |
| accent      | `#71dfb6` | mint crests and HUD lines             |
| accent_hi   | `#e6fff8` | bloom                                 |
| accent_mid  | `#49af8d` | jade falloff                          |
| accent_deep | `#328568` | dark jade under the crests            |
| accent_bg   | `#08291c` | green shadow                          |
| volt        | `#82e67d` | venom glints                          |
| volt_dim    | `#48b351` | venom                                 |
| blue        | `#4fb3c4` | teal glints (code types, git changes) |
| red         | `#ff4d5e` | alerts only                           |

Mint is the accent; volt (venom green) is used sparingly (links, git branch,
network speed, urgent states). Red is kept only for things that need
attention: high load, critical temperature, low battery, lost connection,
errors and deletions. Corners are square everywhere to match the ROG eye.

The palette is repeated in each tool's native format:

- `kitty/theme.conf`
- `waybar/colors.css`, `wofi/colors.css` and `nwg-dock-hyprland/colors.css` (GTK `@define-color`, keep in sync)
- `starship/starship.toml` (`[palettes.rog_mech]`)
- `starship/proxmox.toml` (same prompt in Proxmox orange for the Proxmox host; copy to `/root/.config/starship.toml` there)
- `btop/themes/rog-mech.theme`
- `hypr/hyprland.lua` (`colors` table), `hypr/hyprlock.conf` (variables)
- `fastfetch/config.jsonc`, `mako/config`
- `nvim/lua/plugins/colorscheme.lua` (LazyVim + tokyonight, `rog` table)
- `vscode/settings.json` (VS Code settings, Iosevka, copied by `install.sh`; database connections are kept out)
- `vscode/rog-mech-theme/` (local extension, linked into `~/.vscode/extensions`; select "ROG Mech")
- `openrgb/rog-mech.sh` (sets motherboard RGB and saves `openrgb/rog-mech.orp`, loaded at Hyprland startup)
- `tty-clock/rog-mech.sh` (wrapper with the clock's flags; tty-clock has no config file and inherits kitty's ANSI colours. SUPER + C opens it floating)
- `gtk/` (GTK 2/3/4 settings, copied by `install.sh`; UI and hyprlock font Iosevka Nerd Font, from the Nerd Fonts releases)
- `pipes/rog-mech.sh` (pipes.sh wrapper, Debian package `pipes-sh`; installed as `pipes`; mint, venom and light mint pipes from kitty's ANSI colours)
- `cool-retro-term/rog-mech.json` (profile; `rog-mech.sh` stores it in cool-retro-term's database and opens it, bound to SUPER + ALT + T. Flat screen on purpose: curvature draws a fixed grey bezel)
- `nwg-dock-hyprland/style.css` (dock; `launch.sh` starts one at the bottom of every monitor at Hyprland startup. Not packaged for Debian 13, build it from [source](https://github.com/nwg-piotr/nwg-dock-hyprland))
- `immich/magnetic-mastery.css` (custom CSS for the Immich web app; paste into Administration › Settings › Theme Settings › Custom CSS, dark mode)
- `nextcloud/magnetic-mastery.css` (custom CSS for Nextcloud; paste into Administration settings › Theming › Custom CSS, with the primary colour set to `#71DFB6` and the dark theme)
  `hypr/scripts/steam-apps.sh` gives each installed Steam game its own `steam_app_<id>.desktop` so it can be pinned; rerun after installing a game

## Install

```sh
./install.sh   # symlinks each directory into ~/.config, backing up what's there
```

## Keybinds (SUPER)

| Key            | Action                        |
|----------------|-------------------------------|
| T / F / B / M  | terminal / yazi / browser / launcher |
| ALT + T        | cool-retro-term               |
| C              | tty-clock (floating, ESC or DELETE closes) |
| ALT + P        | pipes (fullscreen, any key closes) |
| SHIFT + M      | power menu                    |
| ALT + S        | region screenshot             |
| L              | lock                          |
| Q              | save session (hyprflow)       |
| X              | exit Hyprland                 |
| S / R          | shutdown / reboot (immediate) |
| SHIFT + P / R  | shutdown / reboot (confirm)   |
| V / P / J      | float / pseudo / toggle split |
| D              | minimise / restore all windows (every workspace) |
| DELETE         | close window                  |
| SHIFT + Q      | close every window            |
