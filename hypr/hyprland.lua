-- Hyprland config — ROG Mech theme, Kererū palette
-- Reference: https://wiki.hypr.land/Configuring/Start/

-------------------
---- PALETTE ----
-------------------

-- Two kererū in a fir, sourced from wallpapers/two-kereru.jpg (full palette in README.md)
local colors = {
	accent = "8cb88f",
	accentDeep = "7a4250",
	sky = "b6d4e6",
	overlay = "5a6c61",
	surface = "1b251f",
}

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Left -> centre -> right
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
-- the AOC on DP-1 only offers 60 Hz at 1080p, and the NVIDIA driver rejects a custom 75 Hz mode
hl.monitor({ output = "DP-1", mode = "1920x1080@60", position = "1920x0", scale = 1 })
hl.monitor({ output = "DP-2", mode = "1920x1080@144", position = "3840x0", scale = 1 })

---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "kitty"
local retroTerm = "~/.config/cool-retro-term/rog-mech.sh" -- opens in the ROG Mech profile
local fileManager = "kitty -e yazi"
-- floats over the other windows (see the tty-clock window rule); ESC closes it, DELETE already closes any window
-- fullscreen screensaver; pipes quits on any key, which closes the window
local pipes = "kitty --class pipes --start-as=fullscreen -o font_size=12 ~/.config/pipes/rog-mech.sh"
local clock = "kitty --class tty-clock -o 'map escape close_window' ~/.config/tty-clock/rog-mech.sh"
local menu = "~/.config/wofi/drun.sh"
local browser = "brave-origin-nightly"
local lock = "hyprlock"
local managementMenu = "~/.config/wofi/powermenu.fish"
local power = "~/.config/hypr/scripts/power.sh"

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
	hl.exec_cmd("waybar")
	hl.exec_cmd("~/.config/hypr/scripts/net-notify.sh") -- mako notification when the internet drops
	hl.exec_cmd("/usr/lib/x86_64-linux-gnu/libexec/polkit-kde-authentication-agent-1") -- password prompts for pkexec (pacmangr-gui)
	hl.exec_cmd("~/.config/nwg-dock-hyprland/launch.sh")
	hl.exec_cmd("exec hyprpaper")
	--hl.exec_cmd("mpvpaper -p -o 'no-audio loop hwdec=auto' '*' ~/.config/hypr/wallpapers/rog_mech_live.mp4")
	--hl.exec_cmd("sleep 2 && exec hyprflow restore")
	hl.exec_cmd("~/.config/hypr/scripts/rgb-beat.py") -- loads the rog-mech RGB profile, then pulses to the beat of whatever is playing
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- See https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 20,
		border_size = 2,

		-- plumage green/plum/sky gradient that spins around the focused window
		col = {
			active_border = {
				colors = {
					"rgb(" .. colors.accent .. ")",
					"rgb(" .. colors.accentDeep .. ")",
					"rgb(" .. colors.sky .. ")",
					"rgb(" .. colors.accentDeep .. ")",
					"rgb(" .. colors.accent .. ")",
				},
				angle = 45,
			},
			inactive_border = { colors = { "rgba(" .. colors.surface .. "aa)" } },
		},

		resize_on_border = false,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 0,
		rounding_power = 2,

		active_opacity = 1.0,
		inactive_opacity = 1.0,

		shadow = {
			enabled = true,
			range = 10,
			render_power = 3,
			color = 0x408cb88f, -- faint green glow on the focused window
			color_inactive = 0x99000000,
		},
		blur = {
			enabled = true,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
	},

	animations = {
		enabled = true,
	},

	dwindle = {
		preserve_split = true,
	},

	master = {
		new_status = "master",
	},

	scrolling = {
		fullscreen_on_one_column = true,
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true, -- hyprpaper draws the wallpaper
	},

	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",

		follow_mouse = 1,
		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

		touchpad = {
			natural_scroll = false,
		},
	},
})

----------------------
---- ANIMATIONS ----
----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

-- spinning border gradient
hl.animation({ leaf = "borderangle", enabled = true, speed = 50, bezier = "linear", style = "loop" })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

---------------
---- INPUT ----
---------------

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

---------------------
---- KEYBINDINGS ----
---------------------

-- See https://wiki.hypr.land/Configuring/Basics/Binds/
local mainMod = "SUPER"

-- Apps
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + ALT + T", hl.dsp.exec_cmd(retroTerm))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(clock))
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd(pipes))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd(managementMenu))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region"))

-- Session
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(lock))
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd("hyprflow save"))
hl.bind(mainMod .. " + X", hl.dsp.exit())

-- Power: plain = immediate (as shown on the lock screen), SHIFT = confirm first
hl.bind(mainMod .. " + ALT + S", hl.dsp.exec_cmd("systemctl poweroff"))
hl.bind(mainMod .. " + ALT + R", hl.dsp.exec_cmd("systemctl reboot"))

-- Poweroff and reboot menus
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(power .. " poweroff"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd(power .. " reboot"))

-- Windows
hl.bind("DELETE", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("~/.config/hypr/scripts/minimize-all.sh")) -- minimise / restore every window
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only

-- close ALL windows on every workspace
hl.bind(
	mainMod .. " + SHIFT + Q",
	hl.dsp.exec_cmd(
		[[hyprctl clients -j | jq -r '.[].address' | xargs -I{} hyprctl dispatch 'hl.dsp.window.close({ window = "address:{}" })']]
	)
)

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Multimedia keys
local media = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), media)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), media)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), media)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), media)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), media)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), media)

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- wofi opens just above the dock, so it slides up from it like a start menu
hl.layer_rule({
	name = "slide-wofi",
	match = { namespace = "^wofi$" },
	animation = "slide",
})

-- both sit in the "top" layer; a higher order keeps the dock in front, so wofi
-- rises from behind it
hl.layer_rule({
	name = "dock-above-wofi",
	match = { namespace = "^nwg-dock$" },
	order = 1,
})

-- frosts the wallpaper behind Waybar's translucent grey tabs; ignore_alpha leaves
-- the empty gaps between the tabs clear
hl.layer_rule({
	name = "blur-waybar",
	match = { namespace = "^waybar$" },
	blur = true,
	ignore_alpha = 0.5,
})

hl.window_rule({
	match = { class = ".*" },
	min_size = { 300, 200 },
})

hl.window_rule({
	match = { float = true },
	size = "60% 60%",
})

hl.window_rule({
	-- Ignore maximize requests from all apps
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

hl.window_rule({
	name = "float-tty-clock",
	match = { class = "^tty-clock$" },
	float = true,
	center = true,
	size = "monitor_w*0.4 monitor_h*0.4",
})

hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})
