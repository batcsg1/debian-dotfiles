# dotfiles — ROG Mech

Hyprland desktop on Debian, themed after `hypr/wallpapers/two-kereru.jpg`:
two kererū (New Zealand wood pigeons) perched in the firs, under a pale sky.
The lock screen uses `hypr/wallpapers/kereru-on-douglas-fir.jpeg`.

## Palette

The hues are sampled from the photo; the accents are lifted in brightness, since
the plumage itself is nearly black on a screen.

| Role        | Hex       | Where it comes from                   |
|-------------|-----------|---------------------------------------|
| crust       | `#0a0f0c` | wingtip black                         |
| base        | `#0f1511` | bib shadow                            |
| mantle      | `#141c17` | deep in the firs                      |
| surface0    | `#1b251f` | fir in shade                          |
| surface1    | `#27342c` | fir branches                          |
| surface2    | `#3a4a40` | far hillside trees                    |
| overlay     | `#5a6c61` | hazy bush                             |
| steel       | `#9aabad` | slate wing coverts and roofs          |
| subtext     | `#b5c4c4` | high cloud                            |
| text        | `#e3e8e3` | white breast                          |
| chrome      | `#f7f9f5` | breast in full light                  |
| accent      | `#8cb88f` | green of the head and neck            |
| accent_hi   | `#f7f9f5` | breast in full light                  |
| accent_mid  | `#5f8a68` | mossy neck                            |
| accent_deep | `#7a4250` | plum of the back and wings            |
| accent_bg   | `#17251b` | green shadow                          |
| volt        | `#b6d4e6` | pale sky                              |
| volt_dim    | `#8eaec5` | deeper sky                            |
| blue        | `#7ba3c4` | sky, for code types and git changes   |
| green       | `#7fb04f` | new fir tips                          |
| amber       | `#d9a94a` | fir cones                             |
| red         | `#f2614f` | coral bill, alerts only               |

The kererū's green is the accent, with its wing plum in gradients and falloffs.
Volt (sky blue) is used sparingly (links, git branch, network speed, urgent
states). The coral of the bill is kept only for things that need attention:
high load, critical temperature, low battery, lost connection, errors and
deletions. Corners are square everywhere to match the ROG eye.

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
- `hypr/scripts/rgb-beat.py` (started by Hyprland: loads that profile, then pulses the RGB to the bass of whatever is playing, from wing plum up to plumage green; `--test` flashes for 5 seconds. It follows the output the playing app uses; `--list` shows the outputs and `--output "Built-in"` pins one. Needs playerctl and parec, and each header's LED count set in OpenRGB, e.g. `openrgb --noautoconnect -d 0 -z 0 -sz 60 -m direct -c 30FF40` for the first)
- `tty-clock/rog-mech.sh` (wrapper with the clock's flags; tty-clock has no config file and inherits kitty's ANSI colours. SUPER + C opens it floating)
- `gtk/` (GTK 2/3/4 settings, copied by `install.sh`; UI and hyprlock font Iosevka Nerd Font, from the Nerd Fonts releases)
- `pipes/rog-mech.sh` (pipes.sh wrapper, Debian package `pipes-sh`; installed as `pipes`; green, plum and sky pipes from kitty's ANSI colours)
- `cool-retro-term/rog-mech.json` (profile; `rog-mech.sh` stores it in cool-retro-term's database and opens it, bound to SUPER + ALT + T. Flat screen on purpose: curvature draws a fixed grey bezel)
- `nwg-dock-hyprland/style.css` (dock; `launch.sh` starts one at the bottom of every monitor at Hyprland startup. Not packaged for Debian 13, build it from [source](https://github.com/nwg-piotr/nwg-dock-hyprland))
- `immich/magnetic-mastery.css` (still the earlier mint palette; custom CSS for the Immich web app; paste into Administration › Settings › Theme Settings › Custom CSS, dark mode)
- `nextcloud/magnetic-mastery.css` (still the earlier mint palette; custom CSS for Nextcloud; paste into Administration settings › Theming › Custom CSS, with the primary colour set to `#71DFB6` and the dark theme)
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
