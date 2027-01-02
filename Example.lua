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
    Ragebot = Window:tab("ragebot"),
    Legitbot = Window:tab("legitbot"),
    Player = Window:tab("player"),
    World = Window:tab("world"),
    Skins = Window:tab("skins", { Icon = "esp" }),
    Misc = Window:tab("misc"),
    Config = Window:tab("config"),
}

local WeaponGroups = {
    { Name = "pistol", RagePrefix = "RagebotPistol", LegitPrefix = "LegitbotPistol" },
    { Name = "smg", RagePrefix = "RagebotSMG", LegitPrefix = "LegitbotSMG" },
    { Name = "rifle", RagePrefix = "RagebotRifle", LegitPrefix = "LegitbotRifle" },
    { Name = "shotgun", RagePrefix = "RagebotShotgun", LegitPrefix = "LegitbotShotgun" },
    { Name = "sniper", RagePrefix = "RagebotSniper", LegitPrefix = "LegitbotSniper" },
    { Name = "lmg", RagePrefix = "RagebotLMG", LegitPrefix = "LegitbotLMG" },
}

getgenv().GlobalRage = type(getgenv().GlobalRage) == "table" and getgenv().GlobalRage or {}
do
    local G = getgenv().GlobalRage
    G.Enabled = G.Enabled == true
    G.Extrapolation = G.Extrapolation == true
    G.MaxExtrapolate = math.clamp(tonumber(G.MaxExtrapolate) or 1, 1, 16)
    G.AutoRevolver = G.AutoRevolver == true
    G.QuickPeek = G.QuickPeek == true
    G.QuickPeekBaseColor = G.QuickPeekBaseColor or Color3.fromRGB(255, 255, 255)
    G.QuickPeekRetractingColor = G.QuickPeekRetractingColor or Color3.fromRGB(255, 255, 255)
    G.DuckPeek = G.DuckPeek == true

    G.AntiAim = type(G.AntiAim) == "table" and G.AntiAim or {}
    local aa = G.AntiAim
    aa.Enabled = aa.Enabled == true
    aa.Pitch = (aa.Pitch == "Down" or aa.Pitch == "Up") and aa.Pitch or "None"
    aa.AutoYawAdjust = aa.AutoYawAdjust ~= false
    aa.DisableStrafeAnims = aa.DisableStrafeAnims ~= false
    aa.HideOnshot = aa.HideOnshot == true
    aa.AvoidBackstab = aa.AvoidBackstab == true
    aa.DirectionIndicator = aa.DirectionIndicator == true
    aa.AAIndicatorColor = aa.AAIndicatorColor or Color3.fromRGB(255, 255, 255)
    aa.AAIndicatorGlow = aa.AAIndicatorGlow == true
    aa.AAIndicatorGlowStrength = math.clamp(tonumber(aa.AAIndicatorGlowStrength) or 0.5, 0.1, 1)
    aa.YawLeft = aa.YawLeft == true
    aa.YawRight = aa.YawRight == true
    aa.YawBack = false
    aa.SpinBot = false
    aa.BackToCamera = false

    G.Zeusbot = type(G.Zeusbot) == "table" and G.Zeusbot or {}
    local zb = G.Zeusbot
    zb.Enabled = zb.Enabled == true
    zb.MaxFOV = math.clamp(tonumber(zb.MaxFOV) or 90, 1, 360)
    zb.DropAfter = zb.DropAfter == true

    G.Knifebot = type(G.Knifebot) == "table" and G.Knifebot or {}
    local kb = G.Knifebot
    kb.Enabled = kb.Enabled == true
    kb.MaxFOV = math.clamp(tonumber(kb.MaxFOV) or 90, 1, 360)
end

local syncingGlobals = false

local function GlobalId(baseId, group)
    return baseId .. "_" .. group.Name
end

local function SyncGlobalOptions(baseId, value)
    if syncingGlobals then return end
    syncingGlobals = true

    local optionTable = getgenv().Options or Options
    local toggleTable = getgenv().Toggles or Toggles
    if type(optionTable) ~= "table" then
        syncingGlobals = false
        return
    end

    for _, group in ipairs(WeaponGroups) do
        local id = baseId .. "_" .. group.Name
        local control = optionTable[id] or (type(toggleTable) == "table" and toggleTable[id]) or nil
        if control then
            if type(control.SetValue) == "function" then
                local ok = pcall(control.SetValue, control, value)
                if not ok and control.Value ~= nil then
                    pcall(function() control.Value = value end)
                    if type(control.Display) == "function" then
                        pcall(control.Display, control)
                    end
                end
            elseif control.Value ~= nil then
                control.Value = value
                if type(control.Display) == "function" then
                    pcall(control.Display, control)
                end
            end
        end
    end

    syncingGlobals = false
end

local function ApplyActiveWeaponProfile()
    if type(getgenv()._applyActiveWeaponProfile) == "function" then
        pcall(getgenv()._applyActiveWeaponProfile, true)
    end
end

local function BuildRagebotGroupSection(SectionObj, Prefix, Group)
    local G = getgenv().GlobalRage
    local AimLeft = SectionObj:left_card("##ragebot_aimbot")
    AimLeft:checkbox(Prefix .. "Enabled", { Text = "enabled", Default = false })
    AimLeft:checkbox(Prefix .. "Silent", { Text = "silent", Default = false })
    AimLeft:checkbox(Prefix .. "NoSpread", { Text = "no spread", Default = false })
    AimLeft:checkbox(Prefix .. "DoubleTap", { Text = "double tap", Default = false })
    AimLeft:checkbox(Prefix .. "ForceShotAir", { Text = "force shot in air", Default = false })
    AimLeft:checkbox(Prefix .. "ForceShot", { Text = "force shot on ground", Default = false })
    AimLeft:slider_int(Prefix .. "MaxFOV", { Text = "max fov", Default = 180, Min = 1, Max = 180, Rounding = 0, Unit = "°" })
    AimLeft:slider_int(Prefix .. "Hitchance", { Text = "hit chance", Default = 50, Min = 25, Max = 100, Rounding = 0, Unit = "%" })
    AimLeft:slider_int(Prefix .. "MinDamage", { Text = "min damage", Default = 50, Min = 5, Max = 125, Rounding = 0 })
    AimLeft:checkbox(Prefix .. "HitchanceOverride", { Text = "hit chance override", Default = false })
    local HCPopup = AimLeft:popup("##hitchance_popup", 220)
    HCPopup:slider_int(Prefix .. "HitchanceOverrideVal", { Text = "value##hc", Default = 50, Min = 0, Max = 100, Rounding = 0, Unit = "%" })
    AimLeft:checkbox(Prefix .. "MinDamageOverride", { Text = "min damage override", Default = false })
    local MDPopup = AimLeft:popup("##mindamage_popup", 220)
    MDPopup:slider_int(Prefix .. "MinDamageOverrideVal", { Text = "value##md", Default = 50, Min = 0, Max = 130, Rounding = 0 })
    AimLeft:checkbox(GlobalId("GlobalExtrapolation", Group), {
        Text = "extrapolation",
        Default = G.Extrapolation == true,
        Callback = function(Value)
            G.Extrapolation = Value
            SyncGlobalOptions("GlobalExtrapolation", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    AimLeft:slider_int(GlobalId("GlobalMaxExtrapolate", Group), {
        Text = "max extrapolate",
        Default = G.MaxExtrapolate or 1,
        Min = 1,
        Max = 16,
        Rounding = 0,
        Unit = " tick(s)",
        Callback = function(Value)
            G.MaxExtrapolate = Value
            SyncGlobalOptions("GlobalMaxExtrapolate", Value)
            ApplyActiveWeaponProfile()
        end,
    })

    local ExtrasLeft = SectionObj:left_card("##ragebot_extras")
    ExtrasLeft:checkbox(Prefix .. "ForceBodyAim", { Text = "force b-aim", Default = false })
    ExtrasLeft:checkbox(Prefix .. "DynamicPointscale", { Text = "dynamic point scale", Default = false })
    ExtrasLeft:checkbox(Prefix .. "DebugMultipoints", { Text = "debug multipoints", Default = false })
    ExtrasLeft:slider_int(Prefix .. "Pointscale", { Text = "point scale", Default = 50, Min = 0, Max = 100, Rounding = 0, Unit = "%" })
    ExtrasLeft:multicombo(Prefix .. "Hitboxes", {
        Text = "hitboxes",
        Values = { "head", "chest", "stomach", "arms", "legs", "paws" },
        Default = 1,
        Multi = true,
    })

    local AARight = SectionObj:right_card("##ragebot_antiaim")
    AARight:checkbox(GlobalId("GlobalAntiAim", Group), {
        Text = "anti aim",
        Default = G.AntiAim.Enabled == true,
        Callback = function(Value)
            G.AntiAim.Enabled = Value
            SyncGlobalOptions("GlobalAntiAim", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    AARight:combo(GlobalId("GlobalPitch", Group), {
        Text = "pitch",
        Values = { "none", "down", "up" },
        Default = G.AntiAim.Pitch == "Down" and 2 or G.AntiAim.Pitch == "Up" and 3 or 1,
        Multi = false,
        Callback = function(Value)
            G.AntiAim.Pitch = ({ none = "None", down = "Down", up = "Up" })[Value] or "None"
            SyncGlobalOptions("GlobalPitch", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    AARight:checkbox(GlobalId("GlobalCompensateRoll", Group), {
        Text = "compensate roll",
        Default = G.AntiAim.AutoYawAdjust == true,
        Callback = function(Value)
            G.AntiAim.AutoYawAdjust = Value
            SyncGlobalOptions("GlobalCompensateRoll", Value)
            ApplyActiveWeaponProfile()
        end,
    })

    local function MakeGlobalYawCallback(Key)
        return function(Value)
            G.AntiAim[Key] = Value
            local baseId = Key == "YawLeft" and "GlobalForceLeft" or "GlobalForceRight"
            local otherKey = Key == "YawLeft" and "YawRight" or "YawLeft"
            local otherBaseId = otherKey == "YawLeft" and "GlobalForceLeft" or "GlobalForceRight"

            if not Value then
                SyncGlobalOptions(baseId, false)
                ApplyActiveWeaponProfile()
                return
            end

            G.AntiAim[otherKey] = false
            SyncGlobalOptions(otherBaseId, false)
            SyncGlobalOptions(baseId, true)
            ApplyActiveWeaponProfile()
        end
    end

    AARight:checkbox(GlobalId("GlobalForceLeft", Group), {
        Text = "force left",
        Default = G.AntiAim.YawLeft == true,
        Callback = MakeGlobalYawCallback("YawLeft"),
    })
    AARight:checkbox(GlobalId("GlobalForceRight", Group), {
        Text = "force right",
        Default = G.AntiAim.YawRight == true,
        Callback = MakeGlobalYawCallback("YawRight"),
    })
    AARight:checkbox(GlobalId("GlobalHideOnshot", Group), {
        Text = "hide onshot",
        Default = G.AntiAim.HideOnshot == true,
        Callback = function(Value)
            G.AntiAim.HideOnshot = Value
            SyncGlobalOptions("GlobalHideOnshot", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    AARight:checkbox(Prefix .. "AvoidBackstab", { Text = "avoid backstab", Default = false })
    AARight:checkbox(Prefix .. "DirectionIndicator", { Text = "direction indicator", Default = false })

    local AAIndPopup = AARight:popup("##aa_indicator", 220)
    AAIndPopup:text("color##aa_ind"):color_picker(Prefix .. "AAIndColor", { Default = Color3.fromRGB(255, 255, 255), Title = "color##aa_ind" })
    AAIndPopup:checkbox(Prefix .. "AAIndGlow", { Text = "glow##aa_ind", Default = false })
    AAIndPopup:slider_float(Prefix .. "AAIndGlowStrength", { Text = "glow strength##aa_ind", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

    local OtherbotsRight = SectionObj:right_card("##ragebot_otherbots")
    OtherbotsRight:checkbox(GlobalId("GlobalAutoRevolver", Group), {
        Text = "auto revolver",
        Default = G.AutoRevolver == true,
        Callback = function(Value)
            G.AutoRevolver = Value
            SyncGlobalOptions("GlobalAutoRevolver", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    OtherbotsRight:checkbox(GlobalId("GlobalZeusbot", Group), {
        Text = "zeusbot",
        Default = G.Zeusbot.Enabled == true,
        Callback = function(Value)
            G.Zeusbot.Enabled = Value
            SyncGlobalOptions("GlobalZeusbot", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    local ZBPopup = OtherbotsRight:popup("##zb_settings", 220)
    ZBPopup:slider_int(GlobalId("GlobalZeusbotMaxFOV", Group), {
        Text = "max fov##zb",
        Default = G.Zeusbot.MaxFOV or 90,
        Min = 1,
        Max = 360,
        Rounding = 0,
        Unit = "°",
        Callback = function(Value)
            G.Zeusbot.MaxFOV = Value
            SyncGlobalOptions("GlobalZeusbotMaxFOV", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    ZBPopup:checkbox(GlobalId("GlobalZeusbotDropAfter", Group), {
        Text = "drop after##zb",
        Default = G.Zeusbot.DropAfter == true,
        Callback = function(Value)
            G.Zeusbot.DropAfter = Value
            SyncGlobalOptions("GlobalZeusbotDropAfter", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    OtherbotsRight:checkbox(GlobalId("GlobalKnifebot", Group), {
        Text = "knifebot",
        Default = G.Knifebot.Enabled == true,
        Callback = function(Value)
            G.Knifebot.Enabled = Value
            SyncGlobalOptions("GlobalKnifebot", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    local KBPopup = OtherbotsRight:popup("##kb_settings", 220)
    KBPopup:slider_int(GlobalId("GlobalKnifebotMaxFOV", Group), {
        Text = "max fov##kb",
        Default = G.Knifebot.MaxFOV or 90,
        Min = 1,
        Max = 360,
        Rounding = 0,
        Unit = "°",
        Callback = function(Value)
            G.Knifebot.MaxFOV = Value
            SyncGlobalOptions("GlobalKnifebotMaxFOV", Value)
            ApplyActiveWeaponProfile()
        end,
    })

    local PeekRight = SectionObj:right_card("##ragebot_peek")
    PeekRight:checkbox(GlobalId("GlobalQuickPeek", Group), {
        Text = "quick peek",
        Default = G.QuickPeek == true,
        Callback = function(Value)
            G.QuickPeek = Value
            SyncGlobalOptions("GlobalQuickPeek", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    local QPPopup = PeekRight:popup("##qp_colors", 220)
    QPPopup:text("base color##qp"):color_picker(GlobalId("GlobalQuickPeekBaseColor", Group), {
        Default = G.QuickPeekBaseColor or Color3.fromRGB(255, 255, 255),
        Title = "base color##qp",
        Callback = function(Value)
            G.QuickPeekBaseColor = Value
            SyncGlobalOptions("GlobalQuickPeekBaseColor", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    QPPopup:text("retracting color##qp"):color_picker(GlobalId("GlobalQuickPeekRetractingColor", Group), {
        Default = G.QuickPeekRetractingColor or Color3.fromRGB(255, 255, 255),
        Title = "retracting color##qp",
        Callback = function(Value)
            G.QuickPeekRetractingColor = Value
            SyncGlobalOptions("GlobalQuickPeekRetractingColor", Value)
            ApplyActiveWeaponProfile()
        end,
    })
    PeekRight:checkbox(GlobalId("GlobalDuckPeek", Group), {
        Text = "duck peek",
        Default = G.DuckPeek == true,
        Callback = function(Value)
            G.DuckPeek = Value
            SyncGlobalOptions("GlobalDuckPeek", Value)
            ApplyActiveWeaponProfile()
        end,
    })
end

local function BuildLegitbotGroupSection(SectionObj, Prefix)
    local MasterLeft = SectionObj:left_card("##legitbot_master")
    MasterLeft:checkbox(Prefix .. "Enabled", { Text = "enabled", Default = false })

    local AimLeft = SectionObj:left_card("##legitbot_aimbot")
    AimLeft:checkbox(Prefix .. "Aimbot", { Text = "aimbot", Default = false })
    AimLeft:slider_float(Prefix .. "FOV", { Text = "fov", Default = 10.0, Min = 0.5, Max = 30.0, Rounding = 1, Unit = "°" })
    AimLeft:slider_int(Prefix .. "Smooth", { Text = "smooth", Default = 0, Min = 0, Max = 100, Rounding = 0 })
    AimLeft:multicombo(Prefix .. "Hitboxes", {
        Text = "hitboxes",
        Values = { "head", "chest", "stomach", "arms", "legs" },
        Default = 1,
        Multi = true,
    })
    AimLeft:checkbox(Prefix .. "VisualizeFOV", { Text = "visualize fov", Default = false })

    local FOVPopup = AimLeft:popup("##fov_color_popup", 220)
    FOVPopup:text("color"):color_picker(Prefix .. "FOVColor", { Default = Color3.fromRGB(255, 255, 255), Title = "color##fov" })

    local RCSLeft = SectionObj:left_card("##legitbot_rcs")
    RCSLeft:checkbox(Prefix .. "RCS", { Text = "recoil control", Default = false })
    local RCSPopup = RCSLeft:popup("##rcs_popup", 220)
    RCSPopup:slider_int(Prefix .. "RCSMin", { Text = "min##rcs", Default = 100, Min = 50, Max = 150, Rounding = 0, Unit = "%" })
    RCSPopup:slider_int(Prefix .. "RCSMax", { Text = "max##rcs", Default = 100, Min = 50, Max = 150, Rounding = 0, Unit = "%" })

    RCSLeft:checkbox(Prefix .. "StandaloneRCS", { Text = "standalone rcs", Default = false })
    local SRCSPopup = RCSLeft:popup("##srcs_popup", 220)
    SRCSPopup:slider_int(Prefix .. "SRCSStrength", { Text = "strength##srcs", Default = 100, Min = 0, Max = 100, Rounding = 0, Unit = "%" })
    SRCSPopup:slider_int(Prefix .. "SRCSMin", { Text = "min##srcs", Default = 100, Min = 50, Max = 150, Rounding = 0, Unit = "%" })
    SRCSPopup:slider_int(Prefix .. "SRCSMax", { Text = "max##srcs", Default = 100, Min = 50, Max = 150, Rounding = 0, Unit = "%" })

    local TriggerRight = SectionObj:right_card("##legitbot_triggerbot")
    TriggerRight:checkbox(Prefix .. "Triggerbot", { Text = "triggerbot", Default = false })
    TriggerRight:slider_int(Prefix .. "TriggerDelay", { Text = "delay", Default = 0, Min = 0, Max = 250, Rounding = 0, Unit = " ms" })
    TriggerRight:slider_int(Prefix .. "TriggerHitchance", { Text = "hitchance", Default = 0, Min = 0, Max = 100, Rounding = 0, Unit = "%" })
    TriggerRight:checkbox(Prefix .. "TriggerHeadOnly", { Text = "head only", Default = false })
    TriggerRight:checkbox(Prefix .. "Seeded", { Text = "seeded", Default = false })

    local OtherRight = SectionObj:right_card("##legitbot_other")
    OtherRight:checkbox(Prefix .. "Autowall", { Text = "autowall", Default = false })
    local AWPopup = OtherRight:popup("##aw_popup", 220)
    AWPopup:slider_int(Prefix .. "MinDamage", { Text = "min damage##aw", Default = 50, Min = 1, Max = 125, Rounding = 0 })
end

for _, Group in ipairs(WeaponGroups) do
    BuildRagebotGroupSection(Tabs.Ragebot:section(Group.Name), Group.RagePrefix, Group)
end

for _, Group in ipairs(WeaponGroups) do
    BuildLegitbotGroupSection(Tabs.Legitbot:section(Group.Name), Group.LegitPrefix)
end

local PlayerEnemySub = Tabs.Player:section("enemy")
local PlayerTeamSub = Tabs.Player:section("allies")
local PlayerLocalSub = Tabs.Player:section("local")

local function BuildPlayerOverlaySection(SectionObj)
    local ESPLeft = SectionObj:left_card("##player_esp")
    ESPLeft:checkbox("PlayerESPOverlay", { Text = "esp overlay", Default = false })

    ESPLeft:checkbox("PlayerBox", { Text = "bounding box", Default = false })
    local BoxPopup = ESPLeft:popup("##box_popup", 220)
    BoxPopup:combo("PlayerBoxStyle", { Text = "style##box", Values = { "full", "cornered" }, Default = 1, Multi = false })
    BoxPopup:checkbox("PlayerBoxFill", { Text = "fill", Default = false })
    BoxPopup:checkbox("PlayerBoxOutline", { Text = "outline", Default = false })
    BoxPopup:slider_int("PlayerBoxCornerLen", { Text = "corner length", Default = 8, Min = 2, Max = 20, Rounding = 0 })
    BoxPopup:text("visible color##box"):color_picker("PlayerBoxVisCol", { Default = Color3.fromRGB(255, 255, 255), Title = "visible color##box" })
    BoxPopup:text("occluded color##box"):color_picker("PlayerBoxOccCol", { Default = Color3.fromRGB(255, 0, 0), Title = "occluded color##box" })

    ESPLeft:checkbox("PlayerSkeleton", { Text = "skeleton", Default = false })
    local SkelPopup = ESPLeft:popup("##skeleton_popup", 220)
    SkelPopup:combo("PlayerSkelMode", { Text = "mode##skel", Values = { "normal", "backtrack" }, Default = 1, Multi = false })
    SkelPopup:slider_float("PlayerSkelThick", { Text = "thickness##skel", Default = 1.0, Min = 0.5, Max = 4.0, Rounding = 1 })
    SkelPopup:text("visible color##skel"):color_picker("PlayerSkelVisCol", { Default = Color3.fromRGB(255, 255, 255), Title = "visible color##skel" })
    SkelPopup:text("occluded color##skel"):color_picker("PlayerSkelOccCol", { Default = Color3.fromRGB(255, 0, 0), Title = "occluded color##skel" })

    ESPLeft:checkbox("PlayerHealthBar", { Text = "health bar", Default = false })
    local HPPopup = ESPLeft:popup("##health_popup", 220)
    HPPopup:combo("PlayerHPPos", { Text = "position##hp", Values = { "left", "top", "bottom" }, Default = 1, Multi = false })
    HPPopup:checkbox("PlayerHPOutline", { Text = "outline##hp", Default = false })
    HPPopup:checkbox("PlayerHPGradient", { Text = "gradient##hp", Default = false })
    HPPopup:checkbox("PlayerHPShowVal", { Text = "show value##hp", Default = false })
    HPPopup:checkbox("PlayerHPGlow", { Text = "glow##hp", Default = false })
    HPPopup:text("full color##hp"):color_picker("PlayerHPFullCol", { Default = Color3.fromRGB(0, 255, 0), Title = "full color##hp" })
    HPPopup:text("low color##hp"):color_picker("PlayerHPLowCol", { Default = Color3.fromRGB(255, 0, 0), Title = "low color##hp" })
    HPPopup:text("background##hp"):color_picker("PlayerHPBgCol", { Default = Color3.fromRGB(0, 0, 0), Title = "background##hp" })
    HPPopup:text("outline color##hp"):color_picker("PlayerHPOutCol", { Default = Color3.fromRGB(0, 0, 0), Title = "outline color##hp" })
    HPPopup:text("text color##hp"):color_picker("PlayerHPTextCol", { Default = Color3.fromRGB(255, 255, 255), Title = "text color##hp" })
    HPPopup:text("glow color##hp"):color_picker("PlayerHPGlowCol", { Default = Color3.fromRGB(255, 255, 255), Title = "glow color##hp" })
    HPPopup:slider_float("PlayerHPGlowStr", { Text = "glow strength##hp", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

    ESPLeft:checkbox("PlayerAmmoBar", { Text = "ammo bar", Default = false })
    local AmmoPopup = ESPLeft:popup("##ammo_popup", 220)
    AmmoPopup:combo("PlayerAmmoPos", { Text = "position##ammo", Values = { "left", "top", "bottom" }, Default = 1, Multi = false })
    AmmoPopup:checkbox("PlayerAmmoOutline", { Text = "outline##ammo", Default = false })
    AmmoPopup:checkbox("PlayerAmmoGradient", { Text = "gradient##ammo", Default = false })
    AmmoPopup:checkbox("PlayerAmmoShowVal", { Text = "show value##ammo", Default = false })
    AmmoPopup:checkbox("PlayerAmmoGlow", { Text = "glow##ammo", Default = false })
    AmmoPopup:text("full color##ammo"):color_picker("PlayerAmmoFullCol", { Default = Color3.fromRGB(0, 170, 255), Title = "full color##ammo" })
    AmmoPopup:text("low color##ammo"):color_picker("PlayerAmmoLowCol", { Default = Color3.fromRGB(255, 170, 0), Title = "low color##ammo" })
    AmmoPopup:text("background##ammo"):color_picker("PlayerAmmoBgCol", { Default = Color3.fromRGB(0, 0, 0), Title = "background##ammo" })
    AmmoPopup:text("outline color##ammo"):color_picker("PlayerAmmoOutCol", { Default = Color3.fromRGB(0, 0, 0), Title = "outline color##ammo" })
    AmmoPopup:text("text color##ammo"):color_picker("PlayerAmmoTextCol", { Default = Color3.fromRGB(255, 255, 255), Title = "text color##ammo" })
    AmmoPopup:text("glow color##ammo"):color_picker("PlayerAmmoGlowCol", { Default = Color3.fromRGB(255, 255, 255), Title = "glow color##ammo" })
    AmmoPopup:slider_float("PlayerAmmoGlowStr", { Text = "glow strength##ammo", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

    ESPLeft:checkbox("PlayerName", { Text = "name", Default = false })
    local NamePopup = ESPLeft:popup("##name_popup", 220)
    NamePopup:text("color##name"):color_picker("PlayerNameCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##name" })

    ESPLeft:checkbox("PlayerWeapon", { Text = "weapon", Default = false })
    local WepPopup = ESPLeft:popup("##weapon_popup", 220)
    WepPopup:combo("PlayerWepDisplay", { Text = "display##wep", Values = { "text", "icon", "text + icon" }, Default = 1, Multi = false })
    WepPopup:text("text color##wep"):color_picker("PlayerWepTextCol", { Default = Color3.fromRGB(255, 255, 255), Title = "text color##wep" })
    WepPopup:text("icon color##wep"):color_picker("PlayerWepIconCol", { Default = Color3.fromRGB(255, 255, 255), Title = "icon color##wep" })

    ESPLeft:checkbox("PlayerInfoFlags", { Text = "info flags", Default = false })
    local FlagsPopup = ESPLeft:popup("##flags_popup", 220)
    FlagsPopup:multicombo("PlayerFlagsList", {
        Text = "flags##mc",
        Values = { "money", "armor", "kit", "scoped", "defusing", "flashed", "ping", "distance" },
        Default = 1,
        Multi = true,
    })
    FlagsPopup:text("money##flags"):color_picker("FlagMoneyCol", { Default = Color3.fromRGB(150, 220, 100), Title = "money##flags" })
    FlagsPopup:text("armor##flags"):color_picker("FlagArmorCol", { Default = Color3.fromRGB(100, 180, 255), Title = "armor##flags" })
    FlagsPopup:text("kit##flags"):color_picker("FlagKitCol", { Default = Color3.fromRGB(100, 180, 255), Title = "kit##flags" })
    FlagsPopup:text("scoped##flags"):color_picker("FlagScopedCol", { Default = Color3.fromRGB(100, 180, 255), Title = "scoped##flags" })
    FlagsPopup:text("defusing##flags"):color_picker("FlagDefusingCol", { Default = Color3.fromRGB(255, 80, 80), Title = "defusing##flags" })
    FlagsPopup:text("flashed##flags"):color_picker("FlagFlashedCol", { Default = Color3.fromRGB(255, 255, 100), Title = "flashed##flags" })
    FlagsPopup:text("distance##flags"):color_picker("FlagDistanceCol", { Default = Color3.fromRGB(255, 255, 255), Title = "distance##flags" })

    ESPLeft:checkbox("PlayerOOFArrows", { Text = "oof arrows", Default = false })
    local OOFPopup = ESPLeft:popup("##oof_popup", 220)
    OOFPopup:checkbox("PlayerOOFGlow", { Text = "glow##oof", Default = false })
    OOFPopup:slider_int("PlayerOOFWidth", { Text = "width##oof", Default = 16, Min = 4, Max = 40, Rounding = 0 })
    OOFPopup:slider_int("PlayerOOFHeight", { Text = "height##oof", Default = 16, Min = 4, Max = 40, Rounding = 0 })
    OOFPopup:slider_int("PlayerOOFRadX", { Text = "radius x##oof", Default = 150, Min = 50, Max = 600, Rounding = 0 })
    OOFPopup:slider_int("PlayerOOFRadY", { Text = "radius y##oof", Default = 150, Min = 50, Max = 600, Rounding = 0 })
    OOFPopup:slider_float("PlayerOOFGlowStr", { Text = "glow strength##oof", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })
    OOFPopup:text("visible color##oof"):color_picker("PlayerOOFVisCol", { Default = Color3.fromRGB(255, 255, 255), Title = "visible color##oof" })
    OOFPopup:text("occluded color##oof"):color_picker("PlayerOOFOccCol", { Default = Color3.fromRGB(255, 0, 0), Title = "occluded color##oof" })

    local GlowLeft = SectionObj:left_card("##player_glow")
    GlowLeft:checkbox("PlayerGlow", { Text = "glow", Default = false })
    local GlowPopup = GlowLeft:popup("##glow_popup", 220)
    GlowPopup:text("color##glow"):color_picker("PlayerGlowCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##glow" })
    GlowLeft:checkbox("PlayerRagdollGlow", { Text = "ragdoll glow", Default = false })
    local GlowRagPopup = GlowLeft:popup("##glow_rag_popup", 220)
    GlowRagPopup:text("color##glow_rag"):color_picker("PlayerGlowRagCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##glow_rag" })

    local ChamsRight = SectionObj:right_card("##player_chams")
    ChamsRight:checkbox("PlayerChamsMain", { Text = "chams", Default = false })
    ChamsRight:checkbox("PlayerChamsPrimary", { Text = "primary layer", Default = false })
    ChamsRight:checkbox("PlayerChamsSecondary", { Text = "secondary layer", Default = false })
    ChamsRight:checkbox("PlayerChamsOverlay", { Text = "overlay layer", Default = false })
    ChamsRight:checkbox("PlayerChamsRagdoll", { Text = "ragdoll chams", Default = false })
    ChamsRight:checkbox("PlayerChamsRagdollPrimary", { Text = "primary layer##ragdoll", Default = false })
    ChamsRight:checkbox("PlayerChamsRagdollSecondary", { Text = "secondary layer##ragdoll", Default = false })
    ChamsRight:checkbox("PlayerChamsBacktrack", { Text = "backtrack chams", Default = false })
    ChamsRight:checkbox("PlayerChamsOnshot", { Text = "onshot chams", Default = false })
    ChamsRight:slider_int("PlayerChamsOnshotFade", { Text = "fade##ft", Default = 1, Min = 0.1, Max = 5.0, Rounding = 0 })
end

BuildPlayerOverlaySection(PlayerEnemySub)
BuildPlayerOverlaySection(PlayerTeamSub)

local LocalChamsLeft = PlayerLocalSub:left_card("##local_chams_glow")
LocalChamsLeft:checkbox("LocalChams", { Text = "chams", Default = false })
LocalChamsLeft:checkbox("LocalLowerOpacity", { Text = "lower opacity", Default = false })
local LocalAlphaPopup = LocalChamsLeft:popup("##local_alpha_popup", 220)
LocalAlphaPopup:slider_float("LocalOpacity", { Text = "opacity", Default = 0.5, Min = 0.0, Max = 1.0, Rounding = 2 })
LocalAlphaPopup:checkbox("LocalOnlyScoped", { Text = "only when scoped", Default = false })
LocalChamsLeft:checkbox("LocalRagdollChams", { Text = "ragdoll chams", Default = false })
LocalChamsLeft:checkbox("LocalGlow", { Text = "glow", Default = false })
LocalChamsLeft:checkbox("LocalRagdollGlow", { Text = "ragdoll glow", Default = false })

local ViewmodelRight = PlayerLocalSub:right_card("##viewmodel")
ViewmodelRight:checkbox("ViewmodelWeaponChams", { Text = "weapon chams", Default = false })
ViewmodelRight:checkbox("ViewmodelArmsChams", { Text = "arms chams", Default = false })

local WorldESPSub = Tabs.World:section("esp")
local WorldSceneSub = Tabs.World:section("scene")
local WorldWeatherSub = Tabs.World:section("weather")

local WorldItemsLeft = WorldESPSub:left_card("##esp_items")
WorldItemsLeft:combo("WorldItemGroup", { Text = "group##item_sel", Values = { "weapons", "grenades", "c4", "other" }, Default = 1, Multi = false })
WorldItemsLeft:checkbox("WorldItemESP", { Text = "item esp", Default = false })
WorldItemsLeft:checkbox("WorldItemChams", { Text = "item chams", Default = false })
WorldItemsLeft:checkbox("WorldItemGlow", { Text = "item glow", Default = false })

local WorldProjRight = WorldESPSub:right_card("##esp_projectiles")
WorldProjRight:combo("WorldProjGroup", { Text = "group##proj_sel", Values = { "he", "flash", "smoke", "molotov", "decoy", "inferno" }, Default = 1, Multi = false })
WorldProjRight:checkbox("WorldProjESP", { Text = "projectile esp", Default = false })
WorldProjRight:checkbox("WorldProjIndicator", { Text = "landing indicator", Default = false })

local WorldOtherRight = WorldESPSub:right_card("##esp_other")
WorldOtherRight:checkbox("WorldBombTimer", { Text = "bomb timer", Default = false })
WorldOtherRight:checkbox("WorldSpectatorList", { Text = "spectator list", Default = false })

local SceneLeft = WorldSceneSub:left_card("##world_scene_left")
SceneLeft:checkbox("SceneSkyboxMat", { Text = "skybox material", Default = false })
SceneLeft:checkbox("SceneSkyboxCol", { Text = "skybox color", Default = false })
SceneLeft:checkbox("SceneWorldCol", { Text = "world color", Default = false })
SceneLeft:checkbox("SceneLighting", { Text = "lighting", Default = false })
SceneLeft:checkbox("SceneBloom", { Text = "bloom", Default = false })
SceneLeft:checkbox("SceneGamma", { Text = "gamma", Default = false })

local SceneRight = WorldSceneSub:right_card("##world_scene_right")
SceneRight:checkbox("SceneDOF", { Text = "depth of field", Default = false })

local WeatherLeft = WorldWeatherSub:left_card("##world_weather")
WeatherLeft:checkbox("WeatherEnabled", { Text = "weather", Default = false })
local WeatherPopup = WeatherLeft:popup("##weather_popup", 220)
WeatherPopup:combo("WeatherType", { Text = "type", Values = { "snow", "rain", "stars" }, Default = 1, Multi = false })
WeatherPopup:text("color##weather"):color_picker("WeatherColor", { Default = Color3.fromRGB(255, 255, 255), Title = "color##weather" })

WeatherLeft:checkbox("WeatherFog", { Text = "fog", Default = false })
local FogPopup = WeatherLeft:popup("##fog_popup", 220)
FogPopup:slider_float("FogDensity", { Text = "density##fog", Default = 0.5, Min = 0.0, Max = 1.0, Rounding = 2 })
FogPopup:slider_float("FogAnisotropy", { Text = "anisotropy", Default = 0.5, Min = 0.0, Max = 1.0, Rounding = 2 })
FogPopup:slider_int("FogDrawDist", { Text = "draw distance", Default = 2000, Min = 500, Max = 20000, Rounding = 0 })
FogPopup:text("color##fog"):color_picker("FogColor", { Default = Color3.fromRGB(255, 255, 255), Title = "color##fog" })

WeatherLeft:checkbox("WeatherWetness", { Text = "wetness", Default = false })
local WetPopup = WeatherLeft:popup("##wetness_popup", 220)
WetPopup:slider_float("WetDensity", { Text = "density##wet", Default = 1.0, Min = 0.0, Max = 5.0, Rounding = 1 })
WetPopup:slider_float("WetSpeed", { Text = "speed##wet", Default = 1.0, Min = 0.0, Max = 3.0, Rounding = 1 })

WeatherLeft:checkbox("WeatherWind", { Text = "wind", Default = false })
local WindPopup = WeatherLeft:popup("##wind_popup", 220)
WindPopup:slider_float("WindStrength", { Text = "strength##wind", Default = 1.0, Min = 0.0, Max = 5.0, Rounding = 1 })
WindPopup:slider_int("WindDirection", { Text = "direction##wind", Default = 0, Min = 0, Max = 360, Rounding = 0 })
WindPopup:slider_float("WindTurbulence", { Text = "turbulence##wind", Default = 1.0, Min = 0.0, Max = 5.0, Rounding = 1 })

local MiscGeneralSub = Tabs.Misc:section("general")
local MiscRemovalsSub = Tabs.Misc:section("removals")
local MiscCameraSub = Tabs.Misc:section("camera")
local MiscHUDSub = Tabs.Misc:section("hud")

local MiscImpactsLeft = MiscGeneralSub:left_card("##misc_impacts")
MiscImpactsLeft:checkbox("MiscHitLogs", { Text = "hit logs", Default = false })
local HitLogPopup = MiscImpactsLeft:popup("##hitlog_popup", 220)
HitLogPopup:slider_float("MiscHitLogDur", { Text = "duration##hl", Default = 3.0, Min = 0.5, Max = 10.0, Rounding = 1, Unit = "s" })

MiscImpactsLeft:checkbox("MiscConsoleLogs", { Text = "console logs", Default = false })
MiscImpactsLeft:checkbox("MiscChatLogs", { Text = "chat logs", Default = false })

MiscImpactsLeft:checkbox("MiscMissLogs", { Text = "miss logs", Default = false })
local MissLogPopup = MiscImpactsLeft:popup("##misslog_popup", 220)
MissLogPopup:slider_float("MiscMissLogDur", { Text = "duration##ml", Default = 3.0, Min = 0.5, Max = 10.0, Rounding = 1, Unit = "s" })

MiscImpactsLeft:checkbox("MiscHitSound", { Text = "hit sound", Default = false })
local HitSoundPopup = MiscImpactsLeft:popup("##hitsound_popup", 220)
HitSoundPopup:combo("MiscHitSoundType", {
    Text = "type##hs",
    Values = { "shop click", "home click", "bell", "killcard", "bullet casing", "coin pickup", "item drop", "popcan", "key press", "custom" },
    Default = 1,
    Multi = false,
})
HitSoundPopup:slider_int("MiscHitSoundVol", { Text = "volume##hs", Default = 100, Min = 1.0, Max = 100.0, Rounding = 0, Unit = "%" })

MiscImpactsLeft:checkbox("MiscHitMarker", { Text = "hit marker", Default = false })
local HitMarkerPopup = MiscImpactsLeft:popup("##hitmarker_popup", 220)
HitMarkerPopup:combo("MiscHitMarkerType", { Text = "type##hm", Values = { "classic", "damage", "both" }, Default = 1, Multi = false })
HitMarkerPopup:slider_float("MiscHitMarkerDur", { Text = "duration##hm", Default = 1.0, Min = 0.1, Max = 5.0, Rounding = 1, Unit = "s" })
HitMarkerPopup:text("color##hm"):color_picker("MiscHitMarkerCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##hm" })

MiscImpactsLeft:checkbox("MiscHitEffect", { Text = "hit effect", Default = false })
local HitFXPopup = MiscImpactsLeft:popup("##hitfx_popup", 220)
HitFXPopup:text("color##hitfx"):color_picker("MiscHitFXCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##hitfx" })
HitFXPopup:slider_float("MiscHitFXDur", { Text = "duration##hitfx", Default = 1.0, Min = 0.1, Max = 5.0, Rounding = 1, Unit = "s" })
HitFXPopup:slider_int("MiscHitFXStr", { Text = "strength##hitfx", Default = 50, Min = 1.0, Max = 100.0, Rounding = 0, Unit = "%" })

MiscImpactsLeft:checkbox("MiscDeathSound", { Text = "death sound", Default = false })
local DeathSoundPopup = MiscImpactsLeft:popup("##deathsound_popup", 220)
DeathSoundPopup:combo("MiscDeathSoundType", {
    Text = "type##ds",
    Values = { "shop click", "home click", "bell", "killcard", "bullet casing", "coin pickup", "item drop", "popcan", "key press", "custom" },
    Default = 1,
    Multi = false,
})
DeathSoundPopup:slider_int("MiscDeathSoundVol", { Text = "volume##ds", Default = 100, Min = 1.0, Max = 100.0, Rounding = 0, Unit = "%" })

MiscImpactsLeft:checkbox("MiscDeathEffect", { Text = "death effect", Default = false })
local DeathFXPopup = MiscImpactsLeft:popup("##deathfx_popup", 220)
DeathFXPopup:text("color##deathfx"):color_picker("MiscDeathFXCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##deathfx" })

MiscImpactsLeft:checkbox("MiscScoreboardWeps", { Text = "scoreboard weapons", Default = false })
local ScoreboardPopup = MiscImpactsLeft:popup("##scoreboardeq_popup", 220)
ScoreboardPopup:text("color##scoreboardeq"):color_picker("MiscScoreboardCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##scoreboardeq" })

MiscImpactsLeft:checkbox("MiscBulletImpacts", { Text = "bullet impacts", Default = false })
local BulletFXPopup = MiscImpactsLeft:popup("##bulletfx_popup", 220)
BulletFXPopup:combo("MiscBulletFXType", { Text = "type##bulletfx", Values = { "overlay", "sparks", "both" }, Default = 1, Multi = false })
BulletFXPopup:slider_float("MiscBulletFXDur", { Text = "duration##bulletfx", Default = 1.0, Min = 0.1, Max = 5.0, Rounding = 1, Unit = "s" })
BulletFXPopup:text("fill##bulletfx"):color_picker("MiscBulletFillCol", { Default = Color3.fromRGB(255, 255, 255), Title = "fill##bulletfx" })
BulletFXPopup:text("edge##bulletfx"):color_picker("MiscBulletEdgeCol", { Default = Color3.fromRGB(255, 255, 255), Title = "edge##bulletfx" })
BulletFXPopup:checkbox("MiscBulletFXGlow", { Text = "glow##bulletfx", Default = false })
BulletFXPopup:slider_float("MiscBulletFXGlowStr", { Text = "glow strength##bulletfx", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })
BulletFXPopup:text("spark##bulletfx"):color_picker("MiscBulletSparkCol", { Default = Color3.fromRGB(255, 255, 255), Title = "spark##bulletfx" })

MiscImpactsLeft:checkbox("MiscBulletTracers", { Text = "bullet tracers", Default = false })
local TracersPopup = MiscImpactsLeft:popup("##tracers_popup", 220)
TracersPopup:slider_float("MiscTracerDur", { Text = "duration##tracer", Default = 1.0, Min = 0.1, Max = 5.0, Rounding = 1, Unit = "s" })
TracersPopup:text("color##tracer"):color_picker("MiscTracerCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##tracer" })

local MiscVisualsLeft = MiscGeneralSub:left_card("##misc_visuals")
MiscVisualsLeft:checkbox("MiscProjTraj", { Text = "projectile trajectory", Default = false })
local TrajPopup = MiscVisualsLeft:popup("##traj_popup", 220)
TrajPopup:checkbox("MiscTrajStraight", { Text = "straight throw", Default = false })
TrajPopup:text("held color"):color_picker("MiscTrajHeldCol", { Default = Color3.fromRGB(255, 255, 255), Title = "held color" })
TrajPopup:text("thrown color"):color_picker("MiscTrajThrownCol", { Default = Color3.fromRGB(255, 255, 255), Title = "thrown color" })
TrajPopup:text("will damage held color"):color_picker("MiscTrajDmgHeldCol", { Default = Color3.fromRGB(255, 0, 0), Title = "will damage held color" })
TrajPopup:text("will damage thrown color"):color_picker("MiscTrajDmgThrownCol", { Default = Color3.fromRGB(255, 0, 0), Title = "will damage thrown color" })

MiscVisualsLeft:checkbox("MiscDLight", { Text = "dynamic light", Default = false })
local DLightPopup = MiscVisualsLeft:popup("##dlight_popup", 220)
DLightPopup:text("color##dl"):color_picker("MiscDLightCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##dl" })
DLightPopup:slider_int("MiscDLightRad", { Text = "radius##dl", Default = 500, Min = 50.0, Max = 15000.0, Rounding = 0 })
DLightPopup:slider_int("MiscDLightZOff", { Text = "z offset##dl", Default = 10, Min = 0.0, Max = 100.0, Rounding = 0 })

MiscVisualsLeft:checkbox("MiscPenCrosshair", { Text = "penetration crosshair", Default = false })
local PenPopup = MiscVisualsLeft:popup("##pen_popup", 220)
PenPopup:checkbox("MiscPenGlow", { Text = "glow##pen", Default = false })
PenPopup:slider_float("MiscPenGlowStr", { Text = "glow strength##pen", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })
PenPopup:text("can penetrate##pen"):color_picker("MiscPenCanFill", { Default = Color3.fromRGB(0, 255, 0), Title = "can penetrate##pen" })
PenPopup:text("can pen outline##pen"):color_picker("MiscPenCanOut", { Default = Color3.fromRGB(0, 255, 0), Title = "can pen outline##pen" })
PenPopup:text("blocked##pen"):color_picker("MiscPenBlkFill", { Default = Color3.fromRGB(255, 0, 0), Title = "blocked##pen" })
PenPopup:text("blocked outline##pen"):color_picker("MiscPenBlkOut", { Default = Color3.fromRGB(255, 0, 0), Title = "blocked outline##pen" })

local MiscMovementRight = MiscGeneralSub:right_card("##misc_movement")
MiscMovementRight:checkbox("MiscBhop", { Text = "bhop", Default = false })
MiscMovementRight:checkbox("MiscAirstrafe", { Text = "airstrafe", Default = false })
local AirstrafePopup = MiscMovementRight:popup("##airstrafe_popup", 220)
AirstrafePopup:checkbox("MiscAirstrafeDir", { Text = "fully directional", Default = false })

MiscMovementRight:checkbox("MiscTestStrafer", { Text = "test strafer", Default = false })
MiscMovementRight:checkbox("MiscJumpbug", { Text = "jumpbug", Default = false })
MiscMovementRight:checkbox("MiscFastladder", { Text = "fastladder", Default = false })
MiscMovementRight:checkbox("MiscEdgejump", { Text = "edgejump", Default = false })
MiscMovementRight:checkbox("MiscEdgestop", { Text = "edgestop", Default = false })
MiscMovementRight:checkbox("MiscEdgebug", { Text = "edgebug", Default = false })
local EdgebugPopup = MiscMovementRight:popup("##edgebug_popup", 240)
EdgebugPopup:combo("MiscEdgebugMode", {
    Text = "mode##eb",
    Values = { "0: loose", "1: edge trace (default)", "2: no jump held", "3: min speed", "4: strict vz" },
    Default = 2,
    Multi = false,
})
EdgebugPopup:slider_int("MiscEdgebugPasses", { Text = "passes##eb", Default = 1, Min = 1, Max = 5, Rounding = 0 })
EdgebugPopup:checkbox("MiscEdgebugJumpSteps", { Text = "jump steps##eb", Default = false })

MiscMovementRight:checkbox("MiscSlowwalk", { Text = "slowwalk", Default = false })
local SlowwalkPopup = MiscMovementRight:popup("##slowwalk_popup", 220)
SlowwalkPopup:slider_float("MiscSlowwalkSpeed", { Text = "speed", Default = 50.0, Min = 1.0, Max = 100.0, Rounding = 2, Unit = "s" })

local MiscOtherRight = MiscGeneralSub:right_card("##misc_other")
MiscOtherRight:checkbox("MiscRevealRadar", { Text = "reveal radar", Default = false })
MiscOtherRight:checkbox("MiscPreserveKillfeed", { Text = "preserve killfeed", Default = false })
MiscOtherRight:checkbox("MiscDisableGameLogs", { Text = "disable game logs", Default = false })

MiscOtherRight:checkbox("MiscAutoBuy", { Text = "auto buy", Default = false })
local AutobuyPopup = MiscOtherRight:popup("##autobuy_popup", 220)
AutobuyPopup:combo("MiscPrimaryWep", {
    Text = "primary##ab",
    Values = { "none", "rifle", "scoped rifle", "scout", "awp", "auto sniper" },
    Default = 1,
    Multi = false,
})
AutobuyPopup:combo("MiscSecondaryWep", {
    Text = "secondary##ab",
    Values = { "none", "dual elites", "five-seven/tec-9", "deagle", "revolver" },
    Default = 1,
    Multi = false,
})
AutobuyPopup:checkbox("MiscBuyArmor", { Text = "armor##ab", Default = false })
AutobuyPopup:checkbox("MiscBuyDefuser", { Text = "defuser##ab", Default = false })
AutobuyPopup:checkbox("MiscBuyTaser", { Text = "taser##ab", Default = false })
AutobuyPopup:multicombo("MiscBuyGrenades", {
    Text = "grenades##ab",
    Values = { "molotov", "he grenade", "smoke", "flashbang", "decoy" },
    Default = 1,
    Multi = true,
})

MiscOtherRight:checkbox("MiscClantag", { Text = "clantag", Default = false })
MiscOtherRight:checkbox("MiscOverrideName", { Text = "override name", Default = false })
local OverrideNamePopup = MiscOtherRight:popup("##override_name_popup", 220)
OverrideNamePopup:text_input("MiscNameInput", { Text = "name##nc", Default = "", Placeholder = "player name..." })

MiscOtherRight:checkbox("WatermarkEnabled", {
    Text = "watermark",
    Default = true,
    Callback = function(Value)
        Library:SetWatermarkVisibility(Value)
    end,
})
local WatermarkPopup = MiscOtherRight:popup("##watermark_popup", 200)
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
    WatermarkPopup:checkbox(Entry[1], {
        Text = Entry[2],
        Default = true,
        Callback = function(Value)
            Library:SetWatermarkOptions({ [Entry[3]] = Value })
        end,
    })
end

local RemovalsLeft = MiscRemovalsSub:left_card("##misc_removals")
RemovalsLeft:checkbox("RemCrosshair", { Text = "remove crosshair", Default = false })
RemovalsLeft:checkbox("RemScope", { Text = "remove scope", Default = false })
RemovalsLeft:checkbox("RemOverhead", { Text = "remove overhead", Default = false })
RemovalsLeft:checkbox("RemLegs", { Text = "remove legs", Default = false })
RemovalsLeft:checkbox("RemRecoil", { Text = "remove recoil", Default = false })
RemovalsLeft:checkbox("RemSkyboxFog", { Text = "remove skybox fog", Default = false })
RemovalsLeft:checkbox("Rem3DSkybox", { Text = "remove 3d skybox", Default = false })
RemovalsLeft:checkbox("RemDecals", { Text = "remove decals", Default = false })
RemovalsLeft:checkbox("RemSmoke", { Text = "remove smoke", Default = false })
RemovalsLeft:slider_int("RemFlashAlpha", { Text = "flash alpha##flash", Default = 100, Min = 0.0, Max = 100.0, Rounding = 0, Unit = "%" })

local CameraLeft = MiscCameraSub:left_card("##misc_camera")
CameraLeft:checkbox("CamChangeFOV", { Text = "custom fov", Default = false })
local CamFOVPopup = CameraLeft:popup("##fov_popup", 220)
CamFOVPopup:slider_int("CamFOV", { Text = "fov", Default = 90, Min = 60.0, Max = 150.0, Rounding = 0 })
CamFOVPopup:checkbox("CamScopedFOVOverride", { Text = "scoped fov override", Default = false })
CamFOVPopup:slider_int("CamScopedFOV", { Text = "scoped fov", Default = 45, Min = 10.0, Max = 90.0, Rounding = 0 })

CameraLeft:checkbox("CamThirdperson", { Text = "thirdperson", Default = false })
local CamTPPopup = CameraLeft:popup("##tp_popup", 220)
CamTPPopup:slider_int("CamTPDist", { Text = "distance", Default = 100, Min = 35.0, Max = 200.0, Rounding = 0 })
CamTPPopup:slider_int("CamTPHull", { Text = "hull size", Default = 10, Min = 0.0, Max = 20.0, Rounding = 0 })

CameraLeft:checkbox("CamAspectRatio", { Text = "aspect ratio", Default = false })
local CamARPopup = CameraLeft:popup("##ar_popup", 220)
CamARPopup:slider_float("CamARVal", { Text = "ratio##ar", Default = 1.333, Min = 1.0, Max = 1.78, Rounding = 3 })

local ViewmodelAdjustRight = MiscCameraSub:right_card("##misc_viewmodel")
ViewmodelAdjustRight:checkbox("VMEnabled", { Text = "viewmodel adjust", Default = false })
local VMPopup = ViewmodelAdjustRight:popup("##vm_popup", 220)
VMPopup:slider_float("VMOffX", { Text = "offset x", Default = 0.0, Min = -10.0, Max = 10.0, Rounding = 1 })
VMPopup:slider_float("VMOffY", { Text = "offset y", Default = 0.0, Min = -10.0, Max = 10.0, Rounding = 1 })
VMPopup:slider_float("VMOffZ", { Text = "offset z", Default = 0.0, Min = -10.0, Max = 10.0, Rounding = 1 })
VMPopup:slider_int("VMFOV", { Text = "fov", Default = 68, Min = 54.0, Max = 90.0, Rounding = 0 })

local HUDLeft = MiscHUDSub:left_card("##misc_hud")
HUDLeft:checkbox("HUDCrosshair", { Text = "crosshair overlay", Default = false })
local XHairPopup = HUDLeft:popup("##xhair_popup", 220)
XHairPopup:slider_float("XHairSize", { Text = "size##xhair", Default = 3.0, Min = 0.5, Max = 10.0, Rounding = 1 })
XHairPopup:slider_float("XHairOutline", { Text = "outline##xhair", Default = 1.0, Min = 0.0, Max = 4.0, Rounding = 1 })
XHairPopup:text("color##xhair"):color_picker("XHairCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##xhair" })
XHairPopup:text("outline color##xhair"):color_picker("XHairOutCol", { Default = Color3.fromRGB(0, 0, 0), Title = "outline color##xhair" })

HUDLeft:checkbox("HUDScope", { Text = "scope overlay", Default = false })
local ScopePopup = HUDLeft:popup("##scope_popup", 220)
ScopePopup:slider_int("ScopeLen", { Text = "line length", Default = 100, Min = 10.0, Max = 500.0, Rounding = 0 })
ScopePopup:slider_int("ScopeGap", { Text = "gap##scope", Default = 10, Min = 0.0, Max = 50.0, Rounding = 0 })
ScopePopup:slider_float("ScopeThick", { Text = "thickness##scope", Default = 1.0, Min = 0.5, Max = 5.0, Rounding = 2 })
ScopePopup:slider_int("ScopeAnimSpeed", { Text = "anim speed", Default = 10, Min = 1.0, Max = 30.0, Rounding = 0 })
ScopePopup:text("color##scope"):color_picker("ScopeCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##scope" })
ScopePopup:checkbox("ScopeFadeIn", { Text = "fade in##scope", Default = false })
ScopePopup:checkbox("ScopeGlow", { Text = "glow##scope", Default = false })
ScopePopup:slider_float("ScopeGlowStr", { Text = "glow strength##scope", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

HUDLeft:checkbox("HUDVelCounter", { Text = "velocity counter", Default = false })
HUDLeft:checkbox("HUDVelChart", { Text = "velocity chart", Default = false })
local VelHUDPopup = HUDLeft:popup("##velocity_hud_popup", 220)
VelHUDPopup:text("color##velocity"):color_picker("VelHUDCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##velocity" })
VelHUDPopup:slider_int("VelBottomOff", { Text = "bottom offset", Default = 60, Min = 20.0, Max = 200.0, Rounding = 0 })
VelHUDPopup:slider_int("VelChartW", { Text = "chart width", Default = 200, Min = 120.0, Max = 320.0, Rounding = 0 })
VelHUDPopup:slider_int("VelChartH", { Text = "chart height", Default = 48, Min = 24.0, Max = 80.0, Rounding = 0 })

local HUDHatRight = MiscHUDSub:right_card("##misc_hud_hat")
HUDHatRight:checkbox("HUDHatEnabled", { Text = "hat", Default = false })
local HatPopup = HUDHatRight:popup("##hat_popup", 220)
HatPopup:combo("HUDHatType", { Text = "type##hat", Values = { "kasa", "bucket" }, Default = 1, Multi = false })
HatPopup:text("color##hat"):color_picker("HUDHatCol", { Default = Color3.fromRGB(255, 255, 255), Title = "color##hat" })
HatPopup:text("secondary color##hat"):color_picker("HUDHatSecCol", { Default = Color3.fromRGB(255, 255, 255), Title = "secondary color##hat" })
HatPopup:checkbox("HUDHatGlow", { Text = "glow##hat", Default = false })
HatPopup:slider_float("HUDHatGlowStr", { Text = "glow strength##hat", Default = 0.5, Min = 0.1, Max = 1.0, Rounding = 2 })

local SkinsGunsSub = Tabs.Skins:section("weapons")
local SkinsKnivesSub = Tabs.Skins:section("knives")
local SkinsGlovesSub = Tabs.Skins:section("gloves")
local SkinsAgentsSub = Tabs.Skins:section("agents")

local SkinsGridCard = SkinsGunsSub:left_card("##skins_grid")
SkinsGridCard:text_input("SkinsSearch", { Text = "search...", Default = "", Placeholder = "search..." })

local SkinsBrowserCard = SkinsGunsSub:right_card("##skins_browser")
SkinsBrowserCard:text_input("SkinsWearInput", { Text = "wear", Default = "0.0100", Placeholder = "0.0000 - 1.0000" })
SkinsBrowserCard:text_input("SkinsSeedInput", { Text = "##seed_input", Default = "0", Placeholder = "0-1000" })
SkinsBrowserCard:checkbox("SkinsStatTrak", { Text = "stattrak", Default = false })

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
