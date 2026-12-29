local mod = "ALT"
local term = "alacritty"
local scripts = "/home/peter/dotfiles/scripts/"

-- 4K 显示器:原生分辨率 + 1.5 倍缩放(逻辑 2560x1440),与 sway/config 一致
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = 1.5,
})

-- Unknown-1 是 GPU 驱动初始化失败时 simpledrm 的回退输出,分辨率由固件决定:
-- 只有 4K 时才缩放,1024x768 之类的低分辨率保持 1 倍
local function fallback_scale()
	for _, card in ipairs({ "card0", "card1" }) do
		local f = io.open("/sys/class/drm/" .. card .. "-Unknown-1/modes", "r")
		if f then
			local width = tonumber((f:read("*l") or ""):match("^(%d+)x"))
			f:close()
			if width and width >= 3840 then
				return 1.5
			end
		end
	end
	return 1
end

hl.monitor({
	output = "Unknown-1",
	mode = "preferred",
	position = "auto",
	scale = fallback_scale(),
})

hl.on("hyprland.start", function()
	hl.exec_cmd("noctalia -d")
	hl.exec_cmd("fcitx5 -d")
	hl.exec_cmd("systemctl --user restart pipewire wireplumber xdg-desktop-portal xdg-desktop-portal-hyprland")
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")

hl.config({
	general = {
		gaps_in = 10,
		gaps_out = 8,
		border_size = 2,
		col = {
			active_border = "rgb(cba6f7)",
			inactive_border = "rgb(313244)",
		},
		layout = "dwindle",
	},
	decoration = {
		rounding = 0,
		blur = { enabled = false },
		shadow = { enabled = false },
	},
	animations = {
		enabled = false,
	},
	xwayland = {
		force_zero_scaling = true,
	},
	input = {
		kb_options = "ctrl:nocaps",
		repeat_delay = 225,
		repeat_rate = 33,
		touchpad = {
			natural_scroll = true,
			tap_to_click = true,
		},
	},
})

hl.bind(mod .. " + Return", hl.dsp.exec_cmd(term))
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())
hl.bind(mod .. " + SHIFT + C", hl.dsp.exec_cmd("hyprctl reload"))

hl.bind(mod .. " + P", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
hl.bind(mod .. " + SHIFT + B", hl.dsp.exec_cmd("noctalia msg bar-toggle"))
hl.bind(mod .. " + comma", hl.dsp.exec_cmd("noctalia msg settings-toggle"))
hl.bind(mod .. " + CTRL + W", hl.dsp.exec_cmd("noctalia msg wallpaper-random"))
hl.bind(mod .. " + CTRL + L", hl.dsp.exec_cmd("loginctl lock-session"))

local directions = {
	H = "left",
	J = "down",
	K = "up",
	L = "right",
	Left = "left",
	Down = "down",
	Up = "up",
	Right = "right",
}

for key, direction in pairs(directions) do
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }), { repeating = true })
	hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }), { repeating = true })
end

for i = 1, 10 do
	local key = i % 10
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + S", hl.dsp.exec_cmd(scripts .. "win-stack.py on"))
hl.bind(mod .. " + W", hl.dsp.group.next(), { repeating = true })
hl.bind(mod .. " + SHIFT + W", hl.dsp.group.prev(), { repeating = true })
hl.bind(mod .. " + E", hl.dsp.exec_cmd(scripts .. "win-stack.py off"))

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind(mod .. " + SHIFT + minus", hl.dsp.window.move({ workspace = "special:scratch", follow = false }))
hl.bind(mod .. " + minus", hl.dsp.workspace.toggle_special("scratch"))

local resizes = {
	H = { -10, 0 },
	J = { 0, 10 },
	K = { 0, -10 },
	L = { 10, 0 },
	Left = { -10, 0 },
	Down = { 0, 10 },
	Up = { 0, -10 },
	Right = { 10, 0 },
}

hl.bind(mod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
	for key, delta in pairs(resizes) do
		hl.bind(key, hl.dsp.window.resize({ x = delta[1], y = delta[2], relative = true }), { repeating = true })
	end
	hl.bind("Return", hl.dsp.submap("reset"))
	hl.bind("Escape", hl.dsp.submap("reset"))
end)

local media = { locked = true, repeating = true }
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle"), media)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%"), media)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +5%"), media)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), media)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), media)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), media)

hl.bind("Print", hl.dsp.exec_cmd("grim - | wl-copy"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
hl.bind(mod .. " + CTRL + S", hl.dsp.exec_cmd('grim -g "$(slurp)" ~/Pictures/screenshot_$(date +%F_%T).png'))

hl.bind(mod .. " + G", hl.dsp.exec_cmd(scripts .. "agent-float-toggle.sh"))

hl.window_rule({
	name = "float-android-emulator",
	match = { class = "^(Android Emulator)$", title = "(?i)Android Emulator" },
	float = true,
})

hl.window_rule({
	name = "agent-float",
	match = { class = "^(agent-float)$" },
	float = true,
	size = "400 650",
	center = true,
	workspace = "special:agent silent",
})
