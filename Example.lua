local repo = "https://raw.githubusercontent.com/rtyuyuwyuw1/Velocity.cat-ui-library/refs/heads/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = getgenv().Options
local Toggles = getgenv().Toggles

Library.ShowToggleFrameInKeybinds = true
Library.NotifySide = "Left"

Library:SetWatermarkOptions({
    User = game.Players.LocalPlayer.Name,
})

local Window = Library:CreateWindow({
	AutoShow = true,
	Resizable = true,
	UnlockMouseWhileOpen = true,
	NotifySide = "Left",
	Size = UDim2.fromOffset(700, 450),
	NotifyConfig = {
		HighlightText = { "velocity.cat" },
	},
})

local BlurModule = Library:CreateBlurModule(Window.Inner)

local Tabs = {
	Ragebot = Window:AddTab("ragebot"),
	Legitbot = Window:AddTab("legitbot"),
	Player = Window:AddTab("player"),
	World = Window:AddTab("world"),
	Skins = Window:AddTab("skins", { Icon = "esp" }),
	Misc = Window:AddTab("misc"),
	Config = Window:AddTab("config"),
}

local WeaponGroups = {
	{ Name = "pistol", RagePrefix = "RagebotPistol", LegitPrefix = "LegitbotPistol" },
	{ Name = "smg", RagePrefix = "RagebotSMG", LegitPrefix = "LegitbotSMG" },
	{ Name = "rifle", RagePrefix = "RagebotRifle", LegitPrefix = "LegitbotRifle" },
	{ Name = "shotgun", RagePrefix = "RagebotShotgun", LegitPrefix = "LegitbotShotgun" },
	{ Name = "sniper", RagePrefix = "RagebotSniper", LegitPrefix = "LegitbotSniper" },
	{ Name = "lmg", RagePrefix = "RagebotLMG", LegitPrefix = "LegitbotLMG" },
}

local function BuildRagebotGroupSection(SectionObj, Prefix)
	local AimLeft = SectionObj:AddLeftCard("##ragebot_aimbot")
	AimLeft:AddToggle(Prefix .. "Enabled", { Text = "enabled", Default = false })
	AimLeft:AddToggle(Prefix .. "Silent", { Text = "silent", Default = false })
	AimLeft:AddToggle(Prefix .. "NoSpread", { Text = "no spread", Default = false })
	AimLeft:AddToggle(Prefix .. "DoubleTap", { Text = "double tap", Default = false })
	AimLeft:AddToggle(Prefix .. "ForceShotAir", { Text = "force shot in air", Default = false })
	AimLeft:AddToggle(Prefix .. "ForceShot", { Text = "force shot on ground", Default = false })
	AimLeft:AddToggle(Prefix .. "Extrapolation", { Text = "extrapolation", Default = false })
	AimLeft:AddSlider(Prefix .. "MaxExtrapolate", { Text = "max extrapolate", Default = 1, Min = 1, Max = 16, Rounding = 0, Unit = " tick(s)" })
	AimLeft:AddSlider(Prefix .. "MaxFOV", { Text = "max fov", Default = 180, Min = 1, Max = 180, Rounding = 0, Unit = "°" })
	AimLeft:AddSlider(Prefix .. "Hitchance", { Text = "hit chance", Default = 50, Min = 25, Max = 100, Rounding = 0, Unit = "%" })
	AimLeft:AddSlider(Prefix .. "MinDamage", { Text = "min damage", Default = 50, Min = 5, Max = 125, Rounding = 0 })

	AimLeft:AddToggle(Prefix .. "HitchanceOverride", { Text = "hit chance override", Default = false })
	local HCPopup = AimLeft:AddPopup("##hitchance_popup", 220)
	HCPopup:AddSlider(Prefix .. "HitchanceOverrideVal", { Text = "value##hc", Default = 50, Min = 0, Max = 100, Rounding = 0, Unit = "%" })

	AimLeft:AddToggle(Prefix .. "MinDamageOverride", { Text = "min damage override", Default = false })
	local MDPopup = AimLeft:AddPopup("##mindamage_popup", 220)
	MDPopup:AddSlider(Prefix .. "MinDamageOverrideVal", { Text = "value##md", Default = 50, Min = 0, Max = 130, Rounding = 0 })

	local ExtrasLeft = SectionObj:AddLeftCard("##ragebot_extras")
	ExtrasLeft:AddToggle(Prefix .. "ForceBodyAim", { Text = "force b-aim", Default = false })
	ExtrasLeft:AddToggle(Prefix .. "DynamicPointscale", { Text = "dynamic point scale", Default = false })
	ExtrasLeft:AddToggle(Prefix .. "DebugMultipoints", { Text = "debug multipoints", Default = false })
	ExtrasLeft:AddSlider(Prefix .. "Pointscale", { Text = "point scale", Default = 50, Min = 0, Max = 100, Rounding = 0, Unit = "%" })
	ExtrasLeft:AddDropdown(Prefix .. "Hitboxes", {
		Text = "hitboxes",
		Values = { "head", "chest", "stomach", "arms", "legs", "paws" },
		Default = 1,
		Multi = true,
	})

	local AARight = SectionObj:AddRightCard("##ragebot_antiaim")
	AARight:AddToggle(Prefix .. "AntiAim", { Text = "anti aim", Default = false })
	AARight:AddDropdown(Prefix .. "Pitch", {
		Text = "pitch",
		Values = { "none", "down", "up" },
		Default = 1,
		Multi = false,
	})
	AARight:AddToggle(Prefix .. "CompensateRoll", { Text = "compensate roll", Default = false })
	AARight:AddToggle(Prefix .. "ForceLeft", { Text = "force left", Default = false })
	AARight:AddToggle(Prefix .. "ForceRight", { Text = "force right", Default = false })
	AARight:AddToggle(Prefix .. "HideOnshot", { Text = "hide onshot", Default = false })
	AARight:AddToggle(Prefix .. "AvoidBackstab", { Text = "avoid backstab", Default = false })
	AARight:AddToggle(Prefix .. "DirectionIndicator", { Text = "direction indicator", Default = false })

	local AAIndPopup = AARight:AddPopup("##aa_indicator", 220)
	AAIndPopup:AddLabel("color##aa_ind"):AddColorPicker(Prefix .. "AAIndColor", { Default = Color3.fromRGB(255, 255, 255), Title = "color##aa_ind" })
	AAIndPopup:AddToggle(Prefix .. "AAIndGlow", { Text = "glow##aa_ind", Default = false })
	AAIndPopup:AddSlider(Prefix .. "AAIndGlowStrength", { Text = "glow strength##aa_ind", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

	local OtherbotsRight = SectionObj:AddRightCard("##ragebot_otherbots")
	OtherbotsRight:AddToggle(Prefix .. "AutoRevolver", { Text = "auto revolver", Default = false })

	OtherbotsRight:AddToggle(Prefix .. "Zeusbot", { Text = "zeusbot", Default = false })
	local ZBPopup = OtherbotsRight:AddPopup("##zb_settings", 220)
	ZBPopup:AddSlider(Prefix .. "ZBFOV", { Text = "max fov##zb", Default = 90, Min = 1, Max = 180, Rounding = 0, Unit = "°" })
	ZBPopup:AddToggle(Prefix .. "ZBDropAfter", { Text = "drop after##zb", Default = false })

	OtherbotsRight:AddToggle(Prefix .. "Knifebot", { Text = "knifebot", Default = false })
	local KBPopup = OtherbotsRight:AddPopup("##kb_settings", 220)
	KBPopup:AddSlider(Prefix .. "KBFOV", { Text = "max fov##kb", Default = 90, Min = 1, Max = 180, Rounding = 0, Unit = "°" })

	local PeekRight = SectionObj:AddRightCard("##ragebot_peek")
	PeekRight:AddToggle(Prefix .. "QuickPeek", { Text = "quick peek", Default = false })
	local QPPopup = PeekRight:AddPopup("##qp_colors", 220)
	QPPopup:AddLabel("base color##qp"):AddColorPicker(Prefix .. "QPBaseColor", { Default = Color3.fromRGB(255, 255, 255), Title = "base color##qp" })
	QPPopup:AddLabel("retracting color##qp"):AddColorPicker(Prefix .. "QPRetrackColor", { Default = Color3.fromRGB(255, 255, 255), Title = "retracting color##qp" })
	PeekRight:AddToggle(Prefix .. "DuckPeek", { Text = "duck peek", Default = false })
end

local function BuildLegitbotGroupSection(SectionObj, Prefix)
	local MasterLeft = SectionObj:AddLeftCard("##legitbot_master")
	MasterLeft:AddToggle(Prefix .. "Enabled", { Text = "enabled", Default = false })

	local AimLeft = SectionObj:AddLeftCard("##legitbot_aimbot")
	AimLeft:AddToggle(Prefix .. "Aimbot", { Text = "aimbot", Default = false })
	AimLeft:AddSlider(Prefix .. "FOV", { Text = "fov", Default = 10.0, Min = 0.5, Max = 30.0, Rounding = 1, Unit = "°" })
	AimLeft:AddSlider(Prefix .. "Smooth", { Text = "smooth", Default = 0, Min = 0, Max = 100, Rounding = 0 })
	AimLeft:AddDropdown(Prefix .. "Hitboxes", {
		Text = "hitboxes",
		Values = { "head", "chest", "stomach", "arms", "legs" },
		Default = 1,
		Multi = true,
	})
	AimLeft:AddToggle(Prefix .. "VisualizeFOV", { Text = "visualize fov", Default = false })

	local FOVPopup = AimLeft:AddPopup("##fov_color_popup", 220)
	FOVPopup:AddLabel("color"):AddColorPicker(Prefix .. "FOVColor", { Default = Color3.fromRGB(255, 255, 255), Title = "color##fov" })

	local RCSLeft = SectionObj:AddLeftCard("##legitbot_rcs")
	RCSLeft:AddToggle(Prefix .. "RCS", { Text = "recoil control", Default = false })
	local RCSPopup = RCSLeft:AddPopup("##rcs_popup", 220)
	RCSPopup:AddSlider(Prefix .. "RCSMin", { Text = "min##rcs", Default = 100, Min = 50, Max = 150, Rounding = 0, Unit = "%" })
	RCSPopup:AddSlider(Prefix .. "RCSMax", { Text = "max##rcs", Default = 100, Min = 50, Max = 150, Rounding = 0, Unit = "%" })

	RCSLeft:AddToggle(Prefix .. "StandaloneRCS", { Text = "standalone rcs", Default = false })
	local SRCSPopup = RCSLeft:AddPopup("##srcs_popup", 220)
	SRCSPopup:AddSlider(Prefix .. "SRCSStrength", { Text = "strength##srcs", Default = 100, Min = 0, Max = 100, Rounding = 0, Unit = "%" })
	SRCSPopup:AddSlider(Prefix .. "SRCSMin", { Text = "min##srcs", Default = 100, Min = 50, Max = 150, Rounding = 0, Unit = "%" })
	SRCSPopup:AddSlider(Prefix .. "SRCSMax", { Text = "max##srcs", Default = 100, Min = 50, Max = 150, Rounding = 0, Unit = "%" })

	local TriggerRight = SectionObj:AddRightCard("##legitbot_triggerbot")
	TriggerRight:AddToggle(Prefix .. "Triggerbot", { Text = "triggerbot", Default = false })
	TriggerRight:AddSlider(Prefix .. "TriggerDelay", { Text = "delay", Default = 0, Min = 0, Max = 250, Rounding = 0, Unit = " ms" })
	TriggerRight:AddSlider(Prefix .. "TriggerHitchance", { Text = "hitchance", Default = 0, Min = 0, Max = 100, Rounding = 0, Unit = "%" })
	TriggerRight:AddToggle(Prefix .. "TriggerHeadOnly", { Text = "head only", Default = false })
	TriggerRight:AddToggle(Prefix .. "Seeded", { Text = "seeded", Default = false })

	local OtherRight = SectionObj:AddRightCard("##legitbot_other")
	OtherRight:AddToggle(Prefix .. "Autowall", { Text = "autowall", Default = false })
	local AWPopup = OtherRight:AddPopup("##aw_popup", 220)
	AWPopup:AddSlider(Prefix .. "MinDamage", { Text = "min damage##aw", Default = 50, Min = 1, Max = 125, Rounding = 0 })
end

for _, Group in ipairs(WeaponGroups) do
	BuildRagebotGroupSection(Tabs.Ragebot:AddSection(Group.Name), Group.RagePrefix)
end

for _, Group in ipairs(WeaponGroups) do
	BuildLegitbotGroupSection(Tabs.Legitbot:AddSection(Group.Name), Group.LegitPrefix)
end

local PlayerEnemySub = Tabs.Player:AddSection("enemy")
local PlayerTeamSub = Tabs.Player:AddSection("team")
local PlayerLocalSub = Tabs.Player:AddSection("local")

local function BuildPlayerOverlaySection(SectionObj)
	local ESPLeft = SectionObj:AddLeftCard("##player_esp")
	ESPLeft:AddToggle("PlayerESPOverlay", { Text = "esp overlay", Default = false })

	ESPLeft:AddToggle("PlayerBox", { Text = "bounding box", Default = false })
	local BoxPopup = ESPLeft:AddPopup("##box_popup", 220)
	BoxPopup:AddDropdown("PlayerBoxStyle", { Text = "style##box", Values = { "full", "cornered" }, Default = 1, Multi = false })
	BoxPopup:AddToggle("PlayerBoxFill", { Text = "fill", Default = false })
	BoxPopup:AddToggle("PlayerBoxOutline", { Text = "outline", Default = false })
	BoxPopup:AddSlider("PlayerBoxCornerLen", { Text = "corner length", Default = 8, Min = 2, Max = 20, Rounding = 0 })
	BoxPopup:AddLabel("visible color##box"):AddColorPicker("PlayerBoxVisCol", { Default = Color3.fromRGB(255, 255, 255), Title = "visible color##box" })
	BoxPopup:AddLabel("occluded color##box"):AddColorPicker("PlayerBoxOccCol", { Default = Color3.fromRGB(255, 0, 0), Title = "occluded color##box" })

	ESPLeft:AddToggle("PlayerSkeleton", { Text = "skeleton", Default = false })
	local SkelPopup = ESPLeft:AddPopup("##skeleton_popup", 220)
	SkelPopup:AddDropdown("PlayerSkelMode", { Text = "mode##skel", Values = { "normal", "backtrack" }, Default = 1, Multi = false })
	SkelPopup:AddSlider("PlayerSkelThick", { Text = "thickness##skel", Default = 1.0, Min = 0.5, Max = 4.0, Rounding = 1 })
	SkelPopup:AddLabel("visible color##skel"):AddColorPicker("PlayerSkelVisCol", { Default = Color3.fromRGB(255, 255, 255), Title = "visible color##skel" })
	SkelPopup:AddLabel("occluded color##skel"):AddColorPicker("PlayerSkelOccCol", { Default = Color3.fromRGB(255, 0, 0), Title = "occluded color##skel" })

	ESPLeft:AddToggle("PlayerHealthBar", { Text = "health bar", Default = false })
	local HPPopup = ESPLeft:AddPopup("##health_popup", 220)
	HPPopup:AddDropdown("PlayerHPPos", { Text = "position##hp", Values = { "left", "top", "bottom" }, Default = 1, Multi = false })
	HPPopup:AddToggle("PlayerHPOutline", { Text = "outline##hp", Default = false })
	HPPopup:AddToggle("PlayerHPGradient", { Text = "gradient##hp", Default = false })
	HPPopup:AddToggle("PlayerHPShowVal", { Text = "show value##hp", Default = false })
	HPPopup:AddToggle("PlayerHPGlow", { Text = "glow##hp", Default = false })
	HPPopup:AddLabel("full color##hp"):AddColorPicker("PlayerHPFullCol", { Default = Color3.fromRGB(0, 255, 0), Title = "full color##hp" })
	HPPopup:AddLabel("low color##hp"):AddColorPicker("PlayerHPLowCol", { Default = Color3.fromRGB(255, 0, 0), Title = "low color##hp" })
	HPPopup:AddLabel("background##hp"):AddColorPicker("PlayerHPBgCol", { Default = Color3.fromRGB(0, 0, 0), Title = "background##hp" })
	HPPopup:AddLabel("outline color##hp"):AddColorPicker("PlayerHPOutCol", { Default = Color3.fromRGB(0, 0, 0), Title = "outline color##hp" })
	HPPopup:AddLabel("text color##hp"):AddColorPicker("PlayerHPTextCol", { Default = Color3.fromRGB(255, 255, 255), Title = "text color##hp" })
	HPPopup:AddLabel("glow color##hp"):AddColorPicker("PlayerHPGlowCol", { Default = Color3.fromRGB(255, 255, 255), Title = "glow color##hp" })
	HPPopup:AddSlider("PlayerHPGlowStr", { Text = "glow strength##hp", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

	ESPLeft:AddToggle("PlayerAmmoBar", { Text = "ammo bar", Default = false })
	local AmmoPopup = ESPLeft:AddPopup("##ammo_popup", 220)
	AmmoPopup:AddDropdown("PlayerAmmoPos", { Text = "position##ammo", Values = { "left", "top", "bottom" }, Default = 1, Multi = false })
	AmmoPopup:AddToggle("PlayerAmmoOutline", { Text = "outline##ammo", Default = false })
	AmmoPopup:AddToggle("PlayerAmmoGradient", { Text = "gradient##ammo", Default = false })
	AmmoPopup:AddToggle("PlayerAmmoShowVal", { Text = "show value##ammo", Default = false })
	AmmoPopup:AddToggle("PlayerAmmoGlow", { Text = "glow##ammo", Default = false })
	AmmoPopup:AddLabel("full color##ammo"):AddColorPicker("PlayerAmmoFullCol", { Default = Color3.fromRGB(0, 170, 255), Title = "full color##ammo" })
	AmmoPopup:AddLabel("low color##ammo"):AddColorPicker("PlayerAmmoLowCol", { Default = Color3.fromRGB(255, 170, 0), Title = "low color##ammo" })
	AmmoPopup:AddLabel("background##ammo"):AddColorPicker("PlayerAmmoBgCol", { Default = Color3.fromRGB(0, 0, 0), Title = "background##ammo" })
	AmmoPopup:AddLabel("outline color##ammo"):AddColorPicker("PlayerAmmoOutCol", { Default = Color3.fromRGB(0, 0, 0), Title = "outline color##ammo" })
	AmmoPopup:AddLabel("text color##ammo"):AddColorPicker("PlayerAmmoTextCol", { Default = Color3.fromRGB(255, 255, 255), Title = "text color##ammo" })
	AmmoPopup:AddLabel("glow color##ammo"):AddColorPicker("PlayerAmmoGlowCol", { Default = Color3.fromRGB(255, 255, 255), Title = "glow color##ammo" })
	AmmoPopup:AddSlider("PlayerAmmoGlowStr", { Text = "glow strength##ammo", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

	ESPLeft:AddToggle("PlayerName", { Text = "name", Default = false })
	local NamePopup = ESPLeft:AddPopup("##name_popup", 220)
	NamePopup:AddLabel("color##name"):AddColorPicker("PlayerNameCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##name" })

	ESPLeft:AddToggle("PlayerWeapon", { Text = "weapon", Default = false })
	local WepPopup = ESPLeft:AddPopup("##weapon_popup", 220)
	WepPopup:AddDropdown("PlayerWepDisplay", { Text = "display##wep", Values = { "text", "icon", "text + icon" }, Default = 1, Multi = false })
	WepPopup:AddLabel("text color##wep"):AddColorPicker("PlayerWepTextCol", { Default = Color3.fromRGB(255, 255, 255), Title = "text color##wep" })
	WepPopup:AddLabel("icon color##wep"):AddColorPicker("PlayerWepIconCol", { Default = Color3.fromRGB(255, 255, 255), Title = "icon color##wep" })

	ESPLeft:AddToggle("PlayerInfoFlags", { Text = "info flags", Default = false })
	local FlagsPopup = ESPLeft:AddPopup("##flags_popup", 220)
	FlagsPopup:AddDropdown("PlayerFlagsList", {
		Text = "flags##mc",
		Values = { "money", "armor", "kit", "scoped", "defusing", "flashed", "ping", "distance" },
		Default = 1,
		Multi = true,
	})
	FlagsPopup:AddLabel("money##flags"):AddColorPicker("FlagMoneyCol", { Default = Color3.fromRGB(150, 220, 100), Title = "money##flags" })
	FlagsPopup:AddLabel("armor##flags"):AddColorPicker("FlagArmorCol", { Default = Color3.fromRGB(100, 180, 255), Title = "armor##flags" })
	FlagsPopup:AddLabel("kit##flags"):AddColorPicker("FlagKitCol", { Default = Color3.fromRGB(100, 180, 255), Title = "kit##flags" })
	FlagsPopup:AddLabel("scoped##flags"):AddColorPicker("FlagScopedCol", { Default = Color3.fromRGB(100, 180, 255), Title = "scoped##flags" })
	FlagsPopup:AddLabel("defusing##flags"):AddColorPicker("FlagDefusingCol", { Default = Color3.fromRGB(255, 80, 80), Title = "defusing##flags" })
	FlagsPopup:AddLabel("flashed##flags"):AddColorPicker("FlagFlashedCol", { Default = Color3.fromRGB(255, 255, 100), Title = "flashed##flags" })
	FlagsPopup:AddLabel("distance##flags"):AddColorPicker("FlagDistanceCol", { Default = Color3.fromRGB(255, 255, 255), Title = "distance##flags" })

	ESPLeft:AddToggle("PlayerOOFArrows", { Text = "oof arrows", Default = false })
	local OOFPopup = ESPLeft:AddPopup("##oof_popup", 220)
	OOFPopup:AddToggle("PlayerOOFGlow", { Text = "glow##oof", Default = false })
	OOFPopup:AddSlider("PlayerOOFWidth", { Text = "width##oof", Default = 16, Min = 4, Max = 40, Rounding = 0 })
	OOFPopup:AddSlider("PlayerOOFHeight", { Text = "height##oof", Default = 16, Min = 4, Max = 40, Rounding = 0 })
	OOFPopup:AddSlider("PlayerOOFRadX", { Text = "radius x##oof", Default = 150, Min = 50, Max = 600, Rounding = 0 })
	OOFPopup:AddSlider("PlayerOOFRadY", { Text = "radius y##oof", Default = 150, Min = 50, Max = 600, Rounding = 0 })
	OOFPopup:AddSlider("PlayerOOFGlowStr", { Text = "glow strength##oof", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })
	OOFPopup:AddLabel("visible color##oof"):AddColorPicker("PlayerOOFVisCol", { Default = Color3.fromRGB(255, 255, 255), Title = "visible color##oof" })
	OOFPopup:AddLabel("occluded color##oof"):AddColorPicker("PlayerOOFOccCol", { Default = Color3.fromRGB(255, 0, 0), Title = "occluded color##oof" })

	local GlowLeft = SectionObj:AddLeftCard("##player_glow")
	GlowLeft:AddToggle("PlayerGlow", { Text = "glow", Default = false })
	local GlowPopup = GlowLeft:AddPopup("##glow_popup", 220)
	GlowPopup:AddLabel("color##glow"):AddColorPicker("PlayerGlowCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##glow" })
	GlowLeft:AddToggle("PlayerRagdollGlow", { Text = "ragdoll glow", Default = false })
	local GlowRagPopup = GlowLeft:AddPopup("##glow_rag_popup", 220)
	GlowRagPopup:AddLabel("color##glow_rag"):AddColorPicker("PlayerGlowRagCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##glow_rag" })

	local ChamsRight = SectionObj:AddRightCard("##player_chams")
	ChamsRight:AddToggle("PlayerChamsMain", { Text = "chams", Default = false })
	ChamsRight:AddToggle("PlayerChamsPrimary", { Text = "primary layer", Default = false })
	ChamsRight:AddToggle("PlayerChamsSecondary", { Text = "secondary layer", Default = false })
	ChamsRight:AddToggle("PlayerChamsOverlay", { Text = "overlay layer", Default = false })
	ChamsRight:AddToggle("PlayerChamsRagdoll", { Text = "ragdoll chams", Default = false })
	ChamsRight:AddToggle("PlayerChamsRagdollPrimary", { Text = "primary layer##ragdoll", Default = false })
	ChamsRight:AddToggle("PlayerChamsRagdollSecondary", { Text = "secondary layer##ragdoll", Default = false })
	ChamsRight:AddToggle("PlayerChamsBacktrack", { Text = "backtrack chams", Default = false })
	ChamsRight:AddToggle("PlayerChamsOnshot", { Text = "onshot chams", Default = false })
	ChamsRight:AddSlider("PlayerChamsOnshotFade", { Text = "fade##ft", Default = 1, Min = 0.1, Max = 5.0, Rounding = 0 })
end

BuildPlayerOverlaySection(PlayerEnemySub)
BuildPlayerOverlaySection(PlayerTeamSub)

local LocalChamsLeft = PlayerLocalSub:AddLeftCard("##local_chams_glow")
LocalChamsLeft:AddToggle("LocalChams", { Text = "chams", Default = false })
LocalChamsLeft:AddToggle("LocalLowerOpacity", { Text = "lower opacity", Default = false })
local LocalAlphaPopup = LocalChamsLeft:AddPopup("##local_alpha_popup", 220)
LocalAlphaPopup:AddSlider("LocalOpacity", { Text = "opacity", Default = 0.5, Min = 0.0, Max = 1.0, Rounding = 2 })
LocalAlphaPopup:AddToggle("LocalOnlyScoped", { Text = "only when scoped", Default = false })
LocalChamsLeft:AddToggle("LocalRagdollChams", { Text = "ragdoll chams", Default = false })
LocalChamsLeft:AddToggle("LocalGlow", { Text = "glow", Default = false })
LocalChamsLeft:AddToggle("LocalRagdollGlow", { Text = "ragdoll glow", Default = false })

local ViewmodelRight = PlayerLocalSub:AddRightCard("##viewmodel")
ViewmodelRight:AddToggle("ViewmodelWeaponChams", { Text = "weapon chams", Default = false })
ViewmodelRight:AddToggle("ViewmodelArmsChams", { Text = "arms chams", Default = false })

local WorldESPSub = Tabs.World:AddSection("esp")
local WorldSceneSub = Tabs.World:AddSection("scene")
local WorldWeatherSub = Tabs.World:AddSection("weather")

local WorldItemsLeft = WorldESPSub:AddLeftCard("##esp_items")
WorldItemsLeft:AddDropdown("WorldItemGroup", { Text = "group##item_sel", Values = { "weapons", "grenades", "c4", "other" }, Default = 1, Multi = false })
WorldItemsLeft:AddToggle("WorldItemESP", { Text = "item esp", Default = false })
WorldItemsLeft:AddToggle("WorldItemChams", { Text = "item chams", Default = false })
WorldItemsLeft:AddToggle("WorldItemGlow", { Text = "item glow", Default = false })

local WorldProjRight = WorldESPSub:AddRightCard("##esp_projectiles")
WorldProjRight:AddDropdown("WorldProjGroup", { Text = "group##proj_sel", Values = { "he", "flash", "smoke", "molotov", "decoy", "inferno" }, Default = 1, Multi = false })
WorldProjRight:AddToggle("WorldProjESP", { Text = "projectile esp", Default = false })
WorldProjRight:AddToggle("WorldProjIndicator", { Text = "landing indicator", Default = false })

local WorldOtherRight = WorldESPSub:AddRightCard("##esp_other")
WorldOtherRight:AddToggle("WorldBombTimer", { Text = "bomb timer", Default = false })
WorldOtherRight:AddToggle("WorldSpectatorList", { Text = "spectator list", Default = false })

local SceneLeft = WorldSceneSub:AddLeftCard("##world_scene_left")
SceneLeft:AddToggle("SceneSkyboxMat", { Text = "skybox material", Default = false })
SceneLeft:AddToggle("SceneSkyboxCol", { Text = "skybox color", Default = false })
SceneLeft:AddToggle("SceneWorldCol", { Text = "world color", Default = false })
SceneLeft:AddToggle("SceneLighting", { Text = "lighting", Default = false })
SceneLeft:AddToggle("SceneBloom", { Text = "bloom", Default = false })
SceneLeft:AddToggle("SceneGamma", { Text = "gamma", Default = false })

local SceneRight = WorldSceneSub:AddRightCard("##world_scene_right")
SceneRight:AddToggle("SceneDOF", { Text = "depth of field", Default = false })

local WeatherLeft = WorldWeatherSub:AddLeftCard("##world_weather")
WeatherLeft:AddToggle("WeatherEnabled", { Text = "weather", Default = false })
local WeatherPopup = WeatherLeft:AddPopup("##weather_popup", 220)
WeatherPopup:AddDropdown("WeatherType", { Text = "type", Values = { "snow", "rain", "stars" }, Default = 1, Multi = false })
WeatherPopup:AddLabel("color##weather"):AddColorPicker("WeatherColor", { Default = Color3.fromRGB(255, 255, 255), Title = "color##weather" })

WeatherLeft:AddToggle("WeatherFog", { Text = "fog", Default = false })
local FogPopup = WeatherLeft:AddPopup("##fog_popup", 220)
FogPopup:AddSlider("FogDensity", { Text = "density##fog", Default = 0.5, Min = 0.0, Max = 1.0, Rounding = 2 })
FogPopup:AddSlider("FogAnisotropy", { Text = "anisotropy", Default = 0.5, Min = 0.0, Max = 1.0, Rounding = 2 })
FogPopup:AddSlider("FogDrawDist", { Text = "draw distance", Default = 2000, Min = 500, Max = 20000, Rounding = 0 })
FogPopup:AddLabel("color##fog"):AddColorPicker("FogColor", { Default = Color3.fromRGB(255, 255, 255), Title = "color##fog" })

WeatherLeft:AddToggle("WeatherWetness", { Text = "wetness", Default = false })
local WetPopup = WeatherLeft:AddPopup("##wetness_popup", 220)
WetPopup:AddSlider("WetDensity", { Text = "density##wet", Default = 1.0, Min = 0.0, Max = 5.0, Rounding = 1 })
WetPopup:AddSlider("WetSpeed", { Text = "speed##wet", Default = 1.0, Min = 0.0, Max = 3.0, Rounding = 1 })

WeatherLeft:AddToggle("WeatherWind", { Text = "wind", Default = false })
local WindPopup = WeatherLeft:AddPopup("##wind_popup", 220)
WindPopup:AddSlider("WindStrength", { Text = "strength##wind", Default = 1.0, Min = 0.0, Max = 5.0, Rounding = 1 })
WindPopup:AddSlider("WindDirection", { Text = "direction##wind", Default = 0, Min = 0, Max = 360, Rounding = 0 })
WindPopup:AddSlider("WindTurbulence", { Text = "turbulence##wind", Default = 1.0, Min = 0.0, Max = 5.0, Rounding = 1 })

local MiscGeneralSub = Tabs.Misc:AddSection("general")
local MiscRemovalsSub = Tabs.Misc:AddSection("removals")
local MiscCameraSub = Tabs.Misc:AddSection("camera")
local MiscHUDSub = Tabs.Misc:AddSection("hud")

local MiscImpactsLeft = MiscGeneralSub:AddLeftCard("##misc_impacts")
MiscImpactsLeft:AddToggle("MiscHitLogs", { Text = "hit logs", Default = false })
local HitLogPopup = MiscImpactsLeft:AddPopup("##hitlog_popup", 220)
HitLogPopup:AddSlider("MiscHitLogDur", { Text = "duration##hl", Default = 3.0, Min = 0.5, Max = 10.0, Rounding = 1, Unit = "s" })

MiscImpactsLeft:AddToggle("MiscConsoleLogs", { Text = "console logs", Default = false })
MiscImpactsLeft:AddToggle("MiscChatLogs", { Text = "chat logs", Default = false })

MiscImpactsLeft:AddToggle("MiscMissLogs", { Text = "miss logs", Default = false })
local MissLogPopup = MiscImpactsLeft:AddPopup("##misslog_popup", 220)
MissLogPopup:AddSlider("MiscMissLogDur", { Text = "duration##ml", Default = 3.0, Min = 0.5, Max = 10.0, Rounding = 1, Unit = "s" })

MiscImpactsLeft:AddToggle("MiscHitSound", { Text = "hit sound", Default = false })
local HitSoundPopup = MiscImpactsLeft:AddPopup("##hitsound_popup", 220)
HitSoundPopup:AddDropdown("MiscHitSoundType", {
	Text = "type##hs",
	Values = { "shop click", "home click", "bell", "killcard", "bullet casing", "coin pickup", "item drop", "popcan", "key press", "custom" },
	Default = 1,
	Multi = false,
})
HitSoundPopup:AddSlider("MiscHitSoundVol", { Text = "volume##hs", Default = 100, Min = 1.0, Max = 100.0, Rounding = 0, Unit = "%" })

MiscImpactsLeft:AddToggle("MiscHitMarker", { Text = "hit marker", Default = false })
local HitMarkerPopup = MiscImpactsLeft:AddPopup("##hitmarker_popup", 220)
HitMarkerPopup:AddDropdown("MiscHitMarkerType", { Text = "type##hm", Values = { "classic", "damage", "both" }, Default = 1, Multi = false })
HitMarkerPopup:AddSlider("MiscHitMarkerDur", { Text = "duration##hm", Default = 1.0, Min = 0.1, Max = 5.0, Rounding = 1, Unit = "s" })
HitMarkerPopup:AddLabel("color##hm"):AddColorPicker("MiscHitMarkerCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##hm" })

MiscImpactsLeft:AddToggle("MiscHitEffect", { Text = "hit effect", Default = false })
local HitFXPopup = MiscImpactsLeft:AddPopup("##hitfx_popup", 220)
HitFXPopup:AddLabel("color##hitfx"):AddColorPicker("MiscHitFXCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##hitfx" })
HitFXPopup:AddSlider("MiscHitFXDur", { Text = "duration##hitfx", Default = 1.0, Min = 0.1, Max = 5.0, Rounding = 1, Unit = "s" })
HitFXPopup:AddSlider("MiscHitFXStr", { Text = "strength##hitfx", Default = 50, Min = 1.0, Max = 100.0, Rounding = 0, Unit = "%" })

MiscImpactsLeft:AddToggle("MiscDeathSound", { Text = "death sound", Default = false })
local DeathSoundPopup = MiscImpactsLeft:AddPopup("##deathsound_popup", 220)
DeathSoundPopup:AddDropdown("MiscDeathSoundType", {
	Text = "type##ds",
	Values = { "shop click", "home click", "bell", "killcard", "bullet casing", "coin pickup", "item drop", "popcan", "key press", "custom" },
	Default = 1,
	Multi = false,
})
DeathSoundPopup:AddSlider("MiscDeathSoundVol", { Text = "volume##ds", Default = 100, Min = 1.0, Max = 100.0, Rounding = 0, Unit = "%" })

MiscImpactsLeft:AddToggle("MiscDeathEffect", { Text = "death effect", Default = false })
local DeathFXPopup = MiscImpactsLeft:AddPopup("##deathfx_popup", 220)
DeathFXPopup:AddLabel("color##deathfx"):AddColorPicker("MiscDeathFXCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##deathfx" })

MiscImpactsLeft:AddToggle("MiscScoreboardWeps", { Text = "scoreboard weapons", Default = false })
local ScoreboardPopup = MiscImpactsLeft:AddPopup("##scoreboardeq_popup", 220)
ScoreboardPopup:AddLabel("color##scoreboardeq"):AddColorPicker("MiscScoreboardCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##scoreboardeq" })

MiscImpactsLeft:AddToggle("MiscBulletImpacts", { Text = "bullet impacts", Default = false })
local BulletFXPopup = MiscImpactsLeft:AddPopup("##bulletfx_popup", 220)
BulletFXPopup:AddDropdown("MiscBulletFXType", { Text = "type##bulletfx", Values = { "overlay", "sparks", "both" }, Default = 1, Multi = false })
BulletFXPopup:AddSlider("MiscBulletFXDur", { Text = "duration##bulletfx", Default = 1.0, Min = 0.1, Max = 5.0, Rounding = 1, Unit = "s" })
BulletFXPopup:AddLabel("fill##bulletfx"):AddColorPicker("MiscBulletFillCol", { Default = Color3.fromRGB(255, 255, 255), Title = "fill##bulletfx" })
BulletFXPopup:AddLabel("edge##bulletfx"):AddColorPicker("MiscBulletEdgeCol", { Default = Color3.fromRGB(255, 255, 255), Title = "edge##bulletfx" })
BulletFXPopup:AddToggle("MiscBulletFXGlow", { Text = "glow##bulletfx", Default = false })
BulletFXPopup:AddSlider("MiscBulletFXGlowStr", { Text = "glow strength##bulletfx", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })
BulletFXPopup:AddLabel("spark##bulletfx"):AddColorPicker("MiscBulletSparkCol", { Default = Color3.fromRGB(255, 255, 255), Title = "spark##bulletfx" })

MiscImpactsLeft:AddToggle("MiscBulletTracers", { Text = "bullet tracers", Default = false })
local TracersPopup = MiscImpactsLeft:AddPopup("##tracers_popup", 220)
TracersPopup:AddSlider("MiscTracerDur", { Text = "duration##tracer", Default = 1.0, Min = 0.1, Max = 5.0, Rounding = 1, Unit = "s" })
TracersPopup:AddLabel("color##tracer"):AddColorPicker("MiscTracerCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##tracer" })

local MiscVisualsLeft = MiscGeneralSub:AddLeftCard("##misc_visuals")
MiscVisualsLeft:AddToggle("MiscProjTraj", { Text = "projectile trajectory", Default = false })
local TrajPopup = MiscVisualsLeft:AddPopup("##traj_popup", 220)
TrajPopup:AddToggle("MiscTrajStraight", { Text = "straight throw", Default = false })
TrajPopup:AddLabel("held color"):AddColorPicker("MiscTrajHeldCol", { Default = Color3.fromRGB(255, 255, 255), Title = "held color" })
TrajPopup:AddLabel("thrown color"):AddColorPicker("MiscTrajThrownCol", { Default = Color3.fromRGB(255, 255, 255), Title = "thrown color" })
TrajPopup:AddLabel("will damage held color"):AddColorPicker("MiscTrajDmgHeldCol", { Default = Color3.fromRGB(255, 0, 0), Title = "will damage held color" })
TrajPopup:AddLabel("will damage thrown color"):AddColorPicker("MiscTrajDmgThrownCol", { Default = Color3.fromRGB(255, 0, 0), Title = "will damage thrown color" })

MiscVisualsLeft:AddToggle("MiscDLight", { Text = "dynamic light", Default = false })
local DLightPopup = MiscVisualsLeft:AddPopup("##dlight_popup", 220)
DLightPopup:AddLabel("color##dl"):AddColorPicker("MiscDLightCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##dl" })
DLightPopup:AddSlider("MiscDLightRad", { Text = "radius##dl", Default = 500, Min = 50.0, Max = 15000.0, Rounding = 0 })
DLightPopup:AddSlider("MiscDLightZOff", { Text = "z offset##dl", Default = 10, Min = 0.0, Max = 100.0, Rounding = 0 })

MiscVisualsLeft:AddToggle("MiscPenCrosshair", { Text = "penetration crosshair", Default = false })
local PenPopup = MiscVisualsLeft:AddPopup("##pen_popup", 220)
PenPopup:AddToggle("MiscPenGlow", { Text = "glow##pen", Default = false })
PenPopup:AddSlider("MiscPenGlowStr", { Text = "glow strength##pen", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })
PenPopup:AddLabel("can penetrate##pen"):AddColorPicker("MiscPenCanFill", { Default = Color3.fromRGB(0, 255, 0), Title = "can penetrate##pen" })
PenPopup:AddLabel("can pen outline##pen"):AddColorPicker("MiscPenCanOut", { Default = Color3.fromRGB(0, 255, 0), Title = "can pen outline##pen" })
PenPopup:AddLabel("blocked##pen"):AddColorPicker("MiscPenBlkFill", { Default = Color3.fromRGB(255, 0, 0), Title = "blocked##pen" })
PenPopup:AddLabel("blocked outline##pen"):AddColorPicker("MiscPenBlkOut", { Default = Color3.fromRGB(255, 0, 0), Title = "blocked outline##pen" })

local MiscMovementRight = MiscGeneralSub:AddRightCard("##misc_movement")
MiscMovementRight:AddToggle("MiscBhop", { Text = "bhop", Default = false })
MiscMovementRight:AddToggle("MiscAirstrafe", { Text = "airstrafe", Default = false })
local AirstrafePopup = MiscMovementRight:AddPopup("##airstrafe_popup", 220)
AirstrafePopup:AddToggle("MiscAirstrafeDir", { Text = "fully directional", Default = false })

MiscMovementRight:AddToggle("MiscTestStrafer", { Text = "test strafer", Default = false })
MiscMovementRight:AddToggle("MiscJumpbug", { Text = "jumpbug", Default = false })
MiscMovementRight:AddToggle("MiscFastladder", { Text = "fastladder", Default = false })
MiscMovementRight:AddToggle("MiscEdgejump", { Text = "edgejump", Default = false })
MiscMovementRight:AddToggle("MiscEdgestop", { Text = "edgestop", Default = false })
MiscMovementRight:AddToggle("MiscEdgebug", { Text = "edgebug", Default = false })
local EdgebugPopup = MiscMovementRight:AddPopup("##edgebug_popup", 240)
EdgebugPopup:AddDropdown("MiscEdgebugMode", {
	Text = "mode##eb",
	Values = { "0: loose", "1: edge trace (default)", "2: no jump held", "3: min speed", "4: strict vz" },
	Default = 2,
	Multi = false,
})
EdgebugPopup:AddSlider("MiscEdgebugPasses", { Text = "passes##eb", Default = 1, Min = 1, Max = 5, Rounding = 0 })
EdgebugPopup:AddToggle("MiscEdgebugJumpSteps", { Text = "jump steps##eb", Default = false })

MiscMovementRight:AddToggle("MiscSlowwalk", { Text = "slowwalk", Default = false })
local SlowwalkPopup = MiscMovementRight:AddPopup("##slowwalk_popup", 220)
SlowwalkPopup:AddSlider("MiscSlowwalkSpeed", { Text = "speed", Default = 50.0, Min = 1.0, Max = 100.0, Rounding = 2, Unit = "s" })

local MiscOtherRight = MiscGeneralSub:AddRightCard("##misc_other")
MiscOtherRight:AddToggle("MiscRevealRadar", { Text = "reveal radar", Default = false })
MiscOtherRight:AddToggle("MiscPreserveKillfeed", { Text = "preserve killfeed", Default = false })
MiscOtherRight:AddToggle("MiscDisableGameLogs", { Text = "disable game logs", Default = false })

MiscOtherRight:AddToggle("MiscAutoBuy", { Text = "auto buy", Default = false })
local AutobuyPopup = MiscOtherRight:AddPopup("##autobuy_popup", 220)
AutobuyPopup:AddDropdown("MiscPrimaryWep", {
	Text = "primary##ab",
	Values = { "none", "rifle", "scoped rifle", "scout", "awp", "auto sniper" },
	Default = 1,
	Multi = false,
})
AutobuyPopup:AddDropdown("MiscSecondaryWep", {
	Text = "secondary##ab",
	Values = { "none", "dual elites", "five-seven/tec-9", "deagle", "revolver" },
	Default = 1,
	Multi = false,
})
AutobuyPopup:AddToggle("MiscBuyArmor", { Text = "armor##ab", Default = false })
AutobuyPopup:AddToggle("MiscBuyDefuser", { Text = "defuser##ab", Default = false })
AutobuyPopup:AddToggle("MiscBuyTaser", { Text = "taser##ab", Default = false })
AutobuyPopup:AddDropdown("MiscBuyGrenades", {
	Text = "grenades##ab",
	Values = { "molotov", "he grenade", "smoke", "flashbang", "decoy" },
	Default = 1,
	Multi = true,
})

MiscOtherRight:AddToggle("MiscClantag", { Text = "clantag", Default = false })
MiscOtherRight:AddToggle("MiscOverrideName", { Text = "override name", Default = false })
local OverrideNamePopup = MiscOtherRight:AddPopup("##override_name_popup", 220)
OverrideNamePopup:AddInput("MiscNameInput", { Text = "name##nc", Default = "", Placeholder = "player name..." })

MiscOtherRight:AddToggle("WatermarkEnabled", {
	Text = "watermark",
	Default = true,
	Callback = function(Value)
		Library:SetWatermarkVisibility(Value)
	end,
})
local WatermarkPopup = MiscOtherRight:AddPopup("##watermark_popup", 200)
local WatermarkSections = {
	{ "WatermarkFPS", "fps##wm", "ShowFps" },
	{ "WatermarkPing", "ping##wm", "ShowPing" },
	{ "WatermarkTime", "time##wm", "ShowTime" },
	{ "WatermarkUser", "user##wm", "ShowUser" },
	{ "WatermarkMap", "map##wm", "ShowMap" },
	{ "WatermarkTick", "tick rate##wm", "ShowTick" },
	{ "WatermarkVelocity", "velocity##wm", "ShowVelocity" },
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

local RemovalsLeft = MiscRemovalsSub:AddLeftCard("##misc_removals")
RemovalsLeft:AddToggle("RemCrosshair", { Text = "remove crosshair", Default = false })
RemovalsLeft:AddToggle("RemScope", { Text = "remove scope", Default = false })
RemovalsLeft:AddToggle("RemOverhead", { Text = "remove overhead", Default = false })
RemovalsLeft:AddToggle("RemLegs", { Text = "remove legs", Default = false })
RemovalsLeft:AddToggle("RemRecoil", { Text = "remove recoil", Default = false })
RemovalsLeft:AddToggle("RemSkyboxFog", { Text = "remove skybox fog", Default = false })
RemovalsLeft:AddToggle("Rem3DSkybox", { Text = "remove 3d skybox", Default = false })
RemovalsLeft:AddToggle("RemDecals", { Text = "remove decals", Default = false })
RemovalsLeft:AddToggle("RemSmoke", { Text = "remove smoke", Default = false })
RemovalsLeft:AddSlider("RemFlashAlpha", { Text = "flash alpha##flash", Default = 100, Min = 0.0, Max = 100.0, Rounding = 0, Unit = "%" })

local CameraLeft = MiscCameraSub:AddLeftCard("##misc_camera")
CameraLeft:AddToggle("CamChangeFOV", { Text = "custom fov", Default = false })
local CamFOVPopup = CameraLeft:AddPopup("##fov_popup", 220)
CamFOVPopup:AddSlider("CamFOV", { Text = "fov", Default = 90, Min = 60.0, Max = 150.0, Rounding = 0 })
CamFOVPopup:AddToggle("CamScopedFOVOverride", { Text = "scoped fov override", Default = false })
CamFOVPopup:AddSlider("CamScopedFOV", { Text = "scoped fov", Default = 45, Min = 10.0, Max = 90.0, Rounding = 0 })

CameraLeft:AddToggle("CamThirdperson", { Text = "thirdperson", Default = false })
local CamTPPopup = CameraLeft:AddPopup("##tp_popup", 220)
CamTPPopup:AddSlider("CamTPDist", { Text = "distance", Default = 100, Min = 35.0, Max = 200.0, Rounding = 0 })
CamTPPopup:AddSlider("CamTPHull", { Text = "hull size", Default = 10, Min = 0.0, Max = 20.0, Rounding = 0 })

CameraLeft:AddToggle("CamAspectRatio", { Text = "aspect ratio", Default = false })
local CamARPopup = CameraLeft:AddPopup("##ar_popup", 220)
CamARPopup:AddSlider("CamARVal", { Text = "ratio##ar", Default = 1.333, Min = 1.0, Max = 1.78, Rounding = 3 })

local ViewmodelAdjustRight = MiscCameraSub:AddRightCard("##misc_viewmodel")
ViewmodelAdjustRight:AddToggle("VMEnabled", { Text = "viewmodel adjust", Default = false })
local VMPopup = ViewmodelAdjustRight:AddPopup("##vm_popup", 220)
VMPopup:AddSlider("VMOffX", { Text = "offset x", Default = 0.0, Min = -10.0, Max = 10.0, Rounding = 1 })
VMPopup:AddSlider("VMOffY", { Text = "offset y", Default = 0.0, Min = -10.0, Max = 10.0, Rounding = 1 })
VMPopup:AddSlider("VMOffZ", { Text = "offset z", Default = 0.0, Min = -10.0, Max = 10.0, Rounding = 1 })
VMPopup:AddSlider("VMFOV", { Text = "fov", Default = 68, Min = 54.0, Max = 90.0, Rounding = 0 })

local HUDLeft = MiscHUDSub:AddLeftCard("##misc_hud")
HUDLeft:AddToggle("HUDCrosshair", { Text = "crosshair overlay", Default = false })
local XHairPopup = HUDLeft:AddPopup("##xhair_popup", 220)
XHairPopup:AddSlider("XHairSize", { Text = "size##xhair", Default = 3.0, Min = 0.5, Max = 10.0, Rounding = 1 })
XHairPopup:AddSlider("XHairOutline", { Text = "outline##xhair", Default = 1.0, Min = 0.0, Max = 4.0, Rounding = 1 })
XHairPopup:AddLabel("color##xhair"):AddColorPicker("XHairCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##xhair" })
XHairPopup:AddLabel("outline color##xhair"):AddColorPicker("XHairOutCol", { Default = Color3.fromRGB(0, 0, 0), Title = "outline color##xhair" })

HUDLeft:AddToggle("HUDScope", { Text = "scope overlay", Default = false })
local ScopePopup = HUDLeft:AddPopup("##scope_popup", 220)
ScopePopup:AddSlider("ScopeLen", { Text = "line length", Default = 100, Min = 10.0, Max = 500.0, Rounding = 0 })
ScopePopup:AddSlider("ScopeGap", { Text = "gap##scope", Default = 10, Min = 0.0, Max = 50.0, Rounding = 0 })
ScopePopup:AddSlider("ScopeThick", { Text = "thickness##scope", Default = 1.0, Min = 0.5, Max = 5.0, Rounding = 2 })
ScopePopup:AddSlider("ScopeAnimSpeed", { Text = "anim speed", Default = 10, Min = 1.0, Max = 30.0, Rounding = 0 })
ScopePopup:AddLabel("color##scope"):AddColorPicker("ScopeCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##scope" })
ScopePopup:AddToggle("ScopeFadeIn", { Text = "fade in##scope", Default = false })
ScopePopup:AddToggle("ScopeGlow", { Text = "glow##scope", Default = false })
ScopePopup:AddSlider("ScopeGlowStr", { Text = "glow strength##scope", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

HUDLeft:AddToggle("HUDVelCounter", { Text = "velocity counter", Default = false })
HUDLeft:AddToggle("HUDVelChart", { Text = "velocity chart", Default = false })
local VelHUDPopup = HUDLeft:AddPopup("##velocity_hud_popup", 220)
VelHUDPopup:AddLabel("color##velocity"):AddColorPicker("VelHUDCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##velocity" })
VelHUDPopup:AddSlider("VelBottomOff", { Text = "bottom offset", Default = 60, Min = 20.0, Max = 200.0, Rounding = 0 })
VelHUDPopup:AddSlider("VelChartW", { Text = "chart width", Default = 200, Min = 120.0, Max = 320.0, Rounding = 0 })
VelHUDPopup:AddSlider("VelChartH", { Text = "chart height", Default = 48, Min = 24.0, Max = 80.0, Rounding = 0 })

local HUDHatRight = MiscHUDSub:AddRightCard("##misc_hud_hat")
HUDHatRight:AddToggle("HUDHatEnabled", { Text = "hat", Default = false })
local HatPopup = HUDHatRight:AddPopup("##hat_popup", 220)
HatPopup:AddDropdown("HUDHatType", { Text = "type##hat", Values = { "kasa", "bucket" }, Default = 1, Multi = false })
HatPopup:AddLabel("color##hat"):AddColorPicker("HUDHatCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##hat" })
HatPopup:AddLabel("secondary color##hat"):AddColorPicker("HUDHatSecCol", { Default = Color3.fromRGB(255, 255, 255), Title = "secondary color##hat" })
HatPopup:AddToggle("HUDHatGlow", { Text = "glow##hat", Default = false })
HatPopup:AddSlider("HUDHatGlowStr", { Text = "glow strength##hat", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

local SkinsGunsSub = Tabs.Skins:AddSection("weapons")
local SkinsKnivesSub = Tabs.Skins:AddSection("knives")
local SkinsGlovesSub = Tabs.Skins:AddSection("gloves")
local SkinsAgentsSub = Tabs.Skins:AddSection("agents")

local SkinsGridCard = SkinsGunsSub:AddLeftCard("##skins_grid")
SkinsGridCard:AddInput("SkinsSearch", { Text = "search...", Default = "", Placeholder = "search..." })

local SkinsBrowserCard = SkinsGunsSub:AddRightCard("##skins_browser")
SkinsBrowserCard:AddInput("SkinsWearInput", { Text = "wear", Default = "0.0100", Placeholder = "0.0000 - 1.0000" })
SkinsBrowserCard:AddInput("SkinsSeedInput", { Text = "##seed_input", Default = "0", Placeholder = "0-1000" })
SkinsBrowserCard:AddToggle("SkinsStatTrak", { Text = "stattrak", Default = false })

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
