local repo = "https://raw.githubusercontent.com/rtyuyuwyuw1/Velocity.cat-ui-library/refs/heads/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = getgenv().Options
local Toggles = getgenv().Toggles

Library.ShowToggleFrameInKeybinds = true
Library.NotifySide = "Left"

local Window = Library:CreateWindow({
	AutoShow = true,
	Resizable = true,
	UnlockMouseWhileOpen = true,
	NotifySide = "Left",
	Size = UDim2.fromOffset(700, 450),
	NotifyConfig = {
        HighlightText = { "velocity.cat" },
    }
})

local BlurModule = Library:CreateBlurModule(Window.Inner)

local Tabs = {
	Combat = Window:AddTab("combat"),
	Misc = Window:AddTab("misc"),
	Config = Window:AddTab("config"),
}

local AimbotSub = Tabs.Combat:AddSection("aimbot")
local SilentSub = Tabs.Combat:AddSection("silent")

local AimbotLeft = AimbotSub:AddLeftCard("main")

local AimbotToggle = AimbotLeft:AddToggle("AimbotToggle", {
	Text = "aimbot",
	Tooltip = "enables aimbot",
	Default = false,
	Key = "None",
	Mode = "toggle",
	Callback = function(Value)
		print("[cb] Aimbot:", Value)
	end,
})

AimbotLeft:AddSlider("AimbotFOV", {
	Text = "fov",
	Default = 120,
	Min = 10,
	Max = 360,
	Rounding = 0,
	Unit = "°",
	Callback = function(Value)
		print("[cb] FOV:", Value)
	end,
})

AimbotLeft:AddDropdown("AimbotPart", {
	Text = "part",
	Values = { "head", "torso", "nearest" },
	Default = 1,
	Multi = false,
	Callback = function(Value)
		print("[cb] Target Part:", Value)
	end,
})

local AimbotPopup = AimbotLeft:AddPopup("AimbotPopup", 200)

AimbotPopup:AddToggle("AimbotPopupCircle", {
	Text = "show fov",
	Default = true,
})

AimbotPopup:AddSlider("AimbotPopupSmoothing", {
	Text = "smoothness",
	Default = 5,
	Min = 1,
	Max = 20,
	Rounding = 1,
})

AimbotLeft:AddLabel("keybind"):AddKeyPicker("AimbotKey", {
	Default = "MB2",
	SyncToggleState = false,
	Mode = "Toggle",
})

local AimbotRight = AimbotSub:AddRightCard("extras")

AimbotRight:AddToggle("AimbotFOVVisible", {
	Text = "show fov",
	Default = true,
})

AimbotRight:AddLabel("color"):AddColorPicker("AimbotFOVColor", {
	Default = Color3.fromRGB(255, 60, 60),
	Title = "color",
	Transparency = 0.5,
	Callback = function(Value, Transparency)
		print("[cb] FOV Color:", Value, "| Transparency:", Transparency)
	end,
})
local SilentLeft = SilentSub:AddLeftCard("Main")

SilentLeft:AddToggle("SilentToggle", {
	Text = "silent aim",
	Default = false,
	Key = "Q",
	Mode = "hold on",
	Excludes = AimbotToggle,
})

SilentLeft:AddSlider("SilentChance", {
	Text = "hit chance",
	Default = 100,
	Min = 0,
	Max = 100,
	Rounding = 0,
	Unit = "%",
})

SilentLeft:AddDropdown("SilentMethod", {
	Text = "method",
	Values = { "Mouse", "Camera" },
	Default = 1,
	Multi = false,
})

local SilentRight = SilentSub:AddRightCard("Filters")

SilentRight:AddDropdown("SilentTarget", {
	SpecialType = "Player",
	ExcludeLocalPlayer = true,
	Text = "Ignore Players",
	Multi = true,
})

local MiscSub = Tabs.Misc:AddSection("interface")
local InterfaceLeft = MiscSub:AddLeftCard("Watermark")

local WatermarkToggle = InterfaceLeft:AddToggle("WatermarkEnabled", {
	Text = "watermark",
	Default = true,
	Callback = function(Value)
		Library:SetWatermarkVisibility(Value)
	end,
})

local WatermarkPopup = InterfaceLeft:AddPopup("WatermarkPopup", 200)

local WatermarkSections = {
	{ "WatermarkFPS", "fps", "ShowFps" },
	{ "WatermarkPing", "ping", "ShowPing" },
	{ "WatermarkTime", "time", "ShowTime" },
	{ "WatermarkUser", "user", "ShowUser" },
	{ "WatermarkMap", "map", "ShowMap" },
	{ "WatermarkTick", "tick rate", "ShowTick" },
	{ "WatermarkVelocity", "velocity", "ShowVelocity" },
}

for _, Entry in ipairs(WatermarkSections) do
	WatermarkPopup:AddToggle(Entry[1], {
		Text = Entry[2],
		Default = true,
		Callback = function(Value)
			Library:SetWatermarkOptions({ [Entry[3]] = Value })
		end,
	})
end

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()

Library.ToggleKeybind = "Insert"

ThemeManager:SetFolder("velocity.cat")
SaveManager:SetFolder("velocity.cat")

SaveManager:BuildConfigSection(Tabs.Config)

ThemeManager:LoadDefault()
SaveManager:LoadAutoloadConfig()

Library:Notify("velocity.cat loaded", 3)
