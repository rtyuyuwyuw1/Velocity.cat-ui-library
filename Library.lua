local InputService = game:GetService('UserInputService');
local TextService = game:GetService('TextService');
local CoreGui = game:GetService('CoreGui');
local Teams = game:GetService('Teams');
local Players = game:GetService('Players');
local RunService = game:GetService('RunService')
local TweenService = game:GetService('TweenService');
local Lighting = game:GetService('Lighting');
local RenderStepped = RunService.RenderStepped;
local LocalPlayer = Players.LocalPlayer;
local Mouse = LocalPlayer:GetMouse();

local ProtectGui = protectgui or (syn and syn.protect_gui) or (function() end);

local ScreenGui = Instance.new('ScreenGui');
ProtectGui(ScreenGui);
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global;
ScreenGui.Parent = CoreGui;

local Toggles = {};
local Options = {};

getgenv().Toggles = Toggles;
getgenv().Options = Options;

local Library = {
    Registry = {};
    RegistryMap = {};

    HudRegistry = {};

    FontColor = Color3.fromRGB(221, 229, 255);
    MainColor = Color3.fromRGB(17, 17, 17);
    BackgroundColor = Color3.fromRGB(31, 31, 35);

    AccentColor = Color3.fromRGB(173, 192, 255);
    OutlineColor = Color3.fromRGB(33, 35, 41);
    RiskColor = Color3.fromRGB(255, 50, 50),

    Black = Color3.new(0, 0, 0);

    Font = Enum.Font.Gotham,
    FontBold = Enum.Font.GothamBold,
    FontMedium = Enum.Font.GothamMedium,
    FontFace = nil,
    FontFaceBold = nil,
    UseInterFont = false,
    FontSize = 15,
    InterBoundsHeightSemiBold = 2958,
    InterBoundsHeightBold = 2968,
    HudTextWidths = {},
    HudTextPending = {},

    Transparency = {
        Window = 1 - 175 / 255,
        Card = 1 - 82 / 255,
        CardHover = 1 - 120 / 255,
        Elevated = 1 - 118 / 255,
        Button = 1 - 82 / 255,
        ButtonHover = 1 - 120 / 255,
        Track = 1 - 160 / 255,
        Popup = 1 - 170 / 255,
        Text = 1 - 235 / 255,
        Dim = 1 - 82 / 255,
        Separator = 1 - 30 / 255,
        AccentTint = 1 - 38 / 255,
        Selected = 1 - 42 / 255,
        HitTint = 1 - 90 / 255,
    };

    Rounding = {
        Window = 12,
        Card = 10,
        Button = 8,
        Control = 6,
        Checkbox = 4,
        Popup = 8,
        Small = 4,
        Combo = 4,
        Keybind = 4,
        Swatch = 4,
    };

    ThemePresetIndex = 1;
    ThemeSwatches = {};
    Animations = {};

    OpenedFrames = {};
    DependencyBoxes = {};

    Signals = {};
    ScreenGui = ScreenGui;

    Toggled = false;

    WireframeDrag = false;
    Windows = {};
    Popups = {};
    ActivePopup = nil;
    IntroDuration = 0;
    IntroEnabled = true;
    IntroLogoAspect = 17 / 14;

    KeybindMode = 'Active';

    NotifyConfig = {
        Alignment = 'Left';
        BarSide   = 'Left';
        PositionX = 10;
        PositionY = 10;
        Transparency = 0;
        HighlightText = {}; -- string or array of strings to highlight in notifications
        HighlightColor = nil; -- defaults to the current AccentColor
    };
    KeybindTransparency = 0;

    WatermarkOptions = {
        Enabled = true;
        ShowFps = true;
        ShowPing = true;
        ShowTime = true;
        ShowUser = true;
        ShowMap = true;
        ShowTick = true;
        ShowVelocity = true;
        Custom = false;
        CustomText = '';
    };
    WatermarkUser = 'developer';
    WatermarkName = 'velocity.cat';
    WatermarkMap = nil;
};

Library.EnabledBlur = true;
Library.BlurParts = {};
Library.BlurModules = {};
function Library:AddUIBlur(GuiObject)
    if not Library.EnabledBlur or not GuiObject then
        return nil;
    end;
    local Success, Blur = pcall(function()
        local Effect = Instance.new('UIBlur');
        Effect.Strength = Enum.UIBlurStrength.Heavy;
        Effect.Transparency = 1;
        Effect.Parent = GuiObject;
        return Effect;
    end);
    if Success then
        return Blur;
    end;
    return nil;
end;

Library.GetCalculatePosition = function(planePos, planeNormal, rayOrigin, rayDirection)
    local n = planeNormal;
    local d = rayDirection;
    local v = rayOrigin - planePos;
    local num = (n.X * v.X) + (n.Y * v.Y) + (n.Z * v.Z);
    local den = (n.X * d.X) + (n.Y * d.Y) + (n.Z * d.Z);
    local a = -num / den;
    return rayOrigin + (a * rayDirection);
end;

function Library:CreateBlurModule(Frame, Signal)
    if not Library.EnabledBlur then
        return nil;
    end;

    local Camera = workspace.CurrentCamera;
    if not Camera then
        return nil;
    end;

    local Module = {
        Frame = Frame;
        Signal = Signal;
        Part = nil;
        BlockMesh = nil;
        DoF = nil;
        Connections = {};
        Running = true;
    };

    local function EnsureInstances()
        if not Module.Part or not Module.Part.Parent then
            if Module.Part then
                pcall(function() Module.Part:Destroy() end);
            end;
            local Part = Instance.new('Part');
            local BlockMesh = Instance.new('BlockMesh');
            BlockMesh.Parent = Part;
            Part.Material = Enum.Material.Glass;
            Part.Transparency = 1;
            Part.Reflectance = 1;
            Part.CastShadow = false;
            Part.Anchored = true;
            Part.CanCollide = false;
            Part.CanQuery = false;
            Part.Size = Vector3.new(1, 1, 1) * 0.01;
            Part.Color = Color3.fromRGB(0, 0, 0);
            Part.Parent = Camera;
            Module.Part = Part;
            Module.BlockMesh = BlockMesh;
        end;

        if not Module.DoF or not Module.DoF.Parent then
            if Module.DoF then
                pcall(function() Module.DoF:Destroy() end);
            end;
            local DoF = Instance.new('DepthOfFieldEffect');
            DoF.Enabled = true;
            DoF.FarIntensity = 0;
            DoF.FocusDistance = 0;
            DoF.InFocusRadius = 1000;
            DoF.NearIntensity = 0;
            DoF.Parent = Lighting;
            Module.DoF = DoF;
        end;

        if workspace.CurrentCamera and workspace.CurrentCamera ~= Camera then
            Camera = workspace.CurrentCamera;
            if Module.Part then
                Module.Part.Parent = Camera;
            end;
        end;
    end;

    local function UpdateFunction()
        if not Module.Running then
            return;
        end;

        EnsureInstances();

        local Active = Library.Toggled;

        if Active then
            Module.DoF.Enabled = true;
            Module.DoF.NearIntensity = 1;
            Module.DoF.FarIntensity = 0;
            Module.DoF.FocusDistance = 0;
            Module.DoF.InFocusRadius = 1000;
            Module.Part.Transparency = 0.97;
            Module.Part.Size = Vector3.new(1, 1, 1) * 0.01;
            if Module.Part.Parent ~= Camera then
                Module.Part.Parent = Camera;
            end;
        else
            Module.DoF.NearIntensity = 0;
            Module.Part.Transparency = 1;
            Module.Part.Size = Vector3.zero;
            Module.Part.Parent = nil;
            return;
        end;

        if not Frame or not Frame.Parent then return end;

        local corner0 = Frame.AbsolutePosition;
        local corner1 = corner0 + Frame.AbsoluteSize;

        local ray0 = Camera:ScreenPointToRay(corner0.X, corner0.Y, 1);
        local ray1 = Camera:ScreenPointToRay(corner1.X, corner1.Y, 1);

        local planeOrigin = Camera.CFrame.Position + Camera.CFrame.LookVector * (0.05 - Camera.NearPlaneZ);
        local planeNormal = Camera.CFrame.LookVector;

        local pos0 = Library.GetCalculatePosition(planeOrigin, planeNormal, ray0.Origin, ray0.Direction);
        local pos1 = Library.GetCalculatePosition(planeOrigin, planeNormal, ray1.Origin, ray1.Direction);

        pos0 = Camera.CFrame:PointToObjectSpace(pos0);
        pos1 = Camera.CFrame:PointToObjectSpace(pos1);

        local size   = pos1 - pos0;
        local center = (pos0 + pos1) / 2;

        Module.BlockMesh.Offset = center;
        Module.BlockMesh.Scale  = size / 0.0101;
        Module.Part.CFrame = Camera.CFrame;
    end;

    table.insert(Module.Connections, RenderStepped:Connect(function()
        pcall(UpdateFunction);
    end));

    table.insert(Module.Connections, Camera:GetPropertyChangedSignal('CFrame'):Connect(function()
        pcall(UpdateFunction);
    end));

    table.insert(Module.Connections, InputService.InputChanged:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1
            or Input.UserInputType == Enum.UserInputType.MouseMovement
            or Input.UserInputType == Enum.UserInputType.Touch then
            pcall(UpdateFunction);
        end;
    end));

    Module.Thread = task.spawn(function()
        while Module.Running do
            task.wait(0.25);
            pcall(UpdateFunction);
        end;
    end);

    Module.Destroy = function()
        Module.Running = false;
        for _, Conn in next, Module.Connections do
            pcall(function() Conn:Disconnect() end);
        end;
        table.clear(Module.Connections);
        if Module.Thread then
            task.cancel(Module.Thread);
        end;
        if Module.Part then pcall(function() Module.Part:Destroy() end) end;
        if Module.DoF then pcall(function() Module.DoF:Destroy() end) end;
        for i = #Library.BlurModules, 1, -1 do
            if Library.BlurModules[i] == Module then
                table.remove(Library.BlurModules, i);
            end;
        end;
    end;

    table.insert(Library.BlurModules, Module);
    return Module;
end;

function Library:DestroyAllBlurModules()
    for i = #Library.BlurModules, 1, -1 do
        local M = Library.BlurModules[i];
        if M and M.Destroy then
            M.Destroy();
        end;
    end;
end;

Library.BlurImageURL = 'https://raw.githubusercontent.com/rtyuyuwyuw1/Velocity.cat-ui-library/refs/heads/main/assets/blur.png';
Library.BlurImageFolder = 'velocity.cat';
Library.BlurImageFile = 'blur.png';
Library.BlurImageTransparency = 0.4;
Library.BlurImageEnabled = true;
Library.BlurImageAsset = nil;
Library.BlurImageTried = false;
Library.BlurImages = {};

function Library:ResolveBlurImage(Force)
    if not Library.BlurImageEnabled then
        return nil;
    end;
    if Library.BlurImageAsset and not Force then
        return Library.BlurImageAsset;
    end;
    if Library.BlurImageTried and not Force then
        return nil;
    end;
    Library.BlurImageTried = true;

    if type(writefile) ~= 'function' or type(getcustomasset) ~= 'function' or type(isfile) ~= 'function' then
        return nil;
    end;

    local Folder = (tostring(Library.BlurImageFolder or ''):gsub('[\\/]+$', ''));
    if Folder == '' then
        Folder = 'velocity.cat';
    end;
    local Path = Folder .. '/' .. Library.BlurImageFile;

    if type(makefolder) == 'function' and type(isfolder) == 'function' then
        local Current = '';
        for Part in Folder:gmatch('[^\\/]+') do
            Current = (Current == '') and Part or (Current .. '/' .. Part);
            pcall(function()
                if not isfolder(Current) then
                    makefolder(Current);
                end;
            end);
        end;
    end;

    local Need = true;
    pcall(function()
        if isfile(Path) then
            if type(readfile) == 'function' then
                Need = #readfile(Path) == 0; -- 空檔案就重新下載
            else
                Need = false;
            end;
        end;
    end);

    if Need then
        local Ok, Data = pcall(function()
            return game:HttpGet(Library.BlurImageURL);
        end);
        if Ok and type(Data) == 'string' and #Data > 0 then
            pcall(writefile, Path, Data);
        end;
    end;

    local Ok, Asset = pcall(getcustomasset, Path);
    if Ok and type(Asset) == 'string' and Asset ~= '' then
        Library.BlurImageAsset = Asset;
        return Asset;
    end;
    return nil;
end;

function Library:AddBlurImage(Parent, Radius, ZIndex)
    if not Parent then
        return nil;
    end;
    local Asset = Library:ResolveBlurImage();
    if not Asset then
        return nil;
    end;
    local Image = Library:Create('ImageLabel', {
        Name = 'BlurImage';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromScale(0, 0);
        Size = UDim2.fromScale(1, 1);
        Image = Asset;
        ImageTransparency = Library.BlurImageTransparency;
        ScaleType = Enum.ScaleType.Crop;
        ZIndex = ZIndex or Parent.ZIndex;
        Parent = Parent;
    });
    if Radius then
        Library:AddCorner(Image, Radius);
    end;
    table.insert(Library.BlurImages, Image);
    return Image;
end;

function Library:SetBlurAlpha(Image, Alpha)
    if Image and Image.Parent then
        Image.ImageTransparency = 1 - (1 - Library.BlurImageTransparency) * math.clamp(Alpha or 1, 0, 1);
    end;
end;

function Library:SetBlurImageTransparency(Value)
    Library.BlurImageTransparency = math.clamp(Value or 0.4, 0, 1);
    for Idx = #Library.BlurImages, 1, -1 do
        local Image = Library.BlurImages[Idx];
        if Image and Image.Parent then
            Image.ImageTransparency = Library.BlurImageTransparency;
        else
            table.remove(Library.BlurImages, Idx);
        end;
    end;
end;

function Library:SetBlurImageFolder(Folder)
    Library.BlurImageFolder = Folder;
    Library.BlurImageAsset = nil;
    local Asset = Library:ResolveBlurImage(true);
    for _, Image in ipairs(Library.BlurImages) do
        if Image and Image.Parent and Asset then
            Image.Image = Asset;
        end;
    end;
end;

Library.KeyPickerList = {};

local function DecodeBase64(Data)
    local Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    local Lookup = {};
    for Idx = 1, #Alphabet do
        Lookup[string.byte(Alphabet, Idx)] = Idx - 1;
    end;
    local Out = {};
    local Buffer, Bits = 0, 0;
    for Idx = 1, #Data do
        local Byte = string.byte(Data, Idx);
        if Byte == 61 then
            break;
        end;
        local Value = Lookup[Byte];
        if Value then
            Buffer = Buffer * 64 + Value;
            Bits = Bits + 6;
            if Bits >= 8 then
                Bits = Bits - 8;
                local Pow = 2 ^ Bits;
                local ByteOut = math.floor(Buffer / Pow);
                Out[#Out + 1] = string.char(ByteOut % 256);
                Buffer = Buffer - ByteOut * Pow;
            end;
        end;
    end;
    return table.concat(Out);
end;

function Library:LoadCustomAsset(FileName, EncodedData, Candidates)
    if type(getcustomasset) ~= 'function' then
        return nil, nil;
    end;
    local function Resolve(Name)
        local Ok, Result = pcall(getcustomasset, Name);
        if Ok and type(Result) == 'string' and Result ~= '' then
            return Result, Name;
        end;
        local OkWs, ResultWs = pcall(getcustomasset, 'workspace/' .. Name);
        if OkWs and type(ResultWs) == 'string' and ResultWs ~= '' then
            return ResultWs, Name;
        end;
        return nil, nil;
    end;

    local Existing, ExistingName = Resolve(FileName);
    if Existing then
        return Existing, ExistingName;
    end;
    if EncodedData and type(writefile) == 'function' then
        local OkWrite = pcall(writefile, FileName, DecodeBase64(EncodedData));
        if OkWrite then
            local Written, WrittenName = Resolve(FileName);
            if Written then
                return Written, WrittenName;
            end;
        end;
    end;
    for _, Name in ipairs(Candidates or {}) do
        local Found, FoundName = Resolve(Name);
        if Found then
            return Found, FoundName;
        end;
    end;
    return nil, nil;
end;

Library.InterSemiBoldData = [==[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AH4BhgGZAYgB5gHjAo0AggCXAJkAnwCiAK0AsgC3ALoAxgDIAMoA1gDXAN0A6ADpAOoA7gD2AP8BFgEXARkBGgEeAYoBlwGLAdUClwF8ASUBJwGVASYBmAHyAo4B6gHsAcgB4gHpAo8B6wHTAhICEwKLAQIB8AHFApACEAHtAckChgKFAocBgQAEAAUABgADAAIABwALAA4AFgAXABgAGQAvADAAMQAuA6MATABVAFYAVwBTAFIB0QBUAGwAbQBuAG8AewEiAPQAhwCDAIUAiwCGAIoAjACaAKQApQCmAKMAvgC/AMAAvAEjANgA4QDiAOMA3wDeAdIA4AEDAQQBBQEAARwAmAEbAAgAiAAJAIQACgCJAA8AmwAQAJwAEQCdABIAngAUAKEDogCgABoApwAbAKgAHACpAB0AqgAeAKsAIQCzACIAtAAjALUAJAC2ACsAuQAsALgAMgC9ADMAwQA0AMIANQDDADYAuwOkAMUAQgDHAEQAyQOnAEYAzQBHAM4ASADPA6UAzABJAMsATQDaAE4A2wBPANwAUADZAFgA5ABZAOUAWgDmAFsA5wBfAOsAYADsAGEA7QBjAO8AZADwAGUA8QBmAPIAaQD4AGoA+QOmAPcAcAEBAHEBBgByAQcAcwEIAHQBCQB1AQoAeAEYAHwBHQB9AH8BHwCAASAAgQEhALEDuQO6AZwBmwGdAZ4DuAO7Aa0BrgG0AbUBsQGyAbMBtgHkAeUBnwGhA60BwQHAA6wCmAKJAooBtwG4AbkBuwG8Ab0DqQHGAccDrwF7AYIDrgOxA6sDqgOoAaACVAGHAYkBfwGAAX0BeQHxAaIBowOyA7ADswO0A7wDtQO2A7cCpwK0AqsCtQAAAAAAJwAzAD8ASwBXAGMAbwB7AIcAkwC4APUBLwE7AUcBUwFfAWsBmQGlAbwByAHUAeAB7AH4AgQCEAIcAigCPQJ7AocCkwKfAqsC8AL8AwgDFAMgAzkDRQNmA3QDgAOMA5gDpAOwA7wDyAPTA98D9AQABAwEGAQkBDAEPARIBFQEYAR/BIsEugTGBNUE4QTtBPkFBAVLBXsFhwWTBZ8FqwXyBigGNAZABkwGWAZkBnAGfAaIBpQGygbwBzMHYgduB3oHhgfSB94H6gf2CAIIDgghCC0IOQhfCGsIdwiDCI8ImwinCLMIvwjLCNcI+Ak6CUYJfwmiCa4JugnGCfAJ/AoIChQKZgpyCn4KigqVCqEKrAq4CsQKzwtFC38LiwuXC6MLrgu6C8YL0gveC+kMJAxgDJkMpQyxDL0MyQzVDRANHA0oDWQNbw17DYcNkw2fDasNtw3DDc8N7A4RDjYOWg5+DoYO1A7gDuwO+A8EDysPNw9DD04PWw9nD3MPfw+KD5YPog+uD7wP1A/nD/IP/hAjEC8QPRBIEFQQYBBrEHcQlBCfEKsQtxDCEM4RCxEyET0RehGGEZIRnhHSEd0R6BHzEf8SCxIXEiMSLxI6EkYSgRK9Et0S6RL0Ev8TQRNNE1kTZRNxE30TuRQBFCUUUBRcFGgUdBSYFKQUsBS7FOIU7RT4FS8VOxVHFVMVXxVrFXcVgxWPFbQVwBXMFdgV4xXvFfsWBxYTFh8WKhZJFogWlBbIFvkXBBcQFxwXNBdAF0wXWBeEF9IYJBhjGJEY1RkLGR8ZUBmbGbwZ+BpFGlgatBsCG0EbXBuTG7Ib7xwtHGEcexyDHIsckxybHKMcqxyzHLsc+B0YHSAdKB0wHTgdQR1JHVUdYh1vHXcdfx2/HgAeCB4QHhgeIB4oHjAeOB5AHkkeUh5aHmIeah5yHnoegh6KHpIemh6iHqoesh67HsQezR7WHt8e6B7xHvofAx8MHxUfHh8nHy8fLx8vHy8fjx+hH8AfzB/qH/YgOiBGIFIgliDhISwhTiFwIYIhmyGtIcYiBiJHIski0SLZIuEi6SLxIvkjAiMoI30jjSObI68jviPLI9gj5SPyI/okFyQkJDIkUyR1JH4khySPJJgkoSSqJLMkvCTFJNMk4iTwJPwlCCUUJSElKiU4JUQlUiVeJW4lgiWQJZwlrCW1Jcsl2yXnJfMmACYNJhYmKyY/JksmVyZvJokmpybFJtkm9icKJyInUCdrJ78n7Cf1J/4oBygQKBkoIigrKDQoPShGKE8oWChpKHUojiitKMko8CkgKXkp5CoWKmAqkiqvKtEq8SsQK4ksByxLLH0sryzhLRYtOS1+LaItvy3mLgcuFS5OLnIuoS7TLwYvJi9mL4ovri/NMAcwOjBrMIQwqjDYMOsxBTExMXIxozHCMd8yFDJXMo4yojLzMzgzbzONM6ozvDPOM+Iz9jP/NAg0ETQaNCM0LDQ1ND40RzRQNFk0YjRrNHQ0fTSGNI80mDShNKo0szS8NMU0zjTXNOA06TTyNPs1BDUNNRY1HzUoNTE1OjVDNUw1VTVeNWc1cDV5NYI1izWUNZ01pjW1Nds2CTYcNjQ2XTacNs827TcKN0A3gTezN8Y4FjhbOI84ozi3ONU48TkHORU5ODlQOVk5YjlrOXQ5fTmGOY85mDmhOao5szm8OcU5zjnXOeA56TnyOfs6BDoaOig6MTo6Oks6XDptOtA7XTwTPBs8MDw4PEA8SDxQPF48bDx7PIg8rzyvPK88rzyvPK88rzyvPK88rzyvPK88rzyvPK88rzyvPPk9KT1ZPXI9lT3EPfM+Cz4uPlE+pT75Pyo/Wz+LP7s/wz/LP9M/2z/jP+s/8z/7QANAC0ATQBtAI0A3QFNAgkDgQRNBH0ErQTdBQ0FPQVtBZ0FzQX9Bi0GXQaNBr0G7QcdB00HfQetB90IDQg9CG0InQjNCP0JLQldCY0JvQntCh0KTQp9Cq0K3QsNCz0LbQudC80L/QwtDF0MjQy9DO0NHQ1NDX0PLRDJEPkRKRFZEYkRuRHpEhkSSRJ5EqkS2RMJEzkTaROZE8kT+RQpFFkUiRS5FOkVGRVJFXkVqRXZFgkWORZpFpkWyRb5FykXWReJF7kX6RgZGEkYeRipGNkZCRk5GWkZmRnJGfkaKRpZGokauRrpGxkbSRt5HH0daR2ZHckd+R4pHlkeiR65HukfGR9JH3kfqR/ZIAkgOSBlIJEgwSDtIR0hTSF5IgUiKSJdIzUjZSOVJC0kxSVdJnUmmSbNJv0nLSddJ40nvSftKB0oTSh9KK0o3SkNKT0pbSmZKckp9SolKlUqgSqxKukrFStFK3ErnSvJK/ksJSxVLIEstS0dLU0tfS29LhkvCS8tL7Uv6TAJMCkwWTCJML0xBTE5MVkxeTGpMdkyCTI5MmkymTLJMvkzJTNRM4EzrTPdNA00OTSdNL007TUdNVE1vTXhNk02fTapNtU3BTc1N2U38TmdOgU6bTr1Oxk7OTtdPMk9QT3FPek+1T8FP6FAKUDJQPlBGUE5QYlCeUMRQ21DwUQZRIlFOUW5RkVG9UctR2VHnUgRSJ1JSUnVSnVLIUtVS4lLvUvxTCVMfBUABSAXDACoFwwAqBcMAKgXDACoFwwAqBcMAKgXDACoFwwAqBcMAKgXDACoIFQAqBT4AkAXfAGAF3wBgBd8AYAXfAGAF3wBgBd8AYAW7AJAFuwCQBNUAkATVAJAE1QCQBNUAkATVAJAE1QCQBNUAkATVAJAE1QCQBNUAkAStAJAF9wBgBfcAYAX3AGAF9wBgBfcAYAYMAGAGDABgBgwAYAYMAGAGDABgBekAkAXpAJAGUABLAioAkAIq/68CKv/rAioAkAIq/6QCKv/OAir/+QIq/9ACKgANAioAfgOOAE0DjgBNA44ATQOOAE0DjgBNA44ATQOOAE0DjgBNA44ATQOOAE0ElwBLBJcASwWRAJAFkQCQBH8AkAR/AJAEfwCQBH8AkATJABsHTgCQBgEAkAYBAJAGAQCQBgEAkAYBAJAGAQCQBh0AYAYdAGAGHQBgBh0AYAYdAGAGHQBgBh0AYAYdAGAGHQBgBh0AYAgcAGAFIACQBiMAYAU0AJAFNACQBTQAkAU0AJAFLwBaBS8AWgUvAFoFLwBaBS8AWgUvAFoFOQBLBTkASwU5AEsF1QCPBdUAjwXVAI8F1QCPBdUAjwXVAI8F1QCPBdUAjwXVAI8F1QCPBdUAjwXAACoIFwAqCBcAKgWwAC0FowAqBaMAKgWjACoFowAqBS0AagUtAGoFLQBqBS0AagSJAEoEiQBKBIkASgSJAEoEiQBKBIkASgSJAEoEiQBKBIkASgSJAEoHPgBKBO0AUwTtAFME7QBTBO0AUwTtAFME7QBTBO0AUwTtAFME7QBTBO0AUwTtAIQE7gCEBJgAUwSYAFMEmABTBJgAUwSYAFMEmABTBO0AUwTtAFMF2QBTBKoAUwSqAFMEqgBTBKoAUwSqAFMEqgBTBKoAUwSqAFMEqgBTBKoAUwMCANEDCgATArEAhALNABMCdgCEApYAhATwAFME8ABTBPAAUwTwAFME8ABTBNQAhATU//YE1P+RAgoAbgIKAIQCCv+fAgr/vQIK/9oCCgCEAgr/lAIK/+gCCv+/Agr/+QIL/9EEFQBuAgv/0QIL/5QEfwCEBH8AhAIKAIQCCv/qA0wAhAIKAIQCCgAzAvYAhAJQAIQCkAATA5IAhAJQAIQCUABwAuMAhAclAIQE0wCEBNMAhATTAIQE0wCEBNMAhATTAIQEzQBTBM0AUwTNAFMEzQBLBM0AUwTNAFMEzQBTBM0AUwTNAFMEzQBTB9gAUwTtAIQE7QBTAxoAhAMaAIQDGgA0AxoAQwRRAFIEUQBSBFEAUgRRAFIEUQBSBFEAUgUYAJAFIgCQAtIAEwLSABMC0gATA1oAEwLSABMCngCEAp4AhAMmAIQCngCEBNQAhATUAIQE1ACEBNsAhATUAIQE1ACEBNQAhATUAIQE1ACEBNQAhATUAIQE1ACEBNMAhATTAIQE0wCEBNMAhATTAIQE0wCEBNMAhATTAIQE0wCEBNMAhATTAIQEnQAiBqQAJgakACYEegArBJ8AIgSfACIEnwAiBJ8AIgRsAHQEbAB0BGwAdARsAHQFNgCJBLMAUwUvAFoEmABTBHYAGAT8AF0FPQBgA08AUgTrAHQFDABlBUoAYATdAGAFDwBgBIsASwUPAGAFDwBgBT0AYANAAG8FDABlBUoAYATOAGAEzgBgBSwAaQUsAMMFLACUBSwAbgUsAE4FLACEBSwAbwUsAJsFLABvBSwAbwUsAGkFLADDBSwAZAUsAE4FLACPBSwAjwImAE8CJgB2AiYAdgImAHYCJgBPAyAA0AMgAF8DIAA2AyAAXwMgAPkDIABfAyAA0AMgAF8DIAA2AyAAXwMgAPkDIABfBSwBRgUsAUYFLAClBSwApQUsAKUFLAClBSwAtAUsALQFLACfBSwAnAUsAKkFLAClBSwAhQUsAIIFLAD9BSwApQUsAKUFLAClBSwApQUsALQFLAC0BSwAnwUsAJwFLACpBSwApQUsAIUFLACCBSwAqQImAAACJgAAAiYAAAVAAFMDnABLAmwAlQTXAJUCbQCVBskAlQRdAEwIugBMBskATARdAGAETQBMBE0AYALkAK0C5ABGAuQAuALkALgC5ABlAuQAZQOUAIgDlABlB/0AYALkAK0C5ABGAuQAuALkAGUDlACIA5QAZQf9AGAFGgAUBfIAfAL7ABwC0QDwAnoAyAL7ABwDrQCIBAAAAAUsAE0IAAAACAAAAAPwALgD8ADfA/ABFwTHAIwExwCbA60AiAQAAAAFLABNCAAAAAPwALgD8ADfA/ABFwTHAIwExwCbAjYAkAI2AJACgADCBA4AwgPeAJAD0wCQA6oAZgIMAGYCNgBIA9MASAICAGoEAQBqBgAAagf/AGoCAgBqBAEAagYAAGoCZwBqAmcAlAc1AJQEzgCUAmcAlAJnAJQCeQBqAmcAlAM9AFYDPQBEBP0AVgT9AEQFVgCkBVYA0QVWALoFVgC6BVYAyQVWAMkFVgC1BVYAsgVWAL4FVgC6BVYAmgVWAJgFVgCkBVYA0QVWALoFVgC6BVYAyQVWAMkFVgC1BVYAsgVWAL4FVgC6BVYAmgVWAJgFVgDYA8EAAARiAIsEYgCLA84ARARFAIsFQwC1BUIAWwdEAKIDngByA6QAOgPZAEEBqQBHA4EATwS/AFEEvwCQBH4AYAetAFQDPQBEA4AAbANHAE4DgABOA1MATgJHACcDggBOA4EAbAGpAGgBqf/4Az4AbAGpAGwFAQBsA4EAbANpAE4DgABsA4AATgJbAGwDKABQAhwAJwOBAGwDZAAvBKoAKQNFADMDaQAvAzcAawPDAFYDwwBWAnwAXgJvAGEDhgBeA5oAXAOcAFwDtwBcA7cAXAOTAG8DnABWA3IAVgM/AEsDpABWA5wAVgNyAFYCLQCDAi0ARQItAI0CLQBdA5gAiwOYAJIDPQBEA4AAbANHAE4DgABOA1MATgJHACcDggBOA4EAbAGpAGgBqf/4Az4AbAGpAGwFAQBsA4EAbANpAE4DgABsA4AATgJbAGwDKABQAhwAJwOBAGwDZAAvBKoAKQNFADMDaQAvAzcAawPDAFYDwwBWAnwAXgJvAGEDhgBeA5oAXAOcAFwDtwBcA7cAXAOTAG8DnABWA3IAVgM/AEsDpABWA5wAVgNyAFYCLQCDAi0ARQItAI0CLQBdA5gAiwOYAJIBkf5mAygARAMsAEMCHABIAg0ASwLyAE0DEABQAxQAUAMqAEwDKgBMAwYAYQMSAEQC3QBEAr8AOwMRAEQDEgBEAt0ARAMhAHQDIgB7Ad0AbgHdADIB3wByAeUAUAHoAGQB5gB/AygARAMsAEMCHABIAg0ASwLyAE0DEABQAxQAUAMqAEwDKgBMAwYAYQMSAEQC3QBEAr8AOwMRAEQDEgBEAt0ARAMhAHQDIgB7Ad0AbgHdADIB3wByAeUAUAHoAGQB5gB/BtUASAaJAEgHKQBQB9wAuQrGALkNsAC5Aq0AlQQdAJYCrQCJBNMBAwOEAKUCnADNAAAAQwAAAJUAAACJAAAApQAAALYB+AAAAfgAAAFHAAACRwAABH0AAAjtAAAEAAAACAAAAAKsAAACAAAAAVQAAAUsAAACZwAAAUcAAACeAAAAAAAACL0AkAeWAMQKrgDEFWgAxAquAMQHlgD6Cq4A+hVoAPoHlgD6Cq4A+gquAMQN9ADECq4AxA30AMQHAgDEBwIAxAeWAMQKrgDEFWgAxAquAMQHlgD6Cq4A+hVoAPoHlgD6Cq4A+gquAMQN9ADECq4AxA30AMQHBADJCFAAtAhQALQLHgAYCwwAQAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAX3AGAGDABgBZEAkAR/AJAGAQCQBTQAkAUvAFoEfwCEAgoAcQJQAIQE0wCEAxoAcgRRAFIC0gATAp4AhAAAAH8CZwCBAmcAgQJnAIIEPQCFBD0AhQJfAIUCXwCFAl8AhQQ9AIUCXwCFBD0AhQXDACoF3wBgBNUAkATVAJAF9wBgAir/xQIqAJAGHQBgBdUAjwWjACoFLQBqBgwAYAOOAE0DjgBNBIkASgSYAFMEqgBTBKoAUwTwAFMCCgB/Agr/tQIK//kCC//RA08AhATNAFME1ACEBJ8AIgRsAHQE7QBTA5IAhATTAIQCZwChAmcAoQJnAKECZwChBzUAoQJUAJcEXQBMAmcAoQJnAKECZwChAiYAgAImAIACJgCAAiYAgAImAIAAAAEZAAAAiwTTARkCZwChBfcAYAYMAGAFkQCQBH8AkAYBAJAFNACQBS8AWgR/AIQCCgCEAlAAhATTAIQDGgCEBFEAUgLSABMCngCEAAAAhgIaAHoD/QB6A/0AegP9AHoCGgB6AhoAegIaAHoD/QB6Bf4AFAX+ABQGwgCQBIkAkwU5AEsEeQCEBfQAlAQWAGkDtABMBqkAOAJnAJQCZwCUBA0AMgX3AJACeQCUBqkAOARFAIsGpQAwBHcA8AXxAHkGqQA4BTsArQQ8APADVQBnA1UAZwOzAAUGJABsAAABAwAAAHkAAABMAAAATAAAAGEAAABSAAAAzQAAAEoAAABSAgwApgToAAQEzABLAm0AlQIaAD0DVgA/Ah4ASgJcAEcCdf9oA74AgQO4ADIDgwAyAjUAAAMsAAACPgCeAAEAAAAKAXADagACREZMVAEUbGF0bgAOAQoAA0NBVCAAtk1PTCAAZlJPTSAAFgAA//8AJQAAAAEAAgADAAQABQAGAAcACAAJAAoACwAMAA0ADgAPABAAEQASABUAFgAXABgAGQAaABsAHAAdAB4AHwAgACEAIgAjACQAJQAmAAD//wAlAAAAAQACAAMABAAFAAYABwAIAAkACgALAAwADQAOAA8AEAARABIAFAAWABcAGAAZABoAGwAcAB0AHgAfACAAIQAiACMAJAAlACYAAP//ACUAAAABAAIAAwAEAAUABgAHAAgACQAKAAsADAANAA4ADwAQABEAEgATABYAFwAYABkAGgAbABwAHQAeAB8AIAAhACIAIwAkACUAJgAEAAAAAP//ACQAAAABAAIAAwAEAAUABgAHAAgACQAKAAsADAANAA4ADwAQABEAEgAWABcAGAAZABoAGwAcAB0AHgAfACAAIQAiACMAJAAlACYAJ2FhbHQB8mNhbHQB5mNhc2UB4GN2MDEB2mN2MDIB1GN2MDMBzmN2MDQByGN2MDUBwmN2MDYBvGN2MDcBtmN2MDgBsGN2MDkBqmN2MTABpGN2MTEBnmN2MTIBmGN2MTMBkmRsaWcBimRub20BhGZyYWMBZmxvY2wBYGxvY2wBWmxvY2wBVG51bXIBTm9yZG4BRnBudW0BQHNhbHQBOnNpbmYBNHNzMDEBLnNzMDIBKHNzMDMBInNzMDQBHHNzMDUBFnNzMDYBEHNzMDcBCnNzMDgBBHN1YnMA/nN1cHMA+HRudW0A8nplcm8A7AAAAAEANQAAAAEANAAAAAEAMgAAAAEAMQAAAAEAQQAAAAEAQAAAAAEAPwAAAAEAPgAAAAEAPQAAAAEAPAAAAAEAOwAAAAEAOgAAAAEABwAAAAEAOQAAAAEAMwAAAAIANgA4AAAAAQAIAAAAAQACAAAAAQADAAAAAQAEAAAADQAKAAwADgAQABIAFAAWABgAGgAcAB4AIAAiAAAAAQAJAAAAAgAsADAAAAABAE4AAAABAE0AAAABAEwAAAABAEsAAAABAEoAAAABAEkAAAABAEgAAAABAEcAAAABAEYAAAABAEUAAAABAEQAAAABAEMAAAABAEIAAAABACQAAAAEACUAJgApACoAAAACAAAAAQBPNUAxGDEAMQAwvjCeMH4vxC9qLxos7CzeLL4skCxQLJAsMiyQLBIskCvwLJArzCyQK6YskCt+LJArVCyQKygskCroLxoqxiq4KhIY0BhaGEAYHhaEDfwNVgyeDHgMZgxYDA4vxAusCxIKNgoECbwJmgl4B/YHZAb+BnwGNgUYA/YC4AKyAoACTgIcAeoB0gGWAYIBTgEcAPIAvgC2AKAAAQAAAAEACAACDCgABAD7APwA/QD+AAEAAAABC6oAAQAAAAEACAACABwACwCNAI4AjwCQAJEAkgCTAJQAlQCWA3QAAgACAIIAiwAAA2YDZgAKAAEAAAABAAgAAgASAAYAJQAmACcAKAApA2MAAQAGACAAIQAiACMAJANcAAEAAAABAAgAAgAWAAgBNAFEAhQCRAJbAnMC7gMpAAEACAErATsCEwJDAloCcgLlAyAAAQAAAAEACAACABwACwA3ADgAOQA6ADsAPAA9AD4APwBAA2QAAgACAC0ANgAAA10DXQAKAAEAAAABAAgAAQAGAAEAAQABAPQAAQAAAAEACAACAB4ADAELAQ8BFQEQAQwBDgESAQ0BFAERARMDdgACAAMA/wEBAAABAwEKAAMDcQNxAAsAAQAAAAEACAABAAYABgACAAEAygDPAAAAAQAAAAEACAACABYACAE3AUcCHQJNAmQCfALxAywAAQAIATEBQQIcAkwCYwJ7AusDJgABAAAAAQAIAAIAFgAIATYBRgIZAkkCYAJ4AvADKwABAAgBLgE+AhgCSAJfAncC6AMjAAEAAAABAAgAAgAWAAgBNQFFAhYCRgJdAnUC7wMqAAEACAEsATwCFQJFAlwCdALmAyEAAQAAAAEACAACABYACAEzAUMCEQJBAlgCcALtAygAAQAIASkBOQIQAkACVwJvAuMDHgABAAAAAQAIAAIAFgAIA54DnwOcA50DmwOaA6ADoQACAAIBrQGuAAABsQG2AAIAAQAAAAEACAACAIgAQQNYA1kDWgNbA1wDigNjA4sDXQNeA2QDZQOMA40DjgNfA48DkANgA2EDYgNmA3QDZwNoA2kDagNrA2wDbQNuA5EDbwOSA3UDkwOUA3ADlQOWA5cDmANxA3YDcgNzA4IDgQODA4UDhAN8A30DeAN3A3sDeQOAA3oDfgJsAoQDiAOJA38AAQBBAAIAEQAZABwAIwAkACgAKQAuADYAOABAAEQARwBOAFIAYABnAG8AfQCAAIYAkQCdAKMAqQC1ALoAvADDAMYAyQDMAM4A0gDUANsA3gDsAPMA+gD+AQABDwEbASABSAFJAUoBSwFMAXoBfgG+Ab8BwAHCAcMBxAHFAmoCggKOA60DsAABAAAAAQAIAAIAjgBEAwIDAwMEAwUDBgMHAwgDCQMKAwsDDAMNAw4DDwMQAxEDEgMTAxQDFQMWAxcDGAMZAxoDGwMcAx0DHgMfAyADIQMiAyMDJAMlAyYDJwMoAykDKgMrAywDLQMuAy8DMAMwAzEDMgMzAzQDNgM3AzEDMgMzAzQDNgM3AzUDOgM7AzgDOQM6AzsDPAABAEQAAQAMAA0AEwAVAB8AIAAlACoALQBBAEMARQBKAEsAUQBcAF0AXgBiAGgAawB2AHcAeQB6AH4BKAEpASoBKwEsAS0BLgEvATABMQEyATMBNAE1ATYBNwF6AX4BlAGaAaQBygHLAc4B0AHRAdIB1gHXAdoB3AHdAd4CVAKnAqsCtAK1ArYCugLDAAEAAAABAAgAAgCMAEMCyALJAsoCywLMAs0CzgLPAtAC0QLSAtMC1ALVAtYC1wLYAtkC2gLbAtwC3QLeAt8C4ALhAuIC4wLkAuUC5gLnAugC6QLqAusC7ALtAu4C7wLwAvEC8gLzAvQC9QL1AvYC9wL4AvkC+wL8AvYC9wL4AvkC+wL8AvoC/wMAAv0C/gL/AwADAQABAEMAAQAMAA0AEwAVAB8AIAAqAC0AQQBDAEUASgBLAFEAXABdAF4AYgBoAGsAdgB3AHkAegB+ASgBKQEqASsBLAEtAS4BLwEwATEBMgEzATQBNQE2ATcBegF+AZQBmgGkAcoBywHOAdAB0QHSAdYB1wHaAdwB3QHeAlQCpwKrArQCtQK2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AAMBpQGkArcAAwGlAZ0CtwADAaUBmwK3AAMBpQGaArcAAwGkAacCtwADAaQBpQK3AAMBpAGkArcAAwGkAZ0CtwADAaQBmwK3AAMBpAGaArcAAwGdAacCtwADAZ0BpQK3AAMBnQGkArcAAwGdAZ0CtwADAZ0BmwK3AAMBnQGaArcAAwGbAacCtwADAZsBpQK3AAMBmwGkArcAAwGbAZ0CtwADAZsBmwK3AAMBmwGaArcAAwGaAacCtwADAZoBpQK3AAMBmgGkArcAAwGaAZ0CtwADAZoBmwK3AAMBmgGaArgABAGnAacBpwK4AAQBpwGnAaUCuAAEAacBpwGkArgABAGnAacBnQK4AAQBpwGnAZsCuAAEAacBpwGaArgABAGnAaUBpwK4AAQBpwGlAaUCuAAEAacBpQGkArgABAGnAaUBnQK4AAQBpwGlAZsCuAAEAacBpQGaArgABAGnAaQBpwK4AAQBpwGkAaUCuAAEAacBpAGkArgABAGnAaQBnQK4AAQBpwGkAZsCuAAEAacBpAGaArgABAGnAZ0BpwK4AAQBpwGdAaUCuAAEAacBnQGkArgABAGnAZ0BnQK4AAQBpwGdAZsCuAAEAacBnQGaArgABAGnAZsBpwK4AAQBpwGbAaUCuAAEAacBmwGkArgABAGnAZsBnQK4AAQBpwGbAZsCuAAEAacBmwGaArgABAGnAZoBpwK4AAQBpwGaAaUCuAAEAacBmgGkArgABAGnAZoBnQK4AAQBpwGaAZsCuAAEAacBmgGaArgABAGlAacBpwK4AAQBpQGnAaUCuAAEAaUBpwGkArgABAGlAacBnQK4AAQBpQGnAZsCuAAEAaUBpwGaArgABAGlAaUBpwK4AAQBpQGlAaUCuAAEAaUBpQGkArgABAGlAaUBnQK4AAQBpQGlAZsCuAAEAaUBpQGaArgABAGlAaQBpwK4AAQBpQGkAaUCuAAEAaUBpAGkArgABAGlAaQBnQK4AAQBpQGkAZsCuAAEAaUBpAGaArgABAGlAZ0BpwK4AAQBpQGdAaUCuAAEAaUBnQGkArgABAGlAZ0BnQK4AAQBpQGdAZsCuAAEAaUBnQGaArgABAGlAZsBpwK4AAQBpQGbAaUCuAAEAaUBmwGkArgABAGlAZsBnQK4AAQBpQGbAZsCuAAEAaUBmwGaArgABAGlAZoBpwK4AAQBpQGaAaUCuAAEAaUBmgGkArgABAGlAZoBnQK4AAQBpQGaAZsCuAAEAaUBmgGaArgABAGkAacBpwK4AAQBpAGnAaUCuAAEAaQBpwGkArgABAGkAacBnQK4AAQBpAGnAZsCuAAEAaQBpwGaArgABAGkAaUBpwK4AAQBpAGlAaUCuAAEAaQBpQGkArgABAGkAaUBnQK4AAQBpAGlAZsCuAAEAaQBpQGaArgABAGkAaQBpwK4AAQBpAGkAaUCuAAEAaQBpAGkArgABAGkAaQBnQK4AAQBpAGkAZsCuAAEAaQBpAGaArgABAGkAZ0BpwK4AAQBpAGdAaUCuAAEAaQBnQGkArgABAGkAZ0BnQK4AAQBpAGdAZsCuAAEAaQBnQGaArgABAGkAZsBpwK4AAQBpAGbAaUCuAAEAaQBmwGkArgABAGkAZsBnQK4AAQBpAGbAZsCuAAEAaQBmwGaArgABAGkAZoBpwK4AAQBpAGaAaUCuAAEAaQBmgGkArgABAGkAZoBnQK4AAQBpAGaAZsCuAAEAaQBmgGaArgABAGdAacBpwK4AAQBnQGnAaUCuAAEAZ0BpwGkArgABAGdAacBnQK4AAQBnQGnAZsCuAAEAZ0BpwGaArgABAGdAaUBpwK4AAQBnQGlAaUCuAAEAZ0BpQGkArgABAGdAaUBnQK4AAQBnQGlAZsCuAAEAZ0BpQGaArgABAGdAaQBpwK4AAQBnQGkAaUCuAAEAZ0BpAGkArgABAGdAaQBnQK4AAQBnQGkAZsCuAAEAZ0BpAGaArgABAGdAZ0BpwK4AAQBnQGdAaUCuAAEAZ0BnQGkArgABAGdAZ0BnQK4AAQBnQGdAZsCuAAEAZ0BnQGaArgABAGdAZsBpwK4AAQBnQGbAaUCuAAEAZ0BmwGkArgABAGdAZsBnQK4AAQBnQGbAZsCuAAEAZ0BmwGaArgABAGdAZoBpwK4AAQBnQGaAaUCuAAEAZ0BmgGkArgABAGdAZoBnQK4AAQBnQGaAZsCuAAEAZ0BmgGaArgABAGbAacBpwK4AAQBmwGnAaUCuAAEAZsBpwGkArgABAGbAacBnQK4AAQBmwGnAZsCuAAEAZsBpwGaArgABAGbAaUBpwK4AAQBmwGlAaUCuAAEAZsBpQGkArgABAGbAaUBnQK4AAQBmwGlAZsCuAAEAZsBpQGaArgABAGbAaQBpwK4AAQBmwGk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AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/sAAAAAAAAP+mAAD/rwAAAAD/uwAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/MgAAAAAAAAAAAAAAAAAAAAAAAP/1AAAAAAAAAAAAAAAA/7EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/68AAAAAAAAAAAAAAAAAAAAAAAAAAP80AAD/UgAAAAAAAP+sAAAAAAAAAAAAAAAAAAAAAP+AAAAAAAAAAAAAAP+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/zsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8n/yQAAAAAAAAAAAAAAAAAAAAAAAAAAAAkAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/T/9D/gAAAAAD/5wAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAP/sAAAAAP/NAAAAAAAA/4IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/6P7pAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+jAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABMAAAAAAAAAAAAAAAAAAAAAAAAAAP/xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9sAAAAAAAAAAAAAAAAAAAAAAAAAAP+uAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/rAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/64AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/WAAD/mAAAAAAAAAAA/+YAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/HAAD/mAAAAAD/owAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9AAAAAAAAAAAAAAACMAAAAAAAD/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/bAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/qAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAAAA/7gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/6b/uAAAAAAAAP/1AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//MAAAAAAAD/6wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/1AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/8wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/UgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/rwAAAAAAAAAAAAAAAAAA/6MAAAAA/4AAAAAA/7sAAAAAAAAAAAAAAAD/mAAAAAAAAAAAAAAAAAAAAAD/mAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAD/gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/yUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/3QAAAAAAAAAAAAAAAP/eAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAANwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9QAAAAAAAAAAAAAAAP/GAAAAAAAAAAAAAAAAAAAAAP+bAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/94AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/JAAAAAAAAAAD/5AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/M/9f/owAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/rwAAAAAAAP/vAAAAAP/yAAAAAAAA/5gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD//gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD//gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACEAAAAAAAAAAP8jAAD+3gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+MAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/3wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABwAAAAAAAAAAAAAAAAAAAAAAAAAAD/swAAAAAAAAAAAAAAAAAAAAAAAAAdAAD/rwAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/rgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/TAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP8zAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+vAAAAAAAAAAAAAAAAAAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/rwAAAAAAAAAA/+YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/VAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+uAAD/owAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/xAAAAAAAAAAAAAAAAP+vAAD+3gAAAAAAAP/oAAAAAAAAAAAAAAAAAAAAAAAAAAD/mAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD//QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAP8AAAD+3gAAAAAAAP+YAAgAAAAAAAAAAP/gAAAAAP+JAAD/iQAA/4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/94AAAAAAAD/mAAA/+MAAAAAAAAAAAAAAAAAKAAAAAAAAAAA/34AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+mAAAAAAAA/+4AAAAA/78AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/7QAAAAAAAAAAAAD/8AAAAAAAAAAAAAAAAAAWAAAAAP/aAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/pgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+XAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/tAAAAAAAAAAAAAAAAAAAAGgAAAAAAAP+wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/RAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/6wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8YAAAAAAAAAAP/eAAAAAAAAAAAAAAAA/5cAAAAAAAAAAAAAAAAAAAAAAAD/rQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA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AAAAAAAAAAAAAAAA/+8AAAAAAAAAAP+jAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAP/4AAAAAP9z/2UAAAAAAAAAAP+tAAAAAAAAAAAAAAAAAAD/oP/SAAAAAP+4AAAAAAAAAAAAAAAA/6MAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/mAAAAAAAAAAA/68AAAAA/zv/owAAAAAAAAAA/5gAAAAAAAAAAAAAAAAAAP91/7sAAAAA/4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/rAAAAAAAAAAAAAP/+AAAAAP/uAAAAAAAAAAD/5AAAAAD//gAAAAAAAAAAAAAAAAAAAAAAAABdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/5cAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/kQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/2gAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/hAAD//wAAAAD/8wAAAAAAAAAAAAD/yP/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9oAAAAAAAAAAABd//8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/aAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/68AAP+uAAAAAAAA/7sAAP+vAAAAAAAAAAD/TQAQ/7v/5AAAAAAAAAAA/7sAAAAAAAAAAAAAAAD/gAAAAK7/rgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+vAAAAAAAAAAAAAAAAAAAAAAAAAAD/mAAAAAAAAAAAAAD/4gAAAAAAAAAAAAAAAP/kAAAAAAAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7AAAAAAAAAAAAAA/70AAAAA/qz/XAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEv7jAAAAAAAA/zoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/SAAAAAAAAAAAAAAAAAAAACgAAAAAAAP+M/5IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/0gAAAAAAAAAAAAAAAAAA/6MAAAAA/5gAAAAAAAAAAAAAAAAABgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8YAAP+aAAAAAP+MAAAAAAAAAAAAAAAA/8H/rQAA/5j/5AAAAAAAAAAA/6MAAAAAAAAAAAAAAAAAAAAAAAD/mgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/GAAAAAAAAAAAAAP+1AAD/rwAAAAD/rwAAAAAAAAAAAAD/8gAA/9QAAAAAAAAAAP/k/9QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARgAAAAAAWQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/PAAAAAAAAAAAACAAAAAAAAAAAAAAAAAAAAAD/6AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/GAAD/0gAAAAAAAP91AAAAAP9V/0L/awAAAAAAAAAAAAAAAAAA/7sAAAAAAAD/aAAAAAAAAP/OAAD/xgAAAAAAAAAAAAAAAP9u/0YAAP87AAD/UgAA/vUAAAAA/zv/6QAAAAAAAAAAAAD/gAAAAAAAAP9Y/6P/W/9tAAAAAAAA/2gAAAAAAAD+xgAA/9IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAAAAAAAAAAAA/6P/uwAAAAAAAAAA/6MAAAAAAAAAAAAAAAAAAP+vAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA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AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+mAAAAAAAAAAAAAAAAAAAAAP+R/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/3gAA/7EAHf/IAAAAAP/O/3UAAP/x/1T/SAAAAAUAAP/rAAAAAAAAAAAAAAAAAAAAAP9YAAAAAP91/3IAAAAAAAAAAAAAAAAAAP/wAAAAAAAA/2kAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKgAAAAAAAAAAAFkAAAAAAAAAAABJAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAP+YAAAAAP8j/zsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/RgAAAAAAAP+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/yf/X//3/RgAA/9r/uwAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAP/9/68AAAAA/wz/dQAAAAAAAAAAAAAAAAAA/8kAAAAAAAAAAAAAAAAAAAAA/7YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/XAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAP/1AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//kAAAAAAAAAAAAAAAAAAAAAAAD/3AAAAAAAAAAAAAAAAAAAAAAAAP/9//EAAAAA/90AAAAAAAD/xQAAAAAAAP/NAAAAAAAAAAD/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/xQAAAAAAAAAlAAAAAAAAAAD/xf/A/8AAAAAAAAAAAP/d/8AAAAAAAAAAAP/fAAD/3wAAAAAAAAAAAAAAAP/FAAAAAAAAAAAAAAAAAAAAAAAA/+wAAAAA/8UAAAAAAAAAAAAAAAAAAAAA/+sAAAAAAAAAAAAAAAD/gP/K/4z+6AAW/4z/rwAAABcAAP9tAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/SAAAAAP9eAAAAAAAAAAAAAAAA/+oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP6vAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7EAAAAAAAAAAAAA/7AAAP+p/7wAAAAAAAAAAP+aAAAAAAAAAAAAAAAAAAD/sQAAAAAAAP/aAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAD/aQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/aQAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+sAAAAAP87AAAAAAAAAAAAAAAA/9QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP7SAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/78AAAAA/y0ACf/8AAAAAAAGAAD/3wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGAAAABgAAAAAAAAAAAAAAAAAAAAAACQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/wAAAABMAAAAA/9oAAAAA/yj/TAAAAAAAAAAA/8YAAAAAAAAAAAAA/9oAAP+C/9IAAP/h/5cAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/6P9JAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP87AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAT//EAEwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAP9pAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP9pAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/UAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+B/4kAAAAA/7b/if+JAAD/jgAA/4kAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/iQAAAAD/jQAA/5AAAAAAAAAAAAAAAAAAAAAA/7UAAAAAAAAAAAAAAAD/gQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/4kAAAAAAAAAAP+2AAAAAAAAAAD/iQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//IAIwAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAP+1AAAAAAAAAAAAAAAAAAD/0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAANAAAADQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8AAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD//v/zAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAP+A/5gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAAAA/7sAAAAA/0b+9QAAAAAAAAAA/68AAAAAAAAAAP+7AAAAAP+A/7sAAP+7/4wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAtAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/3UAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/JQAAAAAAAP9HAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/iAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8AAAAAAAAAAAAAAAAAAQAAAAAAAAAA/8YAAP/1/28AAP/pAAAAAAAAAAD/6f/vAAAAAAAAAAAAAP/yAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/28AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/hP/kAAD+/AAAAAAAAAAAAAAAAP9tAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+cAAAAAAAAAAAAAAAUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/zAAAABQAAAAAADYAAP/9AAAAAAAAAAAAFgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/cAAAAAP9K/2QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/mAAAAAAAAP+YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD8AAAA2AAAAAAAAAAAAAAAAAAAAAAAAAAAAUQAAAFAAAAAAAAAAPwAAAAAAAAAAAAAANgAAAAAAAAAAAAAAWgAAAAAAKgAAAAAAAAAAAAAARQAAAFQAAABFAAAAdAAKAOkAVAAAAAAAAAAA/8wAAAAAAAAAAAAAAAAAXQAiAAAAAAAAAAAAAAA2AAAAAABZAAAAAAAAAAAAAAAAAAAAAABdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/rAAAAAAAAAAAAAP/+AAAAAP/uAAAAAAAAAAD/5AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAhAAAAAAAA/0YARQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/xgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/MAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/TAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+uAAAAAAAA/+EAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAA/8kAAAAGAAQAAP/mAAAAAAAAAAD/zgAaAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8QAAAAAAAD/uQAAAAAAAAAAAAAABwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/4z/mAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+eAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+j//QAA/1wAAP/oAAAAAAAAAAAAAAAA//wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/zsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/iAAAAAAAAAAAAAAARAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/RAAAAAAAAAAAAAAAUAAAAAAAAAAAAAAAAAAAAAAAYAAAACwAKAAAAAAAAAAAAAAAAABgADAASAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/5j/mAAA/yMAAP+jAAAAAAAAAAD/pQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALoAAAAAAAAAAAAA/zsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+9AAAAAAAAAAAAAAAAAAD/vQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/zAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+zAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/5cAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACgAAAAAAAAAKAAAAAAAAAAAAAAAA/4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/4AAAAAAAAAAAAAAAPAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9AAAAAAAAP/pAAAAAAAAAAAAAAAdAAAAAAAAAAAAAAAAAAAAAP/ZAAAAAAAKAAD/9QAAAAAAAAAA/9QAGgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/84AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/6wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/jAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/iAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9MAAAAVAAAAAAAAAAAAAAAAAAAAAAAAABUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgBBAAEAJQAAACoANwAlAEEAnwAzAKEAqwCSAK0ArwCdALEAwwCgAMUA0QCzANMA2ADAANoBCwDGARYBIQD4ASMBJQEEASgBKQEHASsBLAEJAS8BMgELATQBNwEPAVMBUwETAVUBVQEUAVcBVwEVAVoBWgEWAWoBdAEXAX4BfgEiAYEBhgEjAYgBiAEpAYoBjQEqAY8BjwEuAZEBkQEvAZYBlwEwAZkBmgEyAZ8BpAE0AagBqAE6Aa0BtAE7AbkBuQFDAb4BwAFEAcIBwgFHAcQByQFIAcwB1QFOAdgB4QFYAeQB8QFiAfUB+gFwAfwB/wF2AgICDQF6AhACEQGGAhoCGgGIAh4CHgGJAiACIAGKAiICSAGLAksCTwGyAlICUwG3AnoCegG5AqcCqgG6ArYCuQG+Az0DPQHCAz8DSwHDA00DUwHQA1YDYgHXA2YDdAHkA3cDewHzA30DfwH4A4oDigH7A4wDmAH8A5oDoQIJA6MDowIRA6YDpwISA7ADsAIUA8kDyQIVAAIA9AABAAsABQAMAAwAAQANABIABAATAB8AAQAgACUABAAqAC0AAQAuAC4AFQAvADAAAQAxADQAFQA1ADcAAQBBAEIAJgBDAFAAAQBRAFsABABcAFwAAQBdAF0ABABeAGEAAQBiAGcAEgBoAGoADgBrAHUACQB2AHYAGwB3AHgAHwB5AHkAEwB6AH0ADQB+AIEAGACCAIwABwCNAJYAAgCXAJgAAQCZAKsAAgCtAK0AJwCuAK4AAQCvAK8AJwCwALEAAQCyALYAAgC3ALkAAQC6ALsAEAC8AL0AIAC+AMAAEADBAMIAIADDAMMAEADFAMUAEADGAMcAGgDIANAAAQDRANEABgDSANUAAQDWANwAAwDdAOcAAgDoAOgAAwDpAOkAAgDqAO0AAwDuAPMADAD0APUAAQD2APoABgD7AP4AAQD/AQEACAECAQIATwEDAQoACAELAQsAAwEWARYACgEXARgAHgEZARkAHAEaAR0ACgEeASEAGQEiASIAAQEjASMAAgEkASQARgElASUALgEoASgANAEpASkAPgErASsAQQEsASwANgEuAS4ANAEvAS8AUQEwATAARwEyATIANAEzATMAPgE0ATQAQQE1ATUANgE2ATYAUwE3ATcAPQFUAVQAIwFWAVYAIwFYAVgAIwFaAVoADwFqAW0AEQFuAW4ADwFvAW8AFwFwAXAADwFxAXIAEQFzAXMADwF0AXQAFwF5AXkASgF+AX4AMwGBAYEAOwGCAYIAMwGDAYMAOwGEAYQAMAGFAYUAMQGGAYYAMAGIAYgAMQGKAYoAMAGLAYsAMQGMAYwAIQGOAY4AIwGQAZAAIwGSAZIAIwGWAZYAVAGXAZcAFAGZAZkARAGaAZoADwGfAaIAFwGjAaMARQGkAaQADwGoAagAFwGtAa0ALQGuAa4AKAGvAbAAKQGxAbEALQGyAbIAKAGzAbQAJQG5AbkAKAG+AcAAIgHCAcQAHQHFAcUADwHGAcYAOQHHAccAOgHIAcgAOQHJAckAOgHMAc8AEQHQAdAADwHRAdEAFwHSAdIADwHTAdQAEQHVAdUADwHYAdsAEQHcAdwADwHdAd0AFwHeAd4ADwHfAeAAEQHhAeIADwHkAeUAMgHmAecALwHoAegAFwHpAekAPwHqAeoAIQHrAesALwHsAe8AKwHwAfAAPQHxAfEAFAH1AfUAKgH2AfgAJAH5AfkASwH6AfoAJAH7AfsAKgH8AfwATQH9Af0ATgH+Af8AKgIAAgEALAICAgIAJAIDAgMALAIEAgQAJAIFAgUALAIGAgYAUAIHAgcAVQIJAgkAQgIKAgoAVgILAgsAVwIMAgwAQgIVAhYAOAIfAh8ANQIhAiEANQIiAiIAPAIjAiMASQIlAj0ACwI+AkMAFgJFAkYANwJIAkgAFgJKAkoAUgJLAk8AFgJSAlMAFgJUAlQATAJ6AnoASAKmAqYAFAKrAq0ADwKuAq8AEQM9Az0ABAM/A0IAAQNDA0MAEgNEA0YAAQNHA0gAAwNJA0kADANKA0oABgNLA0sAAQNNA00AIgNOA08AHQNQA1AALQNRA1EAKANSA1IALQNTA1MAKANWA1cAJQNYA1gABQNZA1kABANaA1sAAQNcA1wABANdA10AFQNeA14AAQNfA18ABANgA2AACQNhA2EADQNiA2IAGANmA2YABwNnA2oAAgNrA2sAEANsA2wAIANtA20AEANuA24AGgNvA28AAQNwA3AAAgNxA3EACANyA3IACgNzA3MAGQN0A3QAAgN1A3UAAQN3A3gAIgN5A3oAHQN7A3sAIgN9A30AMwN+A34ADwN/A4AAHQOKA4oABAOMA48AAQOQA5AAEgORA5MAAQOUA5UAAwOWA5YADAOXA5cABgOYA5gAAQOaA5sAJQOdA50AQAOfA58AQAOjA6MAQwOmA6YADgOnA6cAAwOwA7AAHQPJA8kAFAACAPgAAQAKAAUACwALAAcADAAMABMADQASABsAEwAUAAQAFQAeAAcAHwAfAC8AIAAkAB8AJQAlABUALgAuABoAMQA0ABoAQQBCAAgAQwBEABYARQBJABwAUQBaAAQAWwBbAAcAXABcACcAXQBdAAQAXgBhABUAYgBnABIAaABqAA0AawB1AAgAdgB2ACYAdwB4ACQAeQB5ABkAegB9AAwAfgCBACAAggCLAAIAjACMACkAjQCWAAMAlwCeAAEAoQChAFAAogCrAAEArQCvACEAsQCxAD8AsgC2AB4AtwC5AAIAugC7AAkAvAC9ACgAvgDAAAkAwQDCACgAwwDDAAkAxQDHAAkAyADJABgA0ADQADEA0QDRAAYA1gDYAAIA2gDcAAIA3QDoAAEA6QDpAB4A6gDtAAoA7gDzAA8A9AD1ABMA9gD+AAYA/wEBAAMBAgECAFYBAwELAAMBFgEWAAsBFwEYACMBGQEZACIBGgEdAAsBHgEhABQBIwEjAAEBJAEkAFEBJQElADgBKAEoAEABKQEpACUBKwErAD0BLAEsAEQBLwEvAFsBMAEwAD0BMQEyAEABNAE0AD0BNQE1AEQBNgE2AF0BNwE3AFcBUwFTAC0BVQFVAC0BVwFXAC0BWgFaABABagFtABEBbgFuABABbwFvAB0BcAFwABABcQFyABEBcwFzABABdAF0AB0BfgF+AD4BgQGBAEkBggGCAD4BgwGDAEkBhAGEADoBhQGFADsBhgGGADoBiAGIADsBigGKADoBiwGLADsBjAGMADQBjQGNAC0BjwGPAC0BkQGRAC0BlgGWAF4BlwGXACUBmQGZACwBmgGaABABnwGhAB0BogGiAE8BowGjAB0BpAGkABABqAGoAB0BrQGtADYBrgGuADIBrwGwADMBsQGxADYBsgGyADIBswG0AC4BuQG5ADIBvgHAACsBwgHCACoBxAHEACoBxQHFABABxgHGAEYBxwHHAEcByAHIAEYByQHJAEcBzAHPABEB0AHQABAB0QHRAB0B0gHSABAB0wHUABEB1QHVABAB2AHbABEB3AHcABAB3QHdAB0B3gHeABAB3wHgABEB4QHhABAB5AHlADwB5gHnADkB6AHoAB0B6QHpAEwB6gHqADQB6wHrADkB7AHvADUB8AHwACUB8QHxAFgB9QH2ADAB9wH3AEIB+AH4ADAB+QH5AFQB+gH6AEUB/AH9AEgB/gH+AFUB/wH/AEICAgIDADACBAIEAEUCBQIFAFkCBgIGAFoCBwIHAF8CCAIIAGACCQIJAE4CCgIKAGECCwILAGICDAIMAE4CDQINAGMCEAIRAEsCGgIaAFwCHgIeAEECIAIgAEECIgIiAEoCIwIjAFMCJAI9AA4CPgJDABcCRAJEAEMCRQJGABcCRwJHAEMCSAJIABcCSwJPABcCUgJTABcCegJ6AFICpwKpABACqgKqABECtgK4ABACuQK5ABEDPQM9AB8DPwM/ABYDQANAABwDQgNCABUDQwNDABIDRANEABgDRwNHAAIDSANIAAoDSQNJAA8DSgNLAAYDTQNNACsDTgNPACoDUANQADYDUQNRADIDUgNSADYDUwNTADIDVgNXAC4DWANYAAUDWQNZABsDWgNbAAcDXANcAB8DXQNdABoDXwNfAAQDYANgAAgDYQNhAAwDYgNiACADZgNmAAIDZwNpAAEDagNqAB4DawNrAAkDbANsACgDbQNuAAkDcANwAAEDcQNxAAMDcgNyAAsDcwNzABQDdAN0AAMDdwN4ACsDeQN6ACoDewN7ACsDfQN9AD4DfgN+ABADfwN/ACoDigOKAB8DjAOMABYDjQONABwDjwOPABUDkAOQABIDkQORABgDlAOUAAIDlQOVAAoDlgOWAA8DlwOYAAYDmgObAC4DnAOcADcDnQOdAE0DngOeADcDnwOfAE0DoAOhADcDowOjAAQDpgOmAA0DpwOnABgDsAOwACoDyQPJACUAAQACAAAACAABAYAABAAAALsKUApQClAKUApQClAKUApQClAKUApGCkYKRgpGCkYKRgpGCkYKRgpACfYKQAmsCZYKRgpGCkYKRgpGCkYKRgmMCPYIqAiiCKIInAiKCIoIigiKCHgIcghyCHIIcghyCHIIcghyCHIIcgpGBvgG8gbkBuQGvgbkBuQGpAZyBr4G5AbkBuQGpApGBkQGPgpGCkYKRgY4CkYKRgpGBioGKgYqBioIcghyCHIIcghyCHIIcghyCHIIcghyCHIIcgYEBf4F3AXSBdIF0gXSBf4FxAXSBdIFsgWABdIF0gVyBdIF0gXSA5gF/gOKA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEBdIF0gXSBdIF0gXSCkAKRgpGCkYGKgM6ClAKRgiKBuQG5AbkCkYIcghyBdIKQApGCkYKRgYqAvgF/gACAD4AAQAKAAAAKgAtAAoALwAwAA4ANQA3ABAARQBQABMAaABqAB8AdwB9ACIAiACIACkAjQCWACoAnwChADQAugC7ADcAvQDDADkAxQDHAEAAygDQAEMA0wDVAEoA6gDtAE0A/wELAFEBJgEmAF4BKQEpAF8BLQEtAGABWgFaAGEBbgFuAGIBcAFwAGMBcwFzAGQBlwGXAGUBmQGaAGYBpAGkAGgBxQHFAGkBywHLAGoB0AHQAGsB0gHSAGwB1QHVAG0B3AHcAG4B3gHeAG8B4QHhAHAB4wHjAHEB8AHwAHICBQIFAHMCJAJDAHQCRQJGAJQCSAJIAJYCSwJPAJcCUgJTAJwCpwKpAJ4CtgK4AKEDQANBAKQDRQNGAKYDSANIAKgDUwNTAKkDWANYAKoDXgNeAKsDYQNhAKwDawNrAK0DbQNvAK4DcQNxALEDdAN0ALIDfgN+ALMDjQOOALQDkgOTALYDlQOVALgDpgOmALkDyQPJALoAEAAB/4UAAv+FAAP/hQAE/4UABf+FAAb/hQAH/4UACP+FAAn/hQAK/4UAC/+FAQD/ggHF/14CRf+fAkb/nwNY/4UAEgDW/84A1//OANj/zgDZ/84A2v/OANv/zgDc/84A6P/OAOr/zgDr/84A7P/OAO3/zgEL/84DR//OA0j/zgOU/84Dlf/OA6f/zgABA6b/nwADAgkAFAILABICDAAUAHYADAA2ABMANgAUADYAFQA2ABYANgAXADYAGAA2ABkANgAaADYAGwA2ABwANgAdADYAHgA2AB8ANgAqADYAKwA2ACwANgAtADYALwA2ADAANgA1ADYANgA2ADcANgBDADYARAA2AEUANgBGADYARwA2AEgANgBJADYASgA2AEsANgBMADYATQA2AE4ANgBPADYAUAA2AFwANgBeADYAXwA2AGAANgBhADYAlwA2AJgANgCuADYAsAA2ALEANgC3ADYAuAA2ALkANgC6ACIAuwAiAL4AIgC/ACIAwAAiAMMAIgDFACIAyAA2AMkANgDKADYAywA2AMwANgDNADYAzgA2AM8ANgDQADYA0gA2ANMANgDUADYA1QA2ANYAOwDXADsA2AA7ANkAOwDaADsA2wA7ANwAOwDoADsA6gA7AOsAOwDsADsA7QA7APQANgD1ADYA+wA2APwANgD9ADYA/gA2AQsAOwEiADYDPwA2A0AANgNBADYDQgA2A0QANgNFADYDRgA2A0cAOwNIADsDSwA2A1oANgNbADYDXgA2A2sAIgNtACIDbwA2A3UANgOMADYDjQA2A44ANgOPADYDkQA2A5IANgOTADYDlAA7A5UAOwOYADYDpwA7AAMAaf+aAGr/mgB5/7IADAAB/8wAAv/MAAP/zAAE/8wABf/MAAb/zAAH/8wACP/MAAn/zAAK/8wAC//MA1j/zAAEAGj/XgBp/14Aav9eA6b/XgADAHb/lAB3/4oAeP+KAAIAaf+aAGr/mgAIANH/+QD2//kA9//5APj/+QD5//kA+v/5A0r/+QOX//kAAQOiAEgACQC6AD8AuwA/AL4APwC/AD8AwAA/AMMAPwDFAD8DawA/A20APwADAPv//QHK/7QB4v/AAAEBMf/+AAEB4wATAAsA0QApAPYAKQD3ACkA+AApAPkAKQD6ACkBeQApAeMAEwNKACkDlwApA6MARQAMALoAVgC7AFYAvgBWAL8AVgDAAFYAwwBWAMUAVgDGAFYAxwBWA2sAVgNtAFYDbgBWAAYAvABLAMEASwDCAEsBJgAKAeMAAANsAEsACQC6AFYAuwBWAL4AVgC/AFYAwABWAMMAVgDFAFYDawBWA20AVgADAL0ARgEmAAoB4wAAAAEAwABYAF4ADABGABMARgAUAEYAFQBGABYARgAXAEYAGABGABkARgAaAEYAGwBGABwARgAdAEYAHgBGAB8ARgAqAEYAKwBGACwARgAtAEYALwBGADAARgA1AEYANgBGADcARgBDAEYARABGAEUARgBGAEYARwBGAEgARgBJAEYASgBGAEsARgBMAEYATQBGAE4ARgBPAEYAUABGAFwARgBeAEYAXwBGAGAARgBhAEYAlwBGAJgARgCuAEYAsABGALEARgC3AEYAuQBGAMgARgDJAEYAygBGAMsARgDMAEYAzQBGAM4ARgDPAEYA0ABGANIARgDTAEYA1ABGANUARgD0AEYA9QBGAPsARgD8AEYA/QBGAP4ARgEiAEYBlwBGAfEARgKmAEYDPwBGA0AARgNBAEYDQgBGA0QARgNFAEYDRgBGA0sARgNaAEYDWwBGA14ARgNvAEYDdQBGA4wARgONAEYDjgBGA48ARgORAEYDkgBGA5MARgOYAEYDyQBGAAEDogAjAAQAaP9pAGn/aQBq/2kDpv9pAAQAhv+cAIj/XwCL/3UAv/+8AAEB1f+7AAEBxf+7ABMBAP+CAVr/tAFu/7QBcP+0AXP/tAGa/7QBpP+0AcX/tAHQ/7QB0v+0AdX/tAHc/7QB3v+0AeH/tAHi/7QCq/+0Aqz/tAKt/7QDfv+0ACUA//+XAQD/lwEB/5cBAv+XAQP/lwEE/5cBBf+XAQb/lwEH/5cBCP+XAQn/lwEK/5cBGf+LAR7/sgEf/7IBIP+yASH/sgFa/7QBbv+0AXD/tAFz/7QBmv+0AaT/tAHF/7QB0P+0AdL/tAHV/7QB3P+0Ad7/tAHh/7QB4v+0Aqv/tAKs/7QCrf+0A3H/lwNz/7IDfv+0AAIBAP+CAcX/XgAFAHr/nQB7/50AfP+dAH3/nQNh/50AEgFa/7MBbv+zAXD/swFz/7MBmv+zAaT/swHF/7MB0P+zAdL/swHc/7MB3v+zAeH/swHi/7MCq/+zAqz/swKt/7MDU/9mA37/swASAVr/nAFu/5wBcP+cAXP/nAGa/5wBpP+cAcX/nAHQ/5wB0v+cAdz/nAHe/5wB4f+cAeL/nAKr/5wCrP+cAq3/nANT/2YDfv+cAAEDU/9mAAIB4wATA6IASAABAcr/zAABAAIAAAAIAAEBTgAEAAAAoggmCCYIJggmCCYIJggmCCYIJggmCCAIIAggCCAIIAggCCAIIAgSCAwIDAf6B/oH1Ae2B9QHnAdiCCAIIAggCCAIIAggCCAIIAggCCAHVAggBxoG6AcaCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAbGBrwGvAauBowGjAaMBowGggaCBoIGggZwBnAGcAZwBnAGcAZwBnAGcAZwBhYGDAYMBgwF+gXoBeIF3AXSBeIFyAXIBcIFuAWyBaAFoAWgBY4FsgWyBbIFsgWyBbIFsgWyBbIGcAZwBnAFiAZwBnAGcAZwBnAGcAZwBnAGcAV2BXAFcAV2BXYFdgV2BMYEZAQ6BBAD8gOoA5YFoAK4ArICsgKyArICnAf6B9QFyAWyBbIIJgggCCAIDAaMBoIF+gZwBXYGcAf6B9QFyAWyBbIIIAKcAloFyAACACwAAQAKAAAADQAUAAoAHwAfABIAQQBJABMAUQBaABwAXABdACYAaACBACgAjQCWAEIAoACgAEwArQCvAE0AvAC9AFAAwADCAFIAxwDJAFUAywDMAFgA0QDRAFoA2ADYAFsA3gDfAFwA9AD0AF4A9gELAF8BFgEYAHUBGgEdAHgBIgEiAHwBeAF4AH0BfAF8AH4BmQGZAH8BxQHFAIABywHLAIEB0QHRAIIB4gHjAIMB7AHvAIUB8wHzAIkDPwNAAIoDRANEAIwDSgNLAI0DWANZAI8DXwNiAJEDbANsAJUDcQNyAJYDdAN0AJgDjAONAJkDkQORAJsDlwOYAJwDowOjAJ4DpQOnAJ8AEABB/wwAQv8MAIb/rwCL/68Ao/+YAN7/mADf/5gBAf+vAQL/LwEb/7sBeP+7AZb/mAHA/1IBw/+vAcr/XgHj/4wABQB6/7sAe/+7AHz/uwB9/7sDYf+7AAEBeP+vADcADf+vAA7/rwAP/68AEP+vABH/rwAS/68AIP+vACH/rwAi/68AI/+vACT/rwAl/68AUf+vAFL/rwBT/68AVP+vAFX/rwBW/68AV/+vAFj/rwBZ/68AWv+vAFv/rwBd/68AaP+MAGn/jABq/4wAa/+vAGz/rwBt/68Abv+vAG//rwBw/68Acf+vAHL/rwBz/68AdP+vAHX/rwB2/14AxgDFAMcAxQEW/14BGv9eARv/XgEc/14BHf9eAz3/rwNZ/68DXP+vA1//rwNg/68DbgDFA3L/XgOK/68Dpv+MAAQAaP+MAGn/jABq/4wDpv+MABIAaP9eAGn/XgBq/14Adv9pAHf/aQB4/2kAef+MAHr/RgB7/0YAfP9GAH3/RgB+/4AAf/+AAID/gACB/4ADYf9GA2L/gAOm/14ABwB2/68Aef+jAHr/mAB7/5gAfP+YAH3/mANh/5gACgBo/68Aaf+vAGr/rwEW/5gBGv+YARv/mAEc/5gBHf+YA3L/mAOm/68ACgBo/3UAaf91AGr/dQB2/7sAev91AHv/dQB8/3UAff91A2H/dQOm/3UAGABo/4wAaf+MAGr/jAB2/4AAd/+vAHj/rwB6/2kAe/9pAHz/aQB9/2kBFv+7ARf/uwEY/7sBGv+7ARv/uwEc/7sBHf+7Aez/rwHt/68B7v+vAe//rwNh/2kDcv+7A6b/jAAqAAH/rwAC/68AA/+vAAT/rwAF/68ABv+vAAf/rwAI/68ACf+vAAr/rwAL/68AQf+vAEL/rwBo/4wAaf+MAGr/jAB2/5gAfv+vAH//rwCA/68Agf+vAZn/mAGt/4wBsf+MAbP/AAG0/wABvv8vAb//LwHA/y8DTf8vA1D/jANS/4wDVv8AA1f/AANY/68DYv+vA3f/LwN4/y8De/8vA5r/AAOb/wADpv+MAAEBeP+7AAQAav+AAcD/aQHK/7sB4/9eAAEAav9pAAQBrf91AbH/dQNQ/3UDUv91AAQAaP+YAGn/mABq/5gDpv+YAAEByv/GAAIDogBFA6MARQABA6IARQACAcr/UgHi/3UAAgDHAEUCpgCXAAECpgCXAAEAvQBRAAQAxgBFAMcARQKmAJcDbgBFAAQAvgBFAMAARQDHAEUCpgCXAAIAwQBRAeP/4wAWAGgARQBpAEUAagBFALgAUQC6AEUAuwBFALwAUQC9AFEAvgBFAL8ARQDAAFEAwQBRAMIAUQDDAEUAxQBFAMYAUQDHAFEDawBFA2wAUQNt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A78BSgGC//8AYP/rBZAHjgYmACAAAAAHA8EBYAGC//8AYP/rBZAHjQYmACAAAAAHA74B9wGC//8AYP4dBZAF5wYmACAAAAAHApEB7wAAAAIAYP/rBZEF5wAlACwAAEUiJAI1NBIkMzIeAhchLgMjIgYGFRQWFjMyNjY1MxUUDgIlAzUhNSERAvq+/tOvswE2xHvXqGwR/vARP1tzRXu+bGzBgHKoXEY2crQBXyX+gQJdFbwBV+nvAVi5SYa3bz1gRSR866in631bqXR7YbGKUBUBWt/R/PYA//8AYP/rBZEHkQYmACUAAAAHA78BSgGC//8AYP/rBZEHjgYmACUAAAAHA8EBYAGC//8AYP/rBZEHjQYmACUAAAAHA74B9wGC//8AYP4dBZEF5wYmACUAAAAHApEB7wAAAAEAkAAABVkF0gALAABzESERIREhESERIRGQAQsCswEL/vX9TQXS/ZgCaPouAon9dwD//wCQAAAFWQeRBiYAKgAAAAcDvwE3AYIAAgBLAAAGBQXSAAMADwAAQRUhNRMRIREhESERIREhEQYF+kZ5AQsCtAEK/vb9TAS5pqb7RwXS/ZgCaPouAon9dwAAAQCQAAABmwXSAAMAAEERIREBm/71BdL6LgXS////rwAAAn0HiAYmAC0AAAAHA73+rAGC////6wAAAZsHkQYmAC0AAAAHApP/YQGC//8AkAAAAkAHkQYmAC0AAAAHApIAHQGC////pAAAAocHkQYmAC0AAAAHA7//WAGC////zgAAAl4HewYmAC0AAAAHApX/GAGC////+QAAAjMHUQYmAC0AAAAHApT/VAGC////0AAAAlwHjgYmAC0AAAAHA8H/bgGC//8ADf5TAcYF0gYmAC0AAAAGA8TDAP//AH4AAAGtB40GJgAtAAAABwO+AAYBggABAE0AAANBBdIACwAAczUzESM1IRUjETMVTfX1AvT09OAEEuDg++7gAP//AE0AAANBB4gGJgA3AAAABwO9/14Bgv//AE0AAANBB5EGJgA3AAAABwKTABMBgv//AE0AAANBB5EGJgA3AAAABwKSAM8Bgv//AE0AAANBB5EGJgA3AAAABwO/AAoBgv//AE0AAANBB3sGJgA3AAAABwKV/8kBgv//AE0AAANBB1EGJgA3AAAABwKUAAYBgv//AE0AAANBB44GJgA3AAAABwPBACABgv//AE3+UwNsBdIGJgA3AAAABwPEAWkAAP//AE0AAANBB40GJgA3AAAABwO+ALcBggABAEv/7AQIBdIAEQAARSIkNTUhFRQWMzI2NREhERQEAirb/vwBCHViYnMBCf7+FO/eVll0eXl1BBv75t3v//8AS//sBPUHkQYmAEEAAAAHA78BxgGCAAMAkAAABWQF0gAJABAAFAAAQRE+AjcBIQEnAREhEQMXESEBNwEBUTBfaT0BiQFK/YkU/cIBCwQEAo/+JaYCbwFrAQ9KhYNIAb79OAX88QXS/kX+mYL90gK+yfx5AP//AJD+HQVkBdIGJgBDAAAABwKRAbUAAAABAJAAAAQ0BdIABQAAcxEhESEVkAELApkF0vsQ4v//AJAAAAQ0B5EGJgBFAAAABwKSABsBgv//AJD+HQQ0BdIGJgBFAAAABwKRAUoAAP//AJAAAAQ0BhwGJgBFAAAABwPGAd8AAP//ABsAAAR+BdIEJgBFSgAABgPTG+EAAQCQAAAGvgXSAC0AAHMRIQEeAxcjPgM3ASERIRE0PgI1Mw4DBwEjAS4DJzMeAxURkAGOARwPJSgjDDgMIycmDgEZAY7+9wMEBBYVLy4pDv7q4P7nDygvMBcaAQQDAwXS/PwrhJePNTSOl4UsAwT6LgLyMIeZnEZNo5l/Kv0OAvIqfZikT0Kbmoox/Q4AAAEAkAAABXEF0gAbAABzESEBHgIXBy4CNREhESEBLgInNx4CFRGQASoCBR5HTSUeBwkFAQ7+1f4uKE9cPiYHCQUF0vzJL32ZWQ9Qrp40AxT6LgLlQImudghtwpcu/RoA//8AkAAABXEHewYmAEsAAAAHApUBAwGC//8AkAAABXEHkQYmAEsAAAAHApICCAGC//8AkP4dBXEF0gYmAEsAAAAHApEB7AAA//8AkAAABXEHkQYmAEsAAAAHA8ABRAGCAAIAkP5TBXcF0gAPACsAAEE1FhYzMjY1NSERFAYjIiYBESEBHgIXBy4CNREhESEBLgInNx4CFREDmRUuFEY2AQurpypJ/N4BKgIFHkdNJR4HCQUBDv7V/i4oT1w+JgcJBf5e0gIDLTH2/vyRlwYBpwXS/MkvfZlZD1CunjQDFPouAuVAia52CG3Cly79GgACAGD/6wW8BecADwAfAABFIiQCNTQSJDMyBBIVFAIEJzI2NjU0JiYjIgYGFRQWFgMPxP7JtLQBN8TEATazs/7KxHm9a2u9eXq9bGy9FbgBV+7wAVe4uP6p8O7+qbjveeuqq+x5euurqup6AP//AGD/6wW8B4gGJgBRAAAABwO9AKUBgv//AGD/6wW8B3sGJgBRAAAABwKVAREBgv//AGD/xAW8Bg0GJgBRAAAABwPHAJoAAP//AGD/6wW8B5EGJgBRAAAABwKTAVoBgv//AGD/6wW8B5EGJgBRAAAABwKSAhYBgv//AGD/6wW8B5EGJgBRAAAABwO/AVEBgv//AGD/6wW8B1EGJgBRAAAABwKUAU0Bgv//AGD/6wW8B44GJgBRAAAABwPBAWcBgv//AGD/6wW8B5EGJgBRAAAABwKMAScBggACAGAAAAeyBdIAFQAhAABhIiQCNTQSJDMhFSEiBgYVFBYWMyEVIxEhFSERIRUhESEVAx7U/sWvrwE70wFD/seLyGxsx4sBNoUD1/00Apf9aQLQtwFP4+QBTrfmduWop+Z25gXS4v5x3/5g4gABAJAAAATOBdIAFwAAcxEhMhYWFRQGBiMhNSEyNjY1NCYmIyERkAIwqup6e+2q/oMBX2OAPz+BY/7+BdJ+3JCP3X3dRXlOUHdD+w4AAwBg/38FvAXnAAcAFwAnAABBMxcXEyMnJwciJAI1NBIkMzIEEhUUAgQnMjY2NTQmJiMiBgYVFBYWArbwk2D6/6dIlsT+ybS0ATfExAE2s7P+ysR5vWtrvXl6vWxsvQHxv3P+wNViy7gBV+7wAVe4uP6p8O7+qbjveeuqq+x5euurqup6AAACAJAAAAUCBdIAFwAbAABzESEyFhYVFAYGIyE1ITI2NjU0JiYjIREhASEBkAIzqet6fO6r/nABdWOAPz+BY/77Aj7+mgEiAW0F0nfXj4/Sct06bk5QcTz7DgKj/V3//wCQAAAFAgeRBiYAXgAAAAcCkgGaAYL//wCQ/h0FAgXSBiYAXgAAAAcCkQGTAAD//wCQAAAFAgeRBiYAXgAAAAcDwADVAYIAAQBa/+kE1QXnADIAAEUiJCYnIR4CMzI2NjU0JiYnJyYmNTQ2NjMyFhYXISYmIyIGBhUUFhYXFx4DFRQGBgKfr/7+jwUBBgZTjVhZh01BeVWnw9KN952h8IgD/v8KmXtTe0NIdkSOWp96RYf9F2/TllFtNzViQDlMNhUqMMSehMZub8aCZXA0WTo8TjIQJBVEZoxehchvAP//AFr/6QTVB5EGJgBiAAAABwKSAZ4Bgv//AFr/6QTVB5EGJgBiAAAABwO/ANoBgv//AFr+XgTVBecGJgBiAAAABwPDAVIAAP//AFr/6QTVB5EGJgBiAAAABwPAANoBgv//AFr+HQTVBecGJgBiAAAABwKRAYYAAAABAEsAAATuBdIABwAAUzUhFSERIRFLBKP+NP72BPDi4vsQBPAA//8AS/5eBO4F0gYmAGgAAAAHA8MBVwAA//8ASwAABO4HkQYmAGgAAAAHA8AA4AGCAAEAj//qBUYF0gAVAABFIiQmNREhERQWFjMyNjY1ESERFAYEAuu2/vCWAQlUl2hnmFIBCpb+8RaJ858DzfxJXpJUVJJeA7f8M5/zif//AI//6gVGB5EGJgBrAAAABwKTATYBgv//AI//6gVGB5EGJgBrAAAABwKSAfIBgv//AI//6gVGB5EGJgBrAAAABwO/AS0Bgv//AI//6gVGB4gGJgBrAAAABwO9AIEBgv//AI//6gVGB3sGJgBrAAAABwKVAO0Bgv//AI//6gVGB1EGJgBrAAAABwKUASkBgv//AI//6gVGB44GJgBrAAAABwPBAUMBgv//AI//6gVGB/cGJgBrAAAABwPFAY4AAP//AI//6gVGB5EGJgBrAAAABwKMAQMBgv//AI/+UwVGBdIGJgBrAAAABwPLAfEAAAABACoAAAWXBdIADQAAYQEhARYSFyM2EjcBIQECPf3tASMBCSVXND0zVCQBAQEi/fYF0vz4dP7UvsABKnQDCPouAAABACoAAAfuBdIAJQAAYQEhEx4CFyM+AjcTIRMeAhcjPgI3EyEBIQMmAiczBgYHAwG8/m4BHcIVIyEQLREjJhXKARvJFiUkES8RISUTwgEf/mz+0NsdLRpAGykf2wXS/OVWurtbW7u6VgMb/OVWurtbW7u6VgMb+i4DP28BAZGN/nb8wf//ACoAAAfuB5EGJgB3AAAABwO/Ak4BggABAC0AAAWDBdIAHwAAcwEVASETHgIXIz4CNxMhATUBIQMuAiczDgIHAy0CXP3OATS1LDw0H0EgND4ruQEs/dYCUf7I4ic2Lh0uHC83KOYDXckDPv7vQWpkODhja0EBEfzQwPyeAU86WFMzMlNYO/6xAAABACoAAAV6BdIADwAAYREBIQEWFhcjNjY3ASEBEQJQ/doBNgEKKkMjRiJCKAEFATX93wJBA5H+LUiKXV6LRgHT/G/9vwD//wAqAAAFegeRBiYAegAAAAcCkgHZAYL//wAqAAAFegeRBiYAegAAAAcDvwEUAYL//wAqAAAFegeIBiYAegAAAAcDvQBoAYIAAQBqAAAExwXSABcAAHM1ATY2NxcGBiMhNSEVAQYGByc2NjMhFWoCgTV5PhhgwGD9/QRW/Yo4fkEYYsRiAgKwA35IkklYBgPisfyRTJlMWAYD4gD//wBqAAAExweRBiYAfgAAAAcCkgGfAYL//wBqAAAExweNBiYAfgAAAAcDvgGIAYL//wBqAAAExweRBiYAfgAAAAcDwADaAYIAAgBK/+oEBQRgACcAOQAARSImJjU0PgI3PgI1NTQmJiMiBgYHJz4CMzIeAhURIzUjDgInMjY2NTUOAwcOAhUUFhYBv2qpYkZ5mFFieDctVkA/XzsM8RuFwXZUoYJN+QkYVn8VUHU/DTlJSRw5XTYwVBZMlG1eekkmCAsQJCUGNUsoJ0EnJmWHRShZkWn9G5kvUDDAP2g+gAoRDQsDCCU/My9AIf//AEr/6gQFBg8GJgCCAAAABwKSAUMAAP//AEr/6gQFBgwGJgCCAAAABwPBAJUAAP//AEr/6gQFBg8GJgCCAAAABwO/AH8AAP//AEr/6gQFBgcGJgCCAAAABgO90gD//wBK/+oEBQYPBiYAggAAAAcCkwCIAAD//wBK/+oEBQXPBiYAggAAAAYClHoA//8ASv5YBDAEYAYmAIIAAAAHA8wCLQAA//8ASv/qBAUGkwYmAIIAAAAHA8IA4AAA//8ASv/qBAUF+QYmAIIAAAAGApU+AAABAEr/6QbvBGAAVAAARSImJjU0PgIzIQc2JiYjIgYGFRUUFhYzMjY2NxcOAiMiJiYnEz4CMzIeAhUVISIGBhUUFjMyNjY1ETQmJiMiBgYHJz4CMzIWFhcDIw4DAc5zr2JRjbRjBAhUBzt2VVR5QEaAVjteQxHyFoPJgXC2fyAQKXuhY2q4jE/7VU1zP2lTUHQ+LVZAP187DPEbhMF1aaVsEBU5FVVziBVMlWtdhFInN16NUE6HVHdoj0oiQi8XYpNSRXxUAmhNcTxFi9OOTidKM0lKP2g+AWE0TCgnQScmY4dHQYdq/aU4VjweAAIAU//rBGkEYAAWACYAAEUiJiY1NDY2MzIWFhczNSERIzUjDgInMjY2NTQmJiMiBgYVFBYWAh+F0Hd60YJcfk8WCgEA/wsWUn0WVXc/PndWVXc9PnYVif+ztv6GPFkssfuwrS1ZPNZaoWtsoFhaoGppolv//wBT/+sEaQYPBiYAjQAAAAcCkgF2AAD//wBT/+sEaQYMBiYAjQAAAAcDwQDIAAD//wBT/+sEaQYPBiYAjQAAAAcDvwCxAAD//wBT/+sEaQYHBiYAjQAAAAYDvQUA//8AU//rBGkGDwYmAI0AAAAHApMAugAA//8AU//rBGkFzwYmAI0AAAAHApQArQAA//8AU/5YBJUEYAYmAI0AAAAHA8wCkgAA//8AU//rBGkGkwYmAI0AAAAHA8IBEwAA//8AU//rBGkF+QYmAI0AAAAGApVxAAACAIT/6wSaBdIAFgAmAABFIiYmJyMVIxEhETM+AjMyFhYVFAYGJzI2NjU0JiYjIgYGFRQWFgLOWn5QGA39AQIJGE59XYPPeXbQylV2Pj12VlV3Pz94FTxZLq4F0v3NLFk8hv62s/+J1luiaWqgWligbGuhWgAAAgCE/l4EmwXSABYAJgAARSImJicjESERIREzPgIzMhYWFRQGBicyNjY1NCYmIyIGBhUUFhYCzlp9UBcJ/v0BAwkXTn5cg9B5d9DKVnU+PXZWVXc+PngVPFkt/bEHdP3NLFk8hv62s/+J1luiaWqgWligbGuhWgAAAQBT/+kESQRgACUAAEUiJgI1NBI2MzIeAhcHLgMjIgYGFRQWFjMyPgI3Fw4DAmWh7oOD7qFfon5TEPUJKTtOMFl3PT13WTBPPCkJ9Q9UfqMXjwECqqsBAo8yX4ZTJytGMhxeo2lno14cM0otKFWHYTT//wBT/l4ESQRgBiYAmQAAAAcDwwEeAAD//wBT/+kESQYPBiYAmQAAAAcCkgFsAAD//wBT/+kESQYPBiYAmQAAAAcDvwCoAAD//wBT/+kESQYLBiYAmQAAAAcDvgFVAAD//wBT/+kESQYPBiYAmQAAAAcDwACoAAAAAgBT/+sEaQXSABYAJgAARSImJjU0NjYzMhYWFzMRIREjNSMOAicyNjY1NCYmIyIGBhUUFhYCH4XQd3nQgl19UBYJAQL9DRdRfRdVdz8+eFVVdj09dxWJ/7O2/oY8WSwCM/ouri5ZPNZaoWtsoFhaoGppolsA//8AU//rBPEF0gYmAJ8AAAAHA88BtAIm//8AU//rBcEGHAQmAJ8AAAAHA8YERgAAAAEAU//pBFsEYAAnAABFIiYCNTQSNjMyHgIVFSE1IQc0JiYjIgYGFRUUFhYzMjY2NxcOAgJspvGCgeudabmNUPxuAxF4PHNVVHg/RoFWOl5DEe4Zg8YXjgEArKkBA5FFi9OOTrAzXoxNTodUd2eQSiJBLyZdjE4A//8AU//pBFsGBwYmAKIAAAAGA73vAP//AFP/6QRbBg8GJgCiAAAABwKTAKQAAP//AFP/6QRbBg8GJgCiAAAABwKSAWAAAP//AFP/6QRbBg8GJgCiAAAABwO/AJsAAP//AFP/6QRbBc8GJgCiAAAABwKUAJcAAP//AFP/6QRbBgwGJgCiAAAABwPBALEAAP//AFP/6QRbBgsGJgCiAAAABwO+AUgAAP//AFP+UwRbBGAGJgCiAAAABwPNAjIAAP//AFP/6QRbBg8GJgCiAAAABwPAAJsAAAABANEAAALjBggAEAAAcxE0NjYzMhYXByYmIyIGFRHRWZtiP2YXKg81Hkc9BMZrj0gRBssECURC+1MAAgATAAAC7wYIAAMAFAAAQRUhNRMRNDY2MzIWFwcmJiMiBhURAsv9SMpZm2I/ZhcqDzUeRz0EUMvL+7AExmuPSBEGywQJREL7UwACAIQAAAKWBggAAwAUAABBFSE1AxE0NjYzMhYXByYmIyIGFRECcv6LeVmbYkBlFykQNR5HPQRQy8v7sATGa49IEQbLBAlEQvtTAAIAEwAAA8cGCAAQABQAAHMRNDY2MzIWFwcmJiMiBhURATUhFdxZm2IfOhkNDBsORz3+NQO0BMZrj0gEBNEBA0RC+1MDhcvLAAIAhAAAA3UGCAAQABQAAHMRNDY2MzIWFwcmJiMiBhURAzUhFYRZm2IfOhoODBwNRz2CAnEExmuPSAQE0QEDREL7UwOFy8sA//8AhAAAApYGCAQGAKyzAAACAFP+SARsBGAAJQA1AABBIiYmJzceAjMyNjU1Iw4CIyImJjU0NjYzMhYWFzM1MxEUBgYDMjY2NTQmJiMiBgYVFBYWAmaIyH0Z4xA/Z0x4jhAXT3xag9B5etGCXH5RGAv+h+qXVXc/PndWVXc9Pnb+SEd9UD0iQSl0ecgtVDZ987Cz/IY8Wi2z+7OYxF8CkVKZammdWFqdZ2iZVP//AFP+SARsBg8GJgCyAAAABwO/AKYAAP//AFP+SARsBgwGJgCyAAAABwPBAL0AAP//AFP+SARsBgsGJgCyAAAABwO+AVQAAP//AFP+SARsBoUGJgCyAAAABwPUAWUAAAABAIQAAARQBdIAFgAAQREhESERIzY2MzIWFhURIRE0JiMiBgYBhv7+AQAhL7eJcqxg/v1zZ0RrPgKC/X4F0v1skJJivIf9RQKTcn47cv////YAAARQBdIGJgC3AAAABwPP/3UCJv///5EAAARQB5EGJgC3AAAABwO//0YBgv//AG4AAAGdBgsGJgC7AAAABgO+9QAAAQCEAAABhgRQAAMAAHMRIRGEAQIEUPuwAP///58AAAJsBgcGJgC7AAAABwO9/pwAAP///70AAAJOBfkGJgC7AAAABwKV/wcAAP///9oAAAGGBg8GJgC7AAAABwKT/1EAAP//AIQAAAIvBg8GJgC7AAAABgKSDQD///+UAAACdwYPBiYAuwAAAAcDv/9IAAD////oAAACIwXPBiYAuwAAAAcClP9EAAD///+/AAACSwYMBiYAuwAAAAcDwf9eAAD////5/lMBsgYLBiYAuwAAACYDxK8AAAYDvvUAAAH/0f5eAYcEUAAMAABTIREUBgYjIzUzMjY1hAEDWKd4PytJPwRQ+2VymUzTR0YA//8Abv5eA6cGCwQmALsAAAAmA771AAAnAMQCCgAAAAcDvgH/AAD////R/l4BnQYLBiYAxAAAAAYDvvUA////lP5eAncGDwYmAMQAAAAHA7//SAAAAAMAhAAABHYF0gAGAAoADgAAQREzASEBIwERIREhATcBAXAmAZUBMf4SNf5LAQIBuf6SrwH2AVsBNwG+/eD90AXS+i4B97b9UwD//wCE/h0EdgXSBiYAyAAAAAcCkQE7AAAAAQCEAAABhgXSAAMAAEERIREBhv7+BdL6LgXS////6gAAAh8F0gYmAMoAAAAGA9LqAP//AIQAAAM/BdIEJgDKAAAABwG/AWwCXP//AIQAAAIvB5EGJgDKAAAABwKSAAwBgv//ADP+HQGGBdIGJgDKAAAABgKR8AD//wCEAAAC4AYcBCYAygAAAAcDxgFmAAAAAQCE//oCPAXSAA8AAEUiJjURIREUFjMyNjcXBgYBuJ+VAQInMhYaCyIXRQaMjQS/+2c8MgMCxQYL//8AE//6AmQF0gQmANAoAAAGA9ITCP//AIT/+gM/BdIEJgDQAAAABwG/AWwCXP//AIT/+gI8B5EGJgDQAAAABwKSAAwBgv//AHD+HQI8BdIGJgDQAAAABgKRLQD//wCE//oC4QYcBCYA0AAAAAcDxgFmAAAAAQCEAAAGoQRjACkAAHMRMxMjPgIzMhYXIz4CMzIWFhURIRE0JiMiBgYVESMRNCYjIgYGFRGE9AgTGWWHSnmbHB8XbJhXZKFd/v5yUD9cMfxrUzlfOQRQ/vxgezyWi16BQlipff0bAr5oYTZgP/1OAspWZzVmS/1fAAABAIQAAARPBGAAFgAAQREhETMTIzY2MzIWFhURIRE0JiMiBgYBhv7+9wMbL7eJcqxf/v5zZ0RrPgKC/X4EUP7ukJJivIf9RQKTcn47cv//AIQAAARPBfkGJgDXAAAABgKVawAAAgCE/lMEUARgAA8AJgAAQTUWFjMyNjU1IRUUBiMiJgERIREzEyM2NjMyFhYVESERNCYjIgYGAncVMhJHNgEDqqcpRv72/v73Axsvt4lyrF/+/nNnRGs+/l7SAwIsMneFkZcGBCn9fgRQ/u6QkmK8h/1FApNyfjtyAP//AIQAAARPBg8GJgDXAAAABwKSAXAAAP//AIT+HQRPBGAGJgDXAAAABwKRAVUAAP//AIQAAARPBg8GJgDXAAAABwPAAKwAAAACAFP/6QR6BGAADwAfAABFIiYCNTQSNjMyFhIVFAIGJzI2NjU0JiYjIgYGFRQWFgJmoe+Dg++hou+Dg++iWXg9PXhZWHg8PHgXjwEBq6sBAo+P/v6rq/7/j9Nfo2Zoo15eo2hmo18A//8AU//pBHoGBwYmAN0AAAAGA738AP//AFP/6QR6BfkGJgDdAAAABgKVaAD//wBL/9IEgQR+BiYA3QAAAAYDyAAA//8AU//pBHoGDwYmAN0AAAAHApMAsgAA//8AU//pBHoGDwYmAN0AAAAHApIBbQAA//8AU//pBHoGDwYmAN0AAAAHA78AqQAA//8AU//pBHoFzwYmAN0AAAAHApQApAAA//8AU//pBHoGDAYmAN0AAAAHA8EAvwAA//8AU//pBHoGDwYmAN0AAAAGAox+AP//AFP/6QeJBGAEJgDdAAAABwCiAy4AAAACAIT+XgSaBGAAFgAmAABTETMVMz4CMzIWFhUUBgYjIiYmJyMRATI2NjU0JiYjIgYGFRQWFoT9DhdPfV2Dz3l20IZafVAXCgEEVXY+PXZWVXc/P3j+XgXysSxZPIb+trP/iTxZLf2xAmNbomlqoFpYoGxroVoAAgBT/l4EaQRgABYAJgAAQSERIw4CIyImJjU0NjYzMhYWFzM1MwEyNjY1NCYmIyIGBhUUFhYEaf7+CRdQfVuF0Hd50IJdflAWDf39+lV3Pz54VVV2PT13/l4CTy1ZPIn/s7b+hjxZLLH8cVqha2ygWFqgammiWwAAAQCEAAAC9AReABMAAHMRMxUzNjYzMhYXFSYmIyIGBhURhPoKHpBiFzMSEEcjRW9ABFC4YGYDA+wECDxtS/18//8AhAAAAvQGDwYmAOoAAAAHApIAvAAA//8ANP4dAvQEXgYmAOoAAAAGApHxAP//AEMAAAMnBg8GJgDqAAAABgPA+AAAAQBS/+kEAgRgACsAAEUiJiYnNxYWMzI2NTQmJycmJjU0NjYzMhYWFwcmJiMiBhUUFhcXFhYVFAYGAimAyH4R9RN0Xl9vS0q8nZxwyIV/uXES6Q9mWVNsSlG+npl51RdLkWgkUlFMODA+ECginHpml1NLh1wjPFRJODE+EigilHVqnln//wBS/+kEAgYPBiYA7gAAAAcCkgE1AAD//wBS/+kEAgYPBiYA7gAAAAcDvwBwAAD//wBS/l4EAgRgBiYA7gAAAAcDwwDpAAD//wBS/+kEAgYPBiYA7gAAAAcDwABwAAD//wBS/h0EAgRgBiYA7gAAAAcCkQEaAAAAAQCQAAAEwwXmACsAAHMRNDY2MzIWFhUUBgcVFhYVFAYGIyM1MzI2NTQmIyM1MzI2NjU0JiMiBhURkHnZkYnhhXdnka500Ym5mmp9i3d5Uz1YMHdoZoEETIC4YlywgHapIA8Mypx9uWTbdV1iedU8Yjhaendh+9EAAQCQ/+wEzAXmADMAAEERIxE0NjMyFhYVFA4CFRQeAxUUBgYjIiYnNxYWMzI2NTQuAzU0PgI1NCYjIgYBjv73xXbIeiItIj9eXT9iw5BYoyxJIGVUVWlBYWBCJjIlbFFXZwQe++IEHuPlVKV7Q1xGQiwtRkVXeFdlmlYmHMsQJUZEOU9DSmdNO01BSjZTVm0AAgAT//QCqgVfAAMAEwAAQRUhNRMhERQWMzI2NxcGBiMiJjUCkv2BpQECMzwTPBIgJ1gqoagEUMvLAQ/72Ts2BgPJCgmakQAAAwAT//QCqgVfAAMABwAXAABBFSE1ARUhNRMhERQWMzI2NxcGBiMiJjUCkv2BAn/9gaUBAjM8EzwSICdYKqGoAtuwsAF1y8sBD/vZOzYGA8kKCZqRAP//ABP+XgK8BV8GJgD2AAAABwPDAH4AAP//ABP/9AMJBlQEJgD2AAAABwPGAY4AOP//ABP+HQKqBV8GJgD2AAAABwKRAIQAAAACAIT/9AJ2BV8AAwATAABBFSE1AyERFBYzMjY3FwYGIyImNQJe/qaAAQIzPBM8EiAnWCqhqARQy8sBD/vZOzYGA8kKCZqRAP//AIT+XgKIBV8GJgD7AAAABwPDAEoAAP//AIT/9ALWBlQEJgD7AAAABwPGAVsAOP//AIT+HQJ2BV8GJgD7AAAABgKRUAAAAQCE//AEUARQABYAAEUiJiY1ESERFBYzMjY2NREhESMDMwYGAgJyrGABAnRmRWs9AQP4AhovuBBivIcCu/1tcn47dFICgvuwARORkgD//wCE//AEUAYHBiYA/wAAAAYDvQAA//8AhP/wBFAF+QYmAP8AAAAGApVsAAABAIT+XgTUBFAAJQAAUxEhERQWFjMyNjY1ESERFBYzMxUjIiY1NTMUDgIjIi4CNTMRhAECPGlBQ2U6AQIqMihgj40vNlRhKyxiVTYu/l4F8v1zVnE2N3BWAo381i4o0I2FZW+SUyIiU5Jv/OcA//8AhP/wBFAGDwYmAP8AAAAHApMAtQAA//8AhP/wBFAGDwYmAP8AAAAHApIBcQAA//8AhP/wBFAGDwYmAP8AAAAHA78ArQAA//8AhP/wBFAFzwYmAP8AAAAHApQAqAAA//8AhP/wBFAGDAYmAP8AAAAHA8EAwwAA//8AhP/wBFAGkwYmAP8AAAAHA8IBDgAA//8AhP/wBFAGDwYmAP8AAAAHAowAggAA//8AhP5TBHsEUAYmAP8AAAAHA8QCeAAAAAEAhP/tBE8EUAAVAABFIiYmNREhERQWFjMyNjY1ESERFAYGAmmX2nQBAjVlSUplNAEDdNoTa8mMAqP9bU9sODhsTwKT/V2MyWv//wCE/+0ETwYPBiYBCwAAAAcCkgFxAAD//wCE/+0ETwYMBiYBCwAAAAcDwQDCAAD//wCE/+0ETwYPBiYBCwAAAAcDvwCsAAD//wCE/+0ETwYHBiYBCwAAAAYDvQAA//8AhP/tBE8GDwYmAQsAAAAHApMAtQAA//8AhP/tBE8GDwYmAQsAAAAHAowAgQAA//8AhP/tBE8FzwYmAQsAAAAHApQAqAAA//8AhP5TBE8EUAYmAQsAAAAHA84CGgAA//8AhP/tBE8GkwYmAQsAAAAHA8IBDQAA//8AhP/tBE8F+QYmAQsAAAAGApVrAAABACIAAAR7BFAADQAAYQEhExYWFyM2NjcTIQEBvv5kARTKIjQbPxszIckBEf5jBFD9rWbQaWnPZwJT+7AAAAEAJgAABn0EUAAjAABhASETFhYXIzY2NxMzExYWFyM2NjcTIQEhAy4CJzMOAgcDAXL+tAEQbho7GyEbPhxw9W4cPRshGzkbbgES/rT++YIUJSQSMRIlJRODBFD+Umz9lZH+bwGu/lJt/pOS/m4BrvuwAcVDmZ9KSp+aQv47//8AJgAABn0GDwYmARcAAAAHA78BlAAAAAEAKwAABE8EUAAbAABzAQcBIRcWFhcjNjY3NyEBNwEhJyYmJzMGBgcHKwGyAf5lAR1xME4nZylLMXQBGP5gAQGw/uSHME0oZidKMIgCk7kCdrlRmUlImlG5/Ya3/XPYUJdHR5dQ2AAAAQAi/lgEfQRQABoAAFM3FxY2Njc3ASETFhYXIzY2NxMhAQ4CIyImgC80NVI4DhX+XQEUyiMvHEUbNiPPARH+IiJkjWA0W/5tywYMED87TgRS/a1nzmpqz2YCU/saWHs/DP//ACL+WAR9BgcGJgEaAAAABgO95QD//wAi/lgEfQYPBiYBGgAAAAcCkgFWAAD//wAi/lgEfQYPBiYBGgAAAAcDvwCRAAAAAQB0AAAD+QRQAAsAAHM1ATUhNSEVARUhFXQCOf3VA2b93gIzqALKB9e1/UMH1wD//wB0AAAD+QYPBiYBHgAAAAcCkgE4AAD//wB0AAAD+QYLBiYBHgAAAAcDvgEhAAD//wB0AAAD+QYPBiYBHgAAAAcDwAB0AAAAAgCJAAAEnAXSAAMAGQAAUyERIRMhMhYWFRQGBiMhNSEyNjY1NCYmIyGJAQz+9H0Bgqzte3vtrP5+AYJefD09fF7+fgXS+i4EtHfJfX/JddQ7Z0NDaz0AAAMAU//oBGAGJwADAB4ALgAAQQEnAQEuAjU0NjYzMhYWFzMuAic3FgQSEhUUAgYnPgI1NCYmIyIGBhUUFhYDuP11HgKK/r6c6IB1zIJKdFQbECqe45IvlgEc44aA6ppYeUA6eF9bdzw6eAWA/rqBAUX56AGI8Z6Y74kuRidjx7FClTC1/v7+t8S1/vmOzgFVl2BanmNammBdm1sAAAIAWv8uBNUGpAADADYAAEURMxEnIiQmJyEeAjMyNjY1NCYmJycmJjU0NjYzMhYWFyEmJiMiBgYVFBYWFxceAxUUBgYCW4VBr/7+jwUBBgZTjVhZh01BeVWnw9KN952h8IgD/v8KmXtTe0NIdkSOWp96RYf90gd2+Iq7b9OWUW03NWJAOUw2FSowxJ6Exm5vxoJlcDRZOjxOMhAkFURmjF6FyG8AAgBTAAAESQXSAAMAKQAAYREzESciJgI1NBI2MzIeAhcHLgMjIgYGFRQWFjMyPgI3Fw4DAiR5OKHug4PuoV+iflMQ9QkpO04wWXc9PXdZME88KQn1D1R+owXS+i6tjwEBqqwBAo8zXoZTKCxGMhtdo2lno14cM0osJ1WHYTQABQAYAAAEYAXSAAMABwALAA8AEwAAQQEHCQIhATcRIREFFSE1ARUhNQEuAU66/lYB5AFNARf+Uwn++QI6/IUDe/yFBdL89XwDh/z4Awj8ecT88QMPGKOj/uCjowADAF0AAASjBecAGwAnACsAAHc1MjYnAyY2NjMyFhYXByYmIyIGBhcTFg4DBzUhMjY1NTMVFAYjATUhFV1UVQQcB3nekn7Jfw/2DHFfT2kyAhUCPWRzaCEDEyIf8peX/OgDKLAwVlUCcZXdeWW5fR5ocT9zTv2jSF41GQaw4B8iOjWQlgKLuLgAAgBg/+sE3QXnAA8AHwAARSIkAjU0EiQzMgQSFRQCBCcyNjY1NCYmIyIGBhUUFhYCn7X+/4mKAQC1tAEBiYj+/7Vii0lJi2JjiklIixW2AVbx8QFWuLj+qvHw/qm234DyrK3zgYHzrazygAAAAQBSAAACvwXSAAcAAEERIREjBTUlAr/++Qj+ogFRBdL6LgTh9fvrAAEAdAAABHoF5wAfAABzNQE+AjU0JiYjIgYGFSM0NjYzMhYWFRQGBgcBFSEVegIKSmU1QXBKTXI+/IHllpXjf0Gdif7qApDCAfVJc29CSGk4P3VRkdd3ccWAV6G/gv7vCd4AAQBl/+sErAXnADQAAEUiJiYnIR4CMzI2NjU0JiYjIzUzMjY2NTQmJiMiBgYHIz4CMzIWFhUUBgcVHgIVFAYGAoeh9IoDAQoDSXxPUn1HSYhfg4NPeEM7a0hIdUYC/wKI6ZOU3nyVemeRS473FXLHgkRkNTlmRERoOs42YUFBYDY0YEN/wm5vu3N9qxsKDmGTXH7FcQAAAgBgAAAE7wXSAAkADwAAUzUBMxEjARUhFQERNxEzEWACgq5o/kcDgP4/A/wBItMD3f7Z/VsK2v7eAWJgBBD6LgAAAQBg/+wEfQXSACYAAEUiJiYnIR4CMzI2NjU0JiYjIgYHJxMhFSEDMzY2MzIeAhUUBgYCZ5PniAUBAwRHc0ZRfUZIfVNMhiTyRgNs/XUoBy6aW2WtgEeI8BRvxX5AYjhKglVWhUs7Mh8DFd/+dDRASYa1bJXmhAAAAgBg/+sErwXnACIAMwAARSImJgI1NBI2NjMyFhYXISYmIyIGBhUzPgIzMhYWFRQGBicyNjY1NCYmIyIOAhUUFhYCl3DNnlxQl9iIjNmFD/79FH9japFLCSRwjk+F1HuH8aFQfklHfVA7Zk0rSX4VTqsBFMa+ASvSbm2+eVdqe+ObPlovfd2Ok+eF2U2EUVGCTC1QaDtPg08AAAEASwAABEAF0gAHAABzATUhNSEVAbECe/0fA/X9hQTqCODl+xMAAwBg/+sErgXnAB8ALwA/AABFIiYmNTQ2Njc1JiY1NDY2MzIWFhUUBgcVHgIVFAYGJzI2NjU0JiYjIgYGFRQWFhMyNjY1NCYmIyIGBhUUFhYCh6L4jVSQW3eSgOCRj+GBk3ZakVSN+aFUfUVIflBRfkhFfVVFaz48bEZHbDs8bBVtvXpfn2kOBxm4e3S0aGi0dHu4GQcOap5fer1tzTtpRkdvPz9uSEZpOwKqN2RBQWE2NmFBQWM4AAIAYP/qBK8F6gAiADMAAEUiJiYnIRYWMzI2NjUjDgIjIiYmNTQ2NhcyFhYSFRQCBgYDMj4CNTQmJiMiBgYVFBYWAmiM2YYPAQQUfmRqkUsIJHCNUIXVe4jyoHDLnlxQl9h6O2dMLEl9UE9/SUd9Fm6/elhsfOOcPlkwft2Nk+mFAlCq/u3Gvv7U024C5S1QaDtPgk5MhFFQgkwAAAMAYP/rBN0F5wADABMAIwAAZScBFwEiJAI1NBIkMzIEEhUUAgQnMjY2NTQmJiMiBgYVFBYWAcd9Aip//qy1/v+JigEAtbQBAYmI/v+1YotJSYtiY4pJSIujPARSO/r1tgFW8fEBVri4/qrx8P6ptt+A8qyt84GB862s8oAAAAEAbwAAArAF0gAOAABhERcOAiM1MzI2NjczEQGpEh5jgUoSUohfE+MEiQ4gLxrUOmpI+i4AAAEAZf/rBKsF0gAiAABFIiYmJyEeAjMyNjY1NCYmIyM1ATUhNSEVATU2FhYVFAYGAoec9I0FAQsFSnxNUXxHRoxroAFm/Y4Duv4bqvWEjfcVb8eFRWM1Om9PSHRGtwFxCN/G/hg2E2nMgonOdAAAAgBgAAAE7wXSAAcADQAAUzUBIQEVIRUBETcRMxFgAlEBBf27A37+PwX2ASLTA938NAra/t4BYWEB4PxeAAACAGD/6wRuBdIAFgAmAABFIiYmNTQ2NwEhASM+AjMyFhYVFAYGJzI2NjU0JiYjIgYGFRQWFgJqk+yLYWoBVgEV/h85FFJ0SorPdYbomE53RUV3Tk14RUV4FXzimXLsnQH1/UcmRSxy0Y6U4X/XSX9RUn5IR35RUoBJAAIAYAAABG4F5wAWACYAAEEyFhYVFAYHASEBMw4CIyImJjU0NjYXIgYGFRQWFjMyNjY1NCYmAmOU7Ithav6q/usB4TkVUXRKidB1heqXTXlFRXlNTXhFRXgF53zimXLsnf4LArkmRSxy0Y6U4X/XSX9RUX9IR39QUoBJAAACAGn/6wTDBecADwAfAABFIiYCNTQSNjMyFhIVFAIGJzI2NjU0JiYjIgYGFRQWFgKWtfiAgfi0tPmAf/m1YoRERIRiYYVERIUVtgFX8PEBV7e4/qrx8P6ptt9886+x831987Gv83wAAAIAwwAABJEF0gADAAsAAHM1IRUBESERIwU1JcMDzv6//vkI/qIBUdraBdL6LgTh9fvrAP//AJQAAASaBecEBgEqIAD//wBu/+sEtQXnBAYBKwkA//8ATgAABN0F0gQGASzuAP//AIT/7ASgBdIEBgEtJAD//wBv/+sEvQXnBAYBLg4A//8AmwAABJAF0gQGAS9QAP//AG//6wS9BecEBgEwDgD//wBv/+oEvQXqBAYBMQ4AAAMAaf/rBMMF5wADABMAIwAAZScBFwEiJgI1NBI2MzIWEhUUAgYnMjY2NTQmJiMiBgYVFBYWAb9+AiqA/qu1+ICB+LS0+YB/+bVihEREhGJhhUREhaM8BFI7+vW2AVfw8QFXt7j+qvHw/qm233zzr7HzfX3zsa/zfAAAAgDDAAAEkQXSAAMAEgAAczUhFSERFw4CIzUzMjY2NzMRwwPO/awSHmSAShJSh18U49raBIkOIC8a1DpqSPou//8AZP/rBKoF0gQGATT/AP//AE4AAATdBdIEBgE17gD//wCP/+sEnAXSBAYBNi8A//8AjwAABJwF5wQGATcvAP//AE/+kwGtAN4EBwGu/7/7DP//AHb/7wG1ASwEBgG/4gD//wB2/+8BtQQgBCYBv+IAAAcBv//iAvT//wB2ALUBtQTnBCcBv//iAMcABwG//+IDu///AE/+kwHJBCAEJwGu/7/7DAAHAb//9wL0//8A0P7mAsEGKgQGAYQjAP//AF/+5gJQBioEBgGFGQAAAwA2/uYCwQYqABMAJwArAABTNTI2NTU0PgIzFSYGFRUUDgIBIi4CNTU0JiM1Mh4CFRUUFjMBNTMVNnhdOnCjaXtXIV6uAf9po3A6XXiMrl4hV3v9deICd4hlc8F6nVckygFpdPM4ZU8u/G8jV516wXJmiC5QZjfyc2oCYfHxAAADAF/+5gLpBioAEwAnACsAAEEiLgI1NTQmIzUyHgIVFRQWMwE1MjY1NTQ+AjMVBgYVFRQOAgEHNRcC6YuuXiJVfGmjcDled/12fFUiXq6Ld145cKMCIeLiAncuT2U483NpyiRXnXrBc2X758hqc/I3ZlAuiAFlcsF6nVcjAyoB8QH//wD5/uYCwQYqBAYBhkEA//8AX/7mAicGKgQGAYj7AP//AND/RwLBBosEBgGEI2H//wBf/0cCUAaLBAYBhRlh//8ANv9HAsEGiwYGAU8AYf//AF//RwLpBosGBgFQAGH//wD5/0cCwQaLBAYBhkFh//8AX/9HAicGiwQGAYj7Yf//AUYB/APjAtIEBwGaAL4AAP//AUYCfQPjA1MEBwGaAL4Agf//AKUAHASGBIMEBgHKAQD//wClABwEhQSDBAYBy9QA//8ApQA9BIYEkAQGAczrAP//AKUAPQSGBJAEBgHN6wD//wC0APgEeAOlBAYBzusA//8AtAAdBHgEfwQGAc/rAP//AJ8AVQSLBEIEBgHQ6gD//wCcAFQEkQRKBAYB0eoA//8AqQAmBIMEeAQGAdLqAP//AKUAPQSGBHQEBgHT6wD//wCFAJwEpwQDBAYB1OoA//8AggF9BKkDKgQGAdXqAP//AP0CjAQsBdIEBwHnAHIAAP//AKUAtgSGBR0EBwHKAAEAmv//AKUAtgSFBR0EBwHL/9QAmv//AKUAwASGBRMEBwHM/+sAg///AKUAwASGBRMEBwHN/+sAg///ALQBkwR4BEAEBwHO/+sAm///ALQAuAR4BRoEBwHP/+sAm///AJ8A8ASLBN0EBwHQ/+oAm///AJwA7gSRBOUEBwHR/+oAm///AKkAwQSDBRMEBwHS/+oAm///AKUAzgSGBQUEBwHT/+sAkf//AIUBNgSnBJ0EBwHU/+oAmv//AIICEwSpA8AEBwHV/+oAlv//AKkA7wSCBOMEBgHo9AAAAQBT/+sFNgXjAEAAAEUiJiY1NDY2NyU+AjU0JiMiBgYVFBYWFwEhAS4CNTQ2NjMyFhYVFAYGBwUGBhUUFhYzMj4CNTMUBgYHBwYGAj2X3HdGg1oBCR81IFFHMEkoL1c7Arv+5f29SHdHYbB1dKlcMFk9/tJHRD1sRlSef0vgO2I6Pk7VFW67dVmIdkC1FjVAJTpQJ0UuMWBsRfzNAplVlZpaaaRfXJpeRHdoLdw0Yj49XjVKiLpxhs2TLzBHRQAAAQBL/l4DUQRQAAUAAEETITUhAwHahP3tAwad/l4FFd36DgAAAgCV/+8B1wXSAAMADwAAUwMhAwMiJjU0NjMyFhUUBr0UARkUeEVcXEVGW1sB0AQC+/7+H1lERFlZRERZAP//AJX/7wRDBdIEJgF6AAAABwF6AmwAAAACAJX+hwHZBGgAAwAPAABTEzMTAyImNTQ2MzIWFRQGqhTzE45FXFxFRl1d/ocD//wBBKVaREVZWUVEWv//AJX/7wZpBecEJgF6AAAABwF+AmwAAAACAEz/7wP9BecAIQAtAABBNTQ2Njc2NjU0JiYjIgYGByM+AjMyFhYVFAYHDgIVFQMiJjU0NjMyFhUUBgGLMV1CRlY3Xzs6Yj0D/gN/1YSL1HdxZD1OJHZFXFxFRltbAcEjfY1WKCxvSjtVMDFfSIu/ZGOzeXquPiVGXUof/i5ZRERZWUREWQD//wBM/+8IWwXnBCYBfgAAAAcBfgRdAAD//wBM/+8GNAXnBCYBfgAAAAcBegRdAAAAAgBg/moEEQRhACEALQAAQRUUBgYHBgYVFBYWMzI2NjczDgIjIiYmNTQ2Nz4CNTUTMhYVFAYjIiY1NDYC0zFeQkZVNl88OmI8A/4DftWEi9V3cWU9TSV1RltbRkVcXAKQJHyOVSksb0o6Vi8wYEeKwGNis3l6rj4mRV1KIAHRWEREWlpERFgAAAMATP/vA+0F5gAhACUAMQAAQTU0NjY3NjY1NCYmIyIGBgcjPgIzMhYWFRQGBw4CFRUjAzMDAyImNTQ2MzIWFRQGAaIdTEVRSjtfNjRePgT7BX7PfovRdYNkRkgXvy/KDjBDXV1DQ1xcAbMQWJFzKzR8VUBYLSxaRoi5XWW0eYS+PixIWEUQAm39k/48XEJDXFxDQlwAAAMAYP5zBAEEagAhACUAMQAAQRUUBgYHBgYVFBYWMzI2NjczDgIjIiYmNTQ2Nz4CNTUzEyMTEzIWFRQGIyImNTQ2AqsdTEVRSjtfNjRePgT7BH/Of4rSdYNkR0cXvy/LDzBDXV1DQ1xcAqYQWJBzLDN9VT9ZLSxbRYi4XmW1eIS+PixIWEUQ/ZMCbQHEXEJDXFxDQlwAAAEArf7mAp4GKgAQAABTNBISNzMGAgIVFBISFyMmAq1Bckr0SGo4MWhR9HyBAlymAWcBSXiZ/rD+speH/vP+0rTRAcMAAQBG/uYCNwYqABAAAFM2EhI1NAICJzMWEhIVFAIHRlNnMDhpSfRKckGCe/7mtwEuAQ2ElwFOAVCZeP63/pmm5P49zwABALj+5gJ/BioABwAAUxEhFSMRMxW4AcfMzP7mB0TL+lLLAAACALj+5gJ/BioAAwALAABBFSE1AxEhFSMRMxUCf/63fgHHzMwC68bG+/sHRMv6UssAAAEAZf7mAiwGKgAHAABTNTMRIzUhEWXMzAHH/ubLBa7L+LwAAAIAZf7mAiwGKgADAAsAAEEVITUDNTMRIzUhEQGw/rYBzMwBxwLrxsb7+8sFrsv4vAAAAwCI/uYDLwYqABMAJwArAABTNTI2NTU0PgIzFSYGFRUUDgIBIi4CNTU0JiM1Mh4CFRUUFjMBNTMViHxhPXaqbX9ZJGK2AhRtqnY9YXyTtmIkWX/9We4Cd4hlc8F6nVckygFpdPM4ZU8u/G8jV516wXJmiC5QZjfyc2oCYfHxAAADAGX+5gMMBioAEwAnACsAAEEiLgI1NTQmIzUyHgIVFRQWMwE1MjY1NTQ+AjMVBgYVFRQOAgEHNRcDDJK3YiRYgG2qdj1ie/1ZgFgkYreSfGE9dqoCOu7uAncuT2U483NpyiRXnXrBc2X758hqc/I3ZlAuiAFlcsF6nVcjAyoB8QEAAgBg/l4HnQW8AEkAWQAAQSIkJgI1NBI2JDMyBBYSFRQOAiMiJiYnIwYGIyImJjU0NjYzMhYXMzUzERQWMzI2NjU0LgIjIgQGAhUUEhYEMzI2NjcXDgIDMjY2NTQmJiMiBgYVFBYWBB3i/p74gYD0AV/g1AFP63wqXphuRHVNCQYblXWHv2NvxHxiih0IvzQzQk4iV6z/p6/+8bthYb8BFbRVmXsmRC+WuJVWbzY5blFObzo0bf5ef/IBXd3WAV36hoLp/sq1etSiXCdMNkdgguKRkd19SDFh/WQ3QVavhpHzsmFlwf7trrD+7b1iGiUPuxUsHQKCRoplZn46SYBVWI1QAP//AK3/RwKeBosGBgGEAGH//wBG/0cCNwaLBgYBhQBh//8AuP9HAn8GiwYGAYYAYf//AGX/RwIsBosGBgGIAGH//wCI/0cDLwaLBgYBigBh//8AZf9HAwwGiwYGAYsAYf//AGD/OgedBpgGBwGMAAAA3AAEABQAAAUEBdIAAwAHAAsADwAAYRMzAwE3IQcBEzMDATchBwKz9sj0/JciBHki/Bz0yPT++iIEdyAF0vouAYLIyP5+BdL6LgOHyckABgB8/+sFegTtABMAIwAnACsALwAzAABFIi4CNTQ+AjMyHgIXDgMnMjY2NTQmJiMiBgYVFBYWASc3FwMnNxcFJzcXAyc3FwL3fdynXV2n3H1926heAQFeqNt9d8JycsJ3d8Nzc8MCK4LKh4fKgs/7hYPMhobMg88UX6zkhYXkql9fquSFheWrX7N5zHx+zHd3zH58zHkC+IfPiPuGzoXLiIjLhQLezojPAAABABz/IALfBhgAAwAAQQEjAQLf/iDjAeAGGPkIBvgAAAEA8P4gAeAHsgADAABBESMRAeDwB7L2bgmSAAACAMj+6AGyBdIAAwAHAABTMxEjExEjEcjq6urqAZr9Tgbq/VECrwAAAQAc/yAC3wYYAAMAAEUBMwEB/P4g4wHg4Ab4+QgAAQCIAfwDJQLSAAMAAEEVITUDJf1jAtLW1gABAAAB/AQAAtIAAwAAQRUhNQQA/AAC0tbWAAEATQIuBN0DBAADAABBFSE1BN37cAME1tYAAQAAAfwIAALSAAMAAEEVITUIAPgAAtLW1v//AAAB/AgAAtIGBgGdAAAAAQC4AQ8DOAOPAA8AAEEiJiY1NDY2MzIWFhUUBgYB+FiSVlaSWFmRVlaRAQ9WklhZkVZWkVlYklYAAAEA3wHnAxICvQADAABBFSE1AxL9zQK91tYAAQEXAQwDMQOYAAIAAEERAQEXAhoBDAKM/roAAAIAjACoBCwD+gAOABIAAGUiJiY1NDY2MyEVIREhFSMRMxECR4fIbGzIhwGP/sMBPYnfqGa/hYS/ZaH98KEDUvyuAAIAmwCoBDsD+gAOABIAAGUhNSERITUhMhYWFRQGBiEjETMCgP5yAT3+wwGOicZsbMb+cuDgqKECEKFmvoSFv2YDUgD//wCIAn0DJQNTBgcBmgAAAIH//wAAAn0EAANTBgcBmwAAAIH//wBNAqkE3QN/BgYBnAB7//8AAAJ9CAADUwYHAZ0AAACB//8AuAGpAzgEKQYHAZ8AAACa//8A3wJ+AxIDVAYHAaAAAACX//8BFwGjAzEELwYHAaEAAACX//8AjAFABCwEkgYHAaIAAACY//8AmwFABDsEkgYHAaMAAACYAAEAkAOHAe4F0gADAABTEzMDkKm1VgOHAkv9tQABAJADhwHuBdIAAwAAUxMhA5BWAQipA4cCS/21AAABAMIDhQG+BdIAAwAAUwMzA90b/BsDhQJN/bP//wDCA4UDTAXSBCYBrwAAAAcBrwGOAAD//wCQA4cDlgXSBCYBrQAAAAcBrQGoAAD//wCQA4cDjAXSBCYBrgAAAAcBrgGdAAD//wBm/pMDYgDeBCcBrv/X+wwABwGuAXT7DP//AGb+lAHFAN8EBwGu/9f7DQABAEgDhwGmBdIAAwAAQSMDIQGmtakBCAOHAkv//wBIA4cDRAXSBCYBtQAAAAcBtQGdAAAAAQBqA58BmAXSAAMAAFMTMwNqNfl7A58CM/3N//8AagOfA5cF0gQmAbcAAAAHAbcB/wAA//8AagOfBZYF0gQmAbcAAAAnAbcB/wAAAAcBtwP+AAD//wBqA58HlgXSBCYBtwAAACcBtwH/AAAAJwG3A/4AAAAHAbcF/QAAAAEAagOfAZgF0gADAABBIwMzAZize/kDnwIzAP//AGoDnwOXBdIEJgG7AAAABwG7Af8AAP//AGoDnwWWBdIEJgG7AAAAJwG7Af8AAAAHAbsD/gAA//8Aav6TAckA3gQHAa7/2vsMAAEAlP/vAdMBLAALAABFIiY1NDYzMhYVFAYBNENdXUNCXV0RXEJDXFxDQlz//wCU/+8GoQEsBCYBvwAAACcBvwJnAAAABwG/BM4AAP//AJT/7wQ6ASwEJgG/AAAABwG/AmcAAP//AJT/7wHTBCAGJgG/AAAABwG/AAAC9P//AJQA0AHTBQEGJwG/AAAA4QAHAb8AAAPV//8Aav6TAeUEIAQnAa7/2vsMAAcBvwASAvT//wCUAiUB0wNiBgcBvwAAAjYAAQBWAJAC+QQyAAUAAGUBASEBAQHf/ncBiQEa/n0Bg5AB0QHR/i/+LwAAAQBEAJAC6AQyAAUAAHcBASEBAUQBg/59ARoBiv52kAHRAdH+L/4v//8AVgCQBLkEMgQmAcYAAAAHAcYBwAAA//8ARACQBKcEMgQmAccAAAAHAccBwAAAAAEApAAcBIUEgwAJAABTNQERATcVJwEVpAPh/T0ICALDAejNAc7+//7PDiEN/tD/AAEA0QAcBLIEgwAJAABBATUBBzUXAREBBLL8HwLFCQn9OwPhAej+NP8BMA0hDgExAQH+MgACALoAPQSbBJAAAwANAABlITUhATUBFQU3FScFFQSb/B8D4fwfA+H9ZAgIApw92AGDzQEr2bUPIw622AACALoAPQSbBJAAAwANAAB3NSEVEQE1JQc1FyU1AboD4fwfAp4JCf1iA+E92NgCW/7W2LYOIw+12f7VAAACAMkA+ASOA6UAAwAHAABTNSEVATUhFckDxfw7A8UCyN3d/jDf3wAAAwDJAB0EjgR/AAMABwALAABlATMBATUhFQE1IRUBZAG60v5G/pMDxfw7A8UdBGL7ngKr3d3+MN/fAAIAtQBVBKEEQgADAAcAAGURMxEBNSEVAjvg/ZoD7FUD7fwTAYzV1QACALIAVASnBEoAAwAHAABlATcBBScBFwQF/K2iA1P8raIDU6JUA1Kk/KuhoQNVpAADAL4AJgSZBHgAAwAPABsAAEEVITUBIiY1NDYzMhYVFAYDBiY1NDYzMhYVFAYEmfwlAe1CXV1CQVxcQUJdXUJBXFwCu9nZ/WtdQ0BcXEBDXQMWAV1DQVxcQUNdAAMAugA9BJsEdAADAAcACwAAdzUhFQE1IRUBETMRugPh/B8D4f2g4D3Y2AJX09P+9ALs/RQAAAIAmgCcBL0EAwAbADcAAFMmNjYzMhYXFhYzMjYnMxYGBiMiJicmJiMiBhcDJjY2MzIWFxYWMzI2JzMWBgYjIiYnJiYjIgYXmwFRildKd0wwQiQ7QQHRAlKNWEV5UDE6JThFAdEBUYpXSndMMkEjO0EB0QJSjFlGeVEwOiQ5RAECiYSnTzw+KCVWUoCpUjdDKSBMV/40hKZOOz8pI1ZSgKlSOEIoIExVAAEAmAF9BL4DKgAbAABTJjY2MzIWFxYWMzI2JzMWBgYjIiYnJiYjIgYXmwNOjVlHe1AvPCY4RAHRA1CMWEp9TTE4JjZHAgGhhK9WO0coJlRXg69WPkMqJE9c//8ApAC2BIUFHQYHAcoAAACa//8A0QC2BLIFHQYHAcsAAACa//8AugDABJsFEwYHAcwAAACD//8AugDABJsFEwYHAc0AAACD//8AyQGTBI4EQAYHAc4AAACb//8AyQC4BI4FGgYHAc8AAACb//8AtQDrBKEE2AYHAdAAAACW//8AsgDuBKcE5QYHAdEAAACb//8AvgDBBJkFEwYHAdIAAACb//8AugDOBJsFBQYHAdMAAACR//8AmgE2BL0EnQYHAdQAAACa//8AmAITBL4DwAYHAdUAAACWAAEA2AErBEoDAgAFAABBESE1IREDaf1vA3IBKwEC1f4pAAABAAD/MAPBAAAAAwAAYRUhNQPB/D/Q0AACAIsBhgPWBdIABQAJAABBAxEzEQMBNSEVAeMs8yz+DQNLAYYBjwK9/UP+cQJdwsIAAAMAiwAAA9YF0gAFAAkADQAAYQMRMxEDATUhFQE1IRUB4yzzLP4NA0v8tQNLAY8EQ/u9/nECKcHBAcTBwQAAAgBEAy4DigWrAAMACwAAQTMVIwEBMwEjAzMDAc00NP53ATDmATDU1g7VBT1O/j8Cff2DAd7+IgABAIsCjAO5BdIAEQAAQRMHJyUlNxcDMwM3FwUFBycTAcsR+VgBCf73WPkRrxD4V/74AQhX+BACjAEnopiFhZqiASf+2aKahYWYov7ZAAABALUA7wSOBOMAFwAAZRMXBSclFSU3BQcDMwMnJRcFNQUHJTcTAjkSSf6JaAGV/mtpAXZJEtERSgF2af5sAZRo/olKEe8BviH6tcxTzrT7IgG+/kIi+7TOU8y1+iH+QgAEAFsBWgTnBeYAEwAjACcAPQAAQSIuAjU0PgIzMh4CFRQOAicyNjY1NCYmIyIGBhUUFhY3JzMXIREhMhYWFRQGBiMjNTMyNjU0JiMjEQKheNOgW1ug03h506BaWqDTeXjEdXXEeHfFdXXF4niOfv4uAQQyVTU3WDSvlR8wMB5cAVpboNN4eNOgW1ug03h406BblXXEeHjEdXXEeHjEdaj5+QIYKU85OVIqYSooKST+TgAAAwCi/+kGogXpAB8AMwBHAABBNDY2MzIWFhcjJiYjIgYGFRQWFjMyNjczDgIjIiYmASIkJgI1NBI2JDMyBBYSFRQCBgQnMj4CNTQuAiMiDgIVFB4CAgZxv3Nmq28MyAxxRz5nPz9nPkdmDcgMa6Vmc79xAZyf/urUd3fUARafnwEW1Hd31P7qn3PImVVVmchzcsmYVlaYyQLodL5xWJZgP1A9Zz8/Zj5QPl+YV3G+/XR31AEWn58BFtR3d9T+6p+f/urUd9dWmMhzc8iYVlaYyHNzyJhWAAIAcgMiAywF3QAPAB8AAEEiJiY1NDY2MzIWFhUUBgYnPgI1NCYmIyIGBhUUFhYB0GCfX1+fYGCeXl6eYC1LLCxLLS1MLCxMAyJen2Bgn19fn2Bgn164ASxKLi5KLCxKLi1LLAACADoCiAM8BewAIwAyAABBIiYmNTQ2Njc+AjU1NCYjIgYHJz4CMzIeAhURIzUjBgYnMjY2NTUOAgcGBhUUFgFkVYdOYZpXT2ArTkpLWg7HFWubYEWCaD7OBx5+MD9cMg1ETyBGWVMCiDlwU15qMQgIDRscBDc/PCwbTWo3IURtTP3KdTlMmS1LLl0JEAsECjU1MTYAAgBBAocDmAXsAA8AHwAAQSImJjU0NjYzMhYWFRQGBicyNjY1NCYmIyIGBhUUFhYB7YLBaWnBgoK/amq/gkVdMC9eRUVeLy9eAoduw4GDw21tw4OBxG2sRHZMTXdERHdNTHZEAAIARwLoAR8HLgADAA8AAFMRMxEDIiY1NDYzMhYVFAZQxWIsQEAsLEBAAugDGPzoA3I/KypAPyssPgABAE8C6ALyBggAFAAAQREjETMVMzY2MzIWFREjETQmIyIGARPEuwgZdFNyjsRKP0BSBMb+IgMYgj9Lk4T99wHnR05TAAIAUQAABC8F0gAMABAAAEEhESMiJiY1NDY2MyEDETMRBCL+eVWi4HNz4KIB3NPgBP/9KXrVh4bTe/ouBdL6LgACAJAAAARtBdIADAAQAABTNSEyFhYVFAYGIyMRAyMRM50B3KLfc3Pfola0398E/9N704aH1XoC1/sBBdIAAAIAYP7TBB4F5wA+AFAAAEEiJiYnNxYWMzI2NTQmJiclLgI1NDY2NzcmJjU0NjMyFhcHJiYjIgYVFBYWFwUeAhUUBgYHBx4CFRQGBgMWNjY3NiYmJycmBgYHBhYWFwIze7ZsEOEPYV5SYSpEKP7yRWc4O2hEAU5Q27e1yxzdE1NWUVksRyoBDUVkNjxoQgI5RyBqvAUaSjkDAhk6L/8bRzcCAxw9Lf7TUplpI05YRUItPy0Rfx9fd0BDaj8DAzaFXJ+2sqAjUVVJQC5BLxJ+IF5xP0JrQQUEIlhmNmeZUwK2DRRBNCNBOBR6DhVANSVEOBUAAwBUAMgHVgQrACoAPgBSAABBNhYWFxYWFzY2NzY2MzIWFhUUBgYjIiYmJyYmJwYGBw4CIyImJjU0NjYDFBYWMzI2NzY2NyYmJyYmIyIGBgU2JiYjIgYHBgYHFhYXFhYzMjY2Ag5VjHMtFiIQDh4WQsSAesd2dsd6VY9zLBYhDg8kEytzj1Z6yXd3yVU4XjlBbjIdKg8NMRgsc0I5XjgFLAE3XTlEcywbLgsRKRsxb0I5XTcEKgEwSysUJRMSIRVAaXXEd3jFdTBMKRQmEhInEyhMMXXFeHfFdf5POFw2OS8aMxUROhYqPTZbNzdbNj4qGzcOGTAZLjo2XAAAAgBEA24C0QXsACAALQAAQSImNTQ2Njc2NjU1NCYjIgYHJz4CMzIWFhURIzUjBgYnMjY1NQYGBwYGFRQWATBmhkV4TVtWOTMwQwq+D1ODWFmPVMUGHWsOPVQXTh87NzkDbllcQ1IpBQYRHQQdIB0eFzJSMTVbO/5XWDIwhjUsOAgMBAckGx0eAAIAbANwAzIGrwAUACAAAEEiJicjFSMRMxEzNjYzMhYWFRQGBicyNjU0JiMiBhUUFgITU2cWCM/RBRRnWEuCUE6CmEVLS0VETU0DcEEuZwM3/sYuSUKMcWuMRqFUSElVVUlHVQABAE4DbAL7BewAHwAAQSImJjU0NjYzMhYWFwcuAiMiBhUUFjMyNjY3Fw4CAbZwoVdXoXBbilUKwAciNSRFT09FJTYiBsALVIkDbFGQX2CPUThlRSEhLhdSUE9VGi8gIEVoOQAAAgBOA3ADFAavABQAIAAAQSImJjU0NjYzMhYXMxEzESM1IwYGJzI2NTQmIyIGFRQWAW1Pg01RgkpYZxMF0s8IF2cJRUxMRUVKSgNwRo1qcYxCSS4BOvzJZy9AoVVHSVVVSUhUAAEATgNtAwgF7AAiAABBIiYmNTQ2NjMyFhYVFSE1IQc0JiMiBgYVFRQWMzI2NxcGBgG4caJXV59rZZxY/ZACDGNKRi9CI1dHM0QOuhukA21Mj2RgkFBMjmQwdBo8RB84KFRCQh8bIE9fAAACACcDeAIjBtkADwATAABTETQ2MzIWFwcmJiMiBhURExUhNaGHaC5RFCUNIxEpIpP+IgN4AoFwcA4FlgMFHRf9dAJtmZkAAgBOAoMDFwXsACIALgAAQSImJic3FhYzMjY1NSMGBiMiJiY1NDY2MzIWFzM1MxEUBgYDMjY1NCYjIgYVFBYBsFqKWA21C007SVASFWJSToJPUYNLVmkVB89coWNETEtFRkpLAoMpSzIhHB0yM20tNj2EbHGMQkcwcP2lVXY8AZJQSElUVUhIUAAAAQBsA3gDFQavABUAAEERIxEzESM2NjMyFhYVESMRNCYjIgYBPdHMCxtyXktyQNJFOztLBNr+ngM3/plHXTtpRP50AWEyNzgAAgBoA3gBQQbrAAMADwAAUxEzEQMiJjU0NjMyFhUUBmzRaSxAQCwtQEADeAJt/ZMCsTkoKTg4KSg5AAL/+AKRAUIG6wAMABgAAFMzERQGBiMjNTMyNjUTIiY1NDYzMhYVFAZs0kmBViYYMippLUBALSxBQQXl/XtQWiWbGhwCxzkoKDk4KSg5AAMAbAN4Ax4GrwAGAAoADgAAQTUzNzMBIwERMxEzJzcBASgg3e/+zzj+wdHvy4oBMwQS+tn+vf7WAzf8yfuW/m8AAAEAbAN4AT0GrwADAABBESMRAT3RBq/8yQM3AAABAGwDeASVBewAJgAAUxEzFyM2NjMyFhYXIz4CMzIWFREjETQmIyIGFREjETQmIyIGFRFsvw4QGXxJNEs2EhkSTGU2ZoHSPTA0Pco7MTJAA3gCbadfTyVUR0dUJXFg/l0BbyswMSr+kQFwKjAxK/6SAAABAGwDeAMVBewAFQAAQREjETMXIzY2MzIWFhURIxE0JiMiBgE90cQEBxtyXktyQNJFOztLBNr+ngJtnUddO2lE/nQBYTI3OAACAE4DbQMbBewADwAdAABBIiYmNTQ2NjMyFhYVFAYGJzI2NTQmJiMiBgYVFBYBtW+hV1ehb2+gV1ahb0VLIkAuLkEiTANtUY9fX5BRUZBfX49RnFlLM0gnJ0gzS1kAAgBsApEDMgXsABQAIAAAUxEzFTM2NjMyFhYVFAYGIyImJyMREzI2NTQmIyIGFRQWbM8IFGVZS4JQToJPU2cWBo1FS0tFRE1NApEDVHAuSUKMcWuMRkEv/rEBgFRISVVVSUdVAAIATgKRAxQF7AAUACAAAEEjESMGBiMiJiY1NDY2MzIWFzM1MwEyNjU0JiMiBhUUFgMU0gUWZ1NPg01RgkpXZxQIz/6iRUxMRUVKSgKRAU8vQUaNanGMQkgvcP4sVUdJVVVJSFQAAAEAbAN4AigF7QASAABTETMVMzY2MzIWFxUmJiMiBhURbMsIFV07EB0PDzISQlYDeAJtdkE9BQS0BgVBNv60AAABAFADbQLdBewAKgAAQSImJzceAjMyNjU0JicnJiY1NDYzMhYXBy4CIyIGFRQWFxcWFhUUBgYBknypHZ0LMkQlN0IsMH9rZ6iMepIgkAswPSAsQCcyiGpnVpUDbVFLNhYfERoXExoIFRJZR19nRT8+EhkMGBcQHwcUEFRDQWAzAAIAJwNtAewGdgAPABMAAFMzERQWMzI2NxcGBgcmJjUBFSE1hdEjHAwlBx8fQyNlfQFT/k8Gdv3CFxMGApYICgEBV2IBvpmZAAEAbANxAxUF5QAVAABBIiYmNREzERQWMzI2NREzESMnMwYGAWlLcz/RRTs8StLEBQcacwNxO2lEAYz+njE3NzEBYv2TnEdcAAEALwN4AzUF5QANAABBATMTFhYXIzY2NxMzAQE3/vjddBgfECQRHhdy2v73A3gCbf7ZPYBOTYI8ASf9kwAAAQApA3gEgQXlACMAAFMDMxcWFhcjNjY3NzMXFhYXIzY2NzczAyMnLgInMw4CBwf809s9EiEMFA4lFEW7QhMlDhMLIBE+39XXVQsVFAojCRQVC1UDeAJt0UCQWVeSQNHRQo9YU5ZA0f2T1x9WWSAgWlYe1wABADMDeAMSBeUAHAAAUwEVATMXFhYXIz4CNzczATUBIycmJiczBgYHBzMBF/723kAhMBlLEyEkFkPa/vABGtxRIzAbTR4oI08DeAGVrQGFVy5pNCdFQB9X/nus/mxrMGg1P14wawABAC8CjAM6BeUAGwAAUzcXFhY2NjU3ATMTFhYXIzY2NxMzAQ4CIyImYzUXHDQoFgH+8d10GBgQKBEiGHzb/s4XSG5PKEkCopUBDgIPGw8YAm7+2T6ATVB/PAEn/VgzUC4MAAEAawN4AswF5QALAABTNQE1ITUhFQEVIRVrAVr+tAJF/sABTgN4cwFVBKGA/rcEoAAAAgBWA20DbQa5AAsAFwAAQSImNTQ2MzIWFRQGJzI2NTQmIyIGFRQWAeK70dG7utHQu1VaWlVVW1oDbd7HyN/fyMferH96e4KDenmAAAMAVgNtA20GuQALABcAGwAAQSImNTQ2MzIWFRQGJzI2NTQmIyIGFRQWBycBFwHiu9HRu7rR0LtVWlpVVVtaPksBblADbd7HyN/fyMferH96e4KDenmARSACYBwAAQBeA3gCDgavAAcAAEERIxEjBzU3Ag7TB9bTBq/8yQKCfbV9AAABAGEDeAIBBq4ADQAAQREXDgIjNTMyNjczEQEtDRRIVCkFUIEXswN4AlkGHyUQp1I+/MoAAQBeA3gDJga5ABwAAFM1AT4CNTQmIyIGFSM0NjMyFhUUDgIHBxUhFWoBWyk6HVE+QE7KvpqgvhU4alV4AZYDeJcBAh8xMBwxOTo0fpKKcCVITVY0VQaoAAEAXANtA0QGuQAtAABBIiYmJzMWFjMyNjU0JiMjNTMyNjU0JiMiBgcjPgIzMhYWFRQGBxUWFhUUBgYBzGimYQHWAVdDQ1VaS11dQlJKPT5UAcsBXJ9kZJlVaVNvcGCpA21EdksqMjUqLDaFNSopMTEnSnJAPmxERFoJBgxkS0hvPwABAFwDbQNGBq8AHwAAQSImJiczFhYzMjY1NCYjIzU3NSE1IRUFNTYWFhUUBgYBz2ymXwLWBVdBRVJaUm3Y/mcClf61bKZeZKkDbUR2SyoyOTIvPoCSBaqY6CUPNnFNUHQ+AAIAXAN4A2kGrwAJAA8AAFM1ATMVIwMVIRUFNTcRMxFcAY+UWPUCN/7BBcYEApsCEuD+1gecirNIAjz8yQAAAgBcA3gDaQavAAcADQAAUzUBMwEVIRUFNTcRMxFcAWLK/qcCOv7BCL4EApsCEv32B5yKskkBBv3/AAEAbwNtAz0GrwAhAABBIiYmJzMWFjMyNjU0JiMiBgcnEyEVIQczNjYzMhYWFRQGAdFmoFsBzwFWPEZZW0YqTBW9LAJU/lgYBRlrRlWFTckDbUJ0Siw0RTg6RSIdKAG9qsElMUR3ToGjAAACAFYDbQNGBrkAHwAsAABBIi4CNTQ2NjMyFhYXIyYmIyIGBhUzNjYzMhYWFRQGJzI2NTQmIyIGBhcWFgHbS4xuQGCxeWKWWgjSCUk1P1InBhyJUlWBSsmjRFpaRStJKgECWwNtLGCdcYbCakVzRiUjO2lFOUJDdUyDoaBHNTZHIDglNkYAAAIAVgNtAxwGrwAWACIAAEEiJiY1NDY3EzMBIz4CMzIWFhUUBgYnMjY1NCYjIgYVFBYBvV+kZDo17s/+0R8NOk4qV4ZMW59mRFhZQ0NZWQNtPn5dRX9BAST+lhEjFz1yUVmDR6BGNjVGRjU2RgAAAQBLA3gC9AavAAcAAFMBNSE1IRUBjQGL/jMCqf5zA3gCiQSqqv1zAAMAVgNtA04GuQAfACsANwAAQSImJjU0NjY3NSYmNTQ2NjMyFhYVFAYHFR4CFRQGBicyNjU0JiMiBhUUFhMyNjU0JiMiBhUUFgHSbaxjOGA7TGRanWJjm1tkTDlgOmOsbUVYWkNDWlhFO09POztOTgNtPmlCMlU5CAcNZURAZDo6ZEBEZQ0HBzpUM0JpPpI8Li06Oi0uPAFkNikpNTUpKDcAAAIAVgNrA0YGvQAgAC0AAEEiJiYnMxYWMzI2NjUjBgYjIiYmNTQ2NhcyHgIVFAYGAzI2NicmJiMiBhUUFgG8YZdaCNEKSzM+UigGHYhSVIJKWaVwTYtrP2CwdCxJKwIDWUJEWloDa0Z0RiUmPWtEOUJDdktVhU4CL2Kdb4TEawG2IDklNUVHNTVHAAIAVgN4AxwGugAWACIAAEEyFhYVFAYHAyMBMw4CIyImJjU0NjYXIgYVFBYzMjY1NCYBtl+jZDo17c8BKyMOOkwrV4dMXJ9mRFhZQ0JaWga6P3xeRX9C/t0BahIjFjxzUFqCSKFGNTZGRjY1RgAAAQCDAuoB6AbtAA8AAFM0NjY3MwYCFRQWFhcjJiaDKksxv0VLHT80v1JUBNRbxrZCgv7lfEeQp2xz+gAAAQBFAuoBqwbtAA8AAFM+AjU0AiczHgIVFAYHRTU/HEpGwDFLKlRSAupsp5BHfAEbgkK2xVx9+nMAAAEAjQLqAdAG7QAHAABTESEVIxEzFY0BQ3l5AuoEA5j9LpkAAAEAXQLqAaAG7QAHAABTNTMRIzUhEV15eQFDAuqZAtKY+/0AAAIAiwPTAw0GHwADAAcAAEERMxElNSEVAXas/mkCggPTAkz9tNWiogACAJIEFgMGBdkAAwAHAABTNSEVATUhFZICdP2MAnQFL6qq/ueqqgD//wBE/r4C0QE8BgcB9AAA+1D//wBs/sADMgH/BgcB9QAA+1D//wBO/rwC+wE8BgcB9gAA+1D//wBO/sADFAH/BgcB9wAA+1D//wBO/r0DCAE8BgcB+AAA+1D//wAn/sgCIwIpBgcB+QAA+1D//wBO/dMDFwE8BgcB+gAA+1D//wBs/sgDFQH/BgcB+wAA+1D//wBo/sgBQQI7BgcB/AAA+1D////4/eEBQgI7BgcB/QAA+1D//wBs/sgDHgH/BgcB/gAA+1D//wBs/sgBPQH/BgcB/wAA+1D//wBs/sgElQE8BgcCAAAA+1D//wBs/sgDFQE8BgcCAQAA+1D//wBO/r0DGwE8BgcCAgAA+1D//wBs/eEDMgE8BgcCAwAA+1D//wBO/eEDFAE8BgcCBAAA+1D//wBs/sgCKAE9BgcCBQAA+1D//wBQ/r0C3QE8BgcCBgAA+1D//wAn/r0B7AHGBgcCBwAA+1D//wBs/sEDFQE1BgcCCAAA+1D//wAv/sgDNQE1BgcCCQAA+1D//wAp/sgEgQE1BgcCCgAA+1D//wAz/sgDEgE1BgcCCwAA+1D//wAv/dwDOgE1BgcCDAAA+1D//wBr/sgCzAE1BgcCDQAA+1D//wBW/r0DbQIJBgcCDgAA+1D//wBW/r0DbQIJBgcCDwAA+1D//wBe/sgCDgH/BgcCEAAA+1D//wBh/sgCAQH+BgcCEQAA+1D//wBe/sgDJgIJBgcCEgAA+1D//wBc/r0DRAIJBgcCEwAA+1D//wBc/r0DRgH/BgcCFAAA+1D//wBc/sgDaQH/BgcCFQAA+1D//wBc/sgDaQH/BgcCFgAA+1D//wBv/r0DPQH/BgcCFwAA+1D//wBW/r0DRgIJBgcCGAAA+1D//wBW/r0DHAH/BgcCGQAA+1D//wBL/sgC9AH/BgcCGgAA+1D//wBW/r0DTgIJBgcCGwAA+1D//wBW/rsDRgINBgcCHAAA+1D//wBW/sgDHAIKBgcCHQAA+1D//wCD/joB6AI9BgcCHgAA+1D//wBF/joBqwI9BgcCHwAA+1D//wCN/joB0AI9BgcCIAAA+1D//wBd/joBoAI9BgcCIQAA+1D//wCL/yMDDQFvBgcCIgAA+1D//wCS/2YDBgEpBgcCIwAA+1AAAf5mAAADKwXSAAMAAGEBMwH+ZgQAxfwABdL6LgAAAgBE//YC5ANBAAsAFwAARSImNTQ2MzIWFRQGJzI2NTQmIyIGFRQWAZSgsLGfoLCvoUdISEdGSEgK2srK3d3KydubiYCDiouCgYgAAAMAQ//2AukDQQALABcAGwAARSImNTQ2MzIWFRQGJzI2NTQmIyIGFRQWBycBFwGWoLOzoKGysqFGSkpGRUpJOj8BOkQK3MjJ3t/Ix92ZiYKEjI2DgokyHQJiGQAAAQBIAAABxQM3AAcAAEERIxEjBzU3AcW7B7utAzf8yQKWiax+AAABAEsAAAG3AzcADQAAcxEXDgIjNTEyNjczEfsLCjtOKERyF58CggUfLhiXUjb8yQABAE0AAAKjA0EAGgAAczUBNjY1NCYjIgYVIzQ2MzIWFRQGBgcHFSEVWAEhNDZEMDE+s6SBhqEiYVxeAUeEARQyTS0yNjg0d4qJaCpYd1ldCJkAAQBQ//YCywNBACwAAEUiJiYnMxYWMzI2NTQmIyM1MzI2NTQmIyIGByM+AjMyFhYVFAYHFRYWFRQGAYpYjFQCvQRJMTZGSEJUVDVDOC8uSgK0AlKIVFd/RVRDXFu1CjhnRB8oNiwuPIo5LSozLSZFaTtAaj9EXAwIC2VNaYgAAQBQ//YC0AM3ACAAAEUiJiYnMxYWMzI2NTQmJiMjNTc1ITUhFQE1NhYWFRQGBgGMWIxUBL8GSi81Rx0+M1ep/qkCOf7wWIlPVpMKNmZHIyQxNx02I32oCJqD/vwmDjtzSUxvPAAAAgBMAAAC5AM3AAkADwAAdzUBMxUjAxUhFQU1NxEzEUwBSoBMwgHc/uoFr4GTAiPS/rwJl4GtQgJI/MkAAgBMAAAC5AM3AAcADQAAdzUBMwEVIRUFNTcRMxFMARaw/vMB3/7rBqmBkwIj/eoJl4GsQwET/f4AAAEAYf/1AsEDNwAiAABFIiYmJzMWFjMyNjU0JiMiBgcnEyEVIQczNjYzMhYWFRQGBgGKVYZNAbYCRSw4SUs8Gz4UpC0B9P6jFQUSVTNLc0JOjAs+akQoMEk7PE0VECUBoZrAGydFek5TgEoAAAIARP/2As4DQQAeACsAAEUiLgI1NDY2MzIWFhcjJiYjIgYVMzY2MzIWFhUUBicyNjU0JiMiBgYHBhYBlDp3YzxZm2JTgFAJugs+KkpRBx1vQ0hwQq2OOUxJOiQ7JQMETQolWZ55j8NkQW5DJSqAczg+RHdOfqSTTzo5TyM8JTdWAAACAET/9gKYAzcAEwAfAABFIiYmNTQ2NxMzAyM2NjMyFhUUBicyNjU0JiMiBhUUFgFxUIpTNDezuf42Emc9cYqogDdDQzc1RUUKQHxZQodUAQ/+gyAugneAmZFIOjxGRjs6SQAAAQA7AAAChAM3AAcAAHMBNSE1IRUBcgFP/noCSf6xApcHmZ39ZgADAET/9gLMA0EAHwArADcAAEUiJiY1NDY2NzUmJjU0NjYzMhYWFRQGBxUeAhUUBgYnMjY1NCYjIgYVFBYTMjY1NCYjIgYVFBYBiF+SUy5NLz5NTIRVVIVNTz0vTC9Tk147RUk3OElFPDA+PTEyPD0KPWlCM1U6CAcOZkBAZDo6ZT9BZQ4HCDpVM0JpPYk9MTNAQDMxPQFpOS0uNzcuLTkAAgBE//QCzgNDACAALQAARSImJiczFhYzMjY2NSMGBiMiJiY1NDY2FzYeAhUUBgYDMjY2NzYmIyIGFRQWAXpUgU8Jugs9KzJGJAgdcEJIckFOjFw4d2Y/WZpeJzskAgNMPDlMSQxCb0UmLDxvSTdARXhMVYRMAQEjWJ98kMVkAaklPiM2VU87OU4AAgBEAAACmANBABQAIAAAQTIWFhUUBgcDIxMzBgYjIiYmNTQ2FyIGFRQWMzI2NTQmAWxRiVIyOLS4/TcSZz1McT+ogDZERDY3REQDQT98WkOGVP7xAXwfLjpwUH+Zkkg5O0hIOTtIAAACAHQAeQKtArQAAwAHAABlETMRJTUhFQFFl/6YAjl5Ajv9xdWQkAAAAgB7AMICpwJmAAMABwAAUzUhFQE1IRV7Aiz91AIsAdCWlv7yl5cAAAEAbv+xAasDsAAPAABTNDY2NzMGAhUUFhYXIyYmbiZDKqo8RRk6LqpHTAGWWci4QYP+4nlFjadsdPYAAAEAMv+xAW8DsAAPAABXPgI1NAInMx4CFRQGBzIwOBlEPaksQiZLSU9uqItEeQEfgkG4x1p593UAAQBy//MBbQDtAAsAAFciJjU0NjMyFhUUBvA1SUk1NUhJDUg1NElJNDVIAAABAFD+3wFpAK8AAwAAUxMzA1BG04j+3wHQ/jAAAQBk/wIBdgDpABYAAFcnNjY1NDQ1MxQGIyImNTQ2MzIWFRQGlyNXSBspKzJESzk9UXL+VSVjVgkSCik9RDU3RVRQeaAAAAEAf/8UAWcA3AAOAABXNTMyNjU1FyM1MxUUBiN/HSwtF43oa2TsZTo0MRnd7Wpx//8ARAKRAuQF3AYHAlUAAAKb//8AQwKRAukF3AYHAlYAAAKb//8ASAKbAcUF0gYHAlcAAAKb//8ASwKbAbcF0gYHAlgAAAKb//8ATQKbAqMF3AYHAlkAAAKb//8AUAKRAssF3AYHAloAAAKb//8AUAKRAtAF0gYHAlsAAAKb//8ATAKbAuQF0gYHAlwAAAKb//8ATAKbAuQF0gYHAl0AAAKb//8AYQKQAsEF0gYHAl4AAAKb//8ARAKRAs4F3AYHAl8AAAKb//8ARAKRApgF0gYHAmAAAAKb//8AOwKbAoQF0gYHAmEAAAKb//8ARAKRAswF3AYHAmIAAAKb//8ARAKPAs4F3gYHAmMAAAKb//8ARAKbApgF3QYHAmQAAAKb//8AdAMUAq0FTwYHAmUAAAKb//8AewNdAqcFAQYHAmYAAAKb//8AbgJNAasGTAYHAmcAAAKb//8AMgJNAW8GTAYHAmgAAAKbAAEAcgJsAW0DZwALAABTIiY1NDYzMhYVFAbwNUlJNTVISQJsSTQ1SUk1NEkAAQBQAX4BaQNPAAMAAFMTMwNQRtOIAX4B0f4v//8AZAF+AXYDZgYHAmsAAAJ8//8AfwGMAWcDVQYHAmwAAAJ4//8ASAAABoYF0gQnAlcAAAKbACcCVAJTAAAABwJZA+MAAP//AEgAAAZEBdIEJwJXAAACmwAnAlQCUwAAAAcCXANfAAD//wBQAAAG4wXcBCcCWgAAApsAJwJUAvMAAAAHAlwD/wAAAAUAuf/mByQF6gARAB8AMQA/AEMAAEEiJiY1NTQ2NjMyFhYVFRQGBicyNjU1NCYjIgYVFRQWASImJjU1NDY2MzIWFhUVFAYGJzI2NTU0JiMiBhUVFBYFATMBAfdlj0pMjmRnjUpLjmVFOzlHRDw8BDNmjktMj2RmjkpMjWVEOzlGRDw7++YEAMX8AAMWWJZaQ1yUWVmUXENblVilYUJDQmJiQkNCYfwrWJVbQ1uVWVmVW0NblVilYENDQmJjQUNDYIsF0vouAAcAuf/mCg4F6gARAB8AMQA/AFEAXwBjAABBIiYmNTU0NjYzMhYWFRUUBgYnMjY1NTQmIyIGFRUUFgEiJiY1NTQ2NjMyFhYVFRQGBicyNjU1NCYjIgYVFRQWBSImJjU1NDY2MzIWFhUVFAYGJzI2NTU0JiMiBhUVFBYFATMBAfdlj0pMjmRnjUpLjmVFOzlHRDw8BDNmjktMj2RmjkpMjWVEOzlGRDw7Ay9mjktMj2RmjkpLjmVFOjlGRDw7+PwEAMX8AAMWWJZaQ1yUWVmUXENblVilYUJDQmJiQkNCYfwrWJVbQ1uVWVmVW0NblVilYENDQmJjQUNDYKVYlVtDW5VZWZVbQ1uVWKVgQ0NCYmNBQ0NgiwXS+i4AAAkAuf/mDPgF6gARAB8AMQA/AFEAXwBxAH8AgwAAQSImJjU1NDY2MzIWFhUVFAYGJzI2NTU0JiMiBhUVFBYBIiYmNTU0NjYzMhYWFRUUBgYnMjY1NTQmIyIGFRUUFgUiJiY1NTQ2NjMyFhYVFRQGBicyNjU1NCYjIgYVFRQWBSImJjU1NDY2MzIWFhUVFAYGJzI2NTU0JiMiBhUVFBYFATMBAfdlj0pMjmRnjUpLjmVFOzlHRDw8BDNmjktMj2RmjkpMjWVEOzlGRDw7Ay9mjktMj2RmjkpLjmVFOjlGRDw7Ay9lj0tMj2RmjkpLjmVFOjlGRDw79hIEAMX8AAMWWJZaQ1yUWVmUXENblVilYUJDQmJiQkNCYfwrWJVbQ1uVWVmVW0NblVilYENDQmJjQUNDYKVYlVtDW5VZWZVbQ1uVWKVgQ0NCYmNBQ0NgpViVW0NblVlZlVtDW5VYpWBDQ0JiY0FDQ2CLBdL6Lv//AJUE3QIjBg8EBgKSAAAAAgCWBN0DlAYPAAMABwAAQSMTMxMjEyEBU71z9KnArAECBN0BMv7OATL//wCJBN0CFwYPBAYCkwAA//8BAwTzA9AGBwQGA70AAP//AKUFIQLfBc8EBgKUAAD//wDN/l4CPgAtBAYDwwAAAAEAQ/4dAZD/igADAABTEzMDQ1f2k/4dAW3+kwABAJUE3QIjBg8AAwAAUxMzA5WQ/tIE3QEy/s4AAQCJBN0CFwYPAAMAAEEDMxMBWtH+kATdATL+zgAAAQClBSEC3wXPAAMAAEEVITUC3/3GBc+urgABALYE/wNGBfkAFwAAQSIuAiMiBgcjNjYzMh4CMzI2NzMGBgKHLEo9MxYeHgKXA2VYLUc7MxofHQOVAmkE/x0mHTQnc4IdJh0tLnOCAAAEAJAAAAg1BeYACwAPACEALwAAcxEzATMRMxEjASMRATUhFQEiJiY1NTQ2NjMyFhYVFRQGBicyNjU1JiYjIgYVFQYWkOMCcAzm3/2QDwQgAoH+vmyfV1afbG2eVVSebUtQAU9MTU4BUAXS+9QELPouBCb72gG4oqIBHlqgZ01noFtboGdNZ59bpmZVTVRjY1RNVWYAAQDE/88GnAVJABsAAEUBARcHDgIHNz4CMyEVISImJicnHgMXFwOB/UMCvZTnM4SBMAsoZWouA6b8Wi5qZSgLJFxlXiXnMQK9Ar2U5jRvZiU0BxAL1gsQBzMbSVJSJeYAAQDE/88JtAVIABsAAEUBARcHDgIHNz4CMyEVISImJicnHgMXFwOB/UMCvZTnM4SBMAsoZWouBr75Qi5qZSgLJFxlXiXnMQK9AryT5jRvZiU0BxAL1gsQBzMbSVJSJeYAAQDE/8wUbgVLAAgAAEUBARcBIRUhAQOE/UACwJT+PhIY7egBwjQCwAK/k/4/1v4/AAADAMT/zAm0BUsABQAJAA0AAEUBARcJAichFQE3IRUDhP1AAsCU/dMCLf5c0QgR9+/RB0A0AsACv5P91P3TAQjR0QF30dEAAQD6/88G0gVJABsAAEUnNz4DNwcOAiMhNSEyFhYXFy4CJyc3AQQVlOcmXmRcJAopZGov/FoDpi9qZCkKL4GENOeUAr0xlOYlUlJJGzMHEAvWCxAHNCVmbzTmlP1DAAEA+v/PCeoFSAAbAABFJzc+AzcHDgIjITUhMhYWFxcuAicnNwEHLZTnJl5kXCQKKWRqL/lCBr4vamQpCi+BhDTnlAK9MZTmJVJSSRszBxAL1gsQBzQlZm805pP9RAABAPr/zBSkBUsACAAARScBITUhATcBEeWVAcPt5xIZ/j2VAr80lAHB1gHBk/1BAAADAPr/zAbSBUsABQAJAA0AAEUnAQE3AQE1IQcBNSEXBBSUAi3905QCvvooBPvS+9cEKdI0kwItAiyT/UH+29HRAXfR0QAAAwD6/8wJ6gVLAAUACQANAABFJwEBNwEBNSEHATUhFwcrlQIu/dKVAr/3EAgS0fi/B0HRNJMCLQIsk/1B/tvR0QF30dEAAAEAxP/uCeoFKgAzAABFAQEXBw4CBzc+AjMhMhYWFxcuAicnNwEBJzc+AzcHDgIjISImJicnHgMXFwNj/WECn5PIM4SBMAsoZWouBMIvamQpCi+BhDTIkwKf/WKUyCZeZFwkCilkai/7Pi5qZSgLJFxlXiXIEgKeAp6TyDRvZiU0BxALCxAHNCVmbzTIk/1i/WKTyCVSUkkcNAcQCwsQBzQcSVJSJcgAAAEAxP/uDTAFKgAzAABFAQEXBw4CBzc+AjMhMhYWFxcuAicnNwEBJzc+AzcHDgIjISImJicnHgMXFwNj/WECn5PIM4SBMAsoZWouCAgvamQpCi+BhDTIkwKf/WKUyCZeZFwkCilkai/3+C5qZSgLJFxlXiXIEgKeAp6TyDRvZiU0BxALCxAHNCVmbzTIk/1i/WKTyCVSUkkcNAcQCwsQBzQcSVJSJcgAAAQAxP/MCeoFSwAFAAsADwATAABFJwEBNwkDFwkCJyEHATchFwcrlQIu/dKVAr/5mv1AAsCU/dMCLf5c0QdjzPlp0QXGzDSTAi0CLJP9Qf1AAsACv5P91P3TAQjR0QF30dEABADE/8wNMAVLAAUACwAPABMAAEUnAQE3CQMXCQInIQcBNyEXCnCUAi790pQCwPZU/UACwJT90wIt/lzRCqnM9iPRCQzMNJMCLQIsk/1B/UACwAK/k/3U/dMBCNHRAXfR0QABAMQAAAY9BewAGwAAUwEBBycuAicXHgIVESMRNDY2NzcOAwcHxAK9AryT5jRvZiU0BxAL1gsQBzMbSVJSJeYDLwK9/UOU5zSEgS8KKGVqL/xGA7ovamUoCiRcZF4m5wABAMT/5gY9BdIAGwAASQI3Fx4CFycuAjURMxEUBgYHBz4DNzcGPf1D/UST5zNwZiU0BxAL1gsQBzQcSVJRJuYCo/1DAr2U5zSEgDAKKWVpLwO6/EYvaWUpCiRcZF4m5///AMQALAacBaYGBgKnAF3//wDEACwJtAWmBgYCqABd//8AxAApFG4FqQYGAqkAXf//AMQAKQm0BakGBgKqAF3//wD6ACwG0gWmBgYCqwBd//8A+gAsCeoFpgYGAqwAXf//APoAKRSkBakGBgKtAF3//wD6ACkG0gWpBgYCrgBd//8A+gApCeoFqQYGAq8AXf//AMQASwnqBYcGBgKwAF3//wDEAEsNMAWHBgYCsQBd//8AxAApCeoFqQYGArIAXf//AMQAKQ0wBakGBgKzAF0AAQDJAHsGfgTLAAUAAFM3AQEXAcmqAWMC/Kz8WAKCrf6kAvis/FwAAAEAtP/yB5wGjAAJAABBARMBIRMTIQETBCj92tr92AKk0NICov3a2AF+/nQChgGOAob9ev5y/XoAAgC0//IHnAaMAAkAEwAAQQETASETEyEBEwEXAzchAwMhFwMEKP3a2v3YAqTQ0gKi/drY/drsXfL+3V5a/tvzXwF+/nQChgGOAob9ev5y/XoCVKgBF64BHP7krv7pAAIAGP1yCwYIYAAXAC8AAEEiJAAAAjU0EgAAJDMyBAAAEhUUAgAABCcyJCQSEjU0AgIkJCMiBAQCAhUUEhIEBAWQ6P5c/qL+/42NAQEBXgGk6OgBowFdAQGNjf7//qP+XejFAWcBK9t4eNv+1f6Zxcb+mf7V23l52wErAWf9co0BAQFdAaPo6AGkAV4BAY2N/v/+ov5c6Oj+Xf6j/v+Ny3nbASsBZsbHAWYBK9x5edz+1f6ax8b+mv7V23kAAgBA/aIKzAgvAA4AHgAAQSY1ETQ2MyE2FhURBgYjJSEyNjURNiYjISIGFREUFgE6+oB6CJh6gAF/evdXCLoRFQEWEfdGEhYW/aIB+wiWeoABgXr3anuBwxUSCLoSFRUS90YSFQD//wAY/XILBghgBiYCxgAAAAcAAQK1AAD//wAY/XILBghgBiYCxgAAAAcADAMHAAD//wAY/XILBghgBiYCxgAAAAcADQJ+AAD//wAY/XILBghgBiYCxgAAAAcAEwLzAAD//wAY/XILBghgBiYCxgAAAAcAFQMSAAD//wAY/XILBghgBiYCxgAAAAcAHwM5AAD//wAY/XILBghgBiYCxgAAAAcAIAKPAAD//wAY/XILBghgBiYCxgAAAAcAKgKbAAD//wAY/XILBghgBiYCxgAAAAcALQR6AAD//wAY/XILBghgBiYCxgAAAAcAQQMxAAD//wAY/XILBghgBiYCxgAAAAcAQwLfAAD//wAY/XILBghgBiYCxgAAAAcARQNRAAD//wAY/XILBghgBiYCxgAAAAcASgHoAAD//wAY/XILBghgBiYCxgAAAAcASwKOAAD//wAY/XILBghgBiYCxgAAAAcAUQKBAAD//wAY/XILBghgBiYCxgAAAAcAXAMDAAD//wAY/XILBghgBiYCxgAAAAcAXQJ8AAD//wAY/XILBghgBiYCxgAAAAcAXgL7AAD//wAY/XILBghgBiYCxgAAAAcAYgL3AAD//wAY/XILBghgBiYCxgAAAAcAaALyAAD//wAY/XILBghgBiYCxgAAAAcAawKlAAD//wAY/XILBghgBiYCxgAAAAcAdgKvAAD//wAY/XILBghgBiYCxgAAAAcAdwGDAAD//wAY/XILBghgBiYCxgAAAAcAeQK3AAD//wAY/XILBghgBiYCxgAAAAcAegK9AAD//wAY/XILBghgBiYCxgAAAAcAfgL5AAD//wAY/XILBghgBiYCxgAAAAcBKALwAAD//wAY/XILBghgBiYCxgAAAAcBKQOzAAD//wAY/XILBghgBiYCxgAAAAcBKgMdAAD//wAY/XILBghgBiYCxgAAAAcBKwL8AAD//wAY/XILBghgBiYCxgAAAAcBLAK6AAD//wAY/XILBghgBiYCxgAAAAcBLQMGAAD//wAY/XILBghgBiYCxgAAAAcBLgMHAAD//wAY/XILBghgBiYCxgAAAAcBLwNLAAD//wAY/XILBghgBiYCxgAAAAcBMAMIAAD//wAY/XILBghgBiYCxgAAAAcBMQMIAAD//wAY/XILBghgBiYCxgAAAAcBMgLtAAD//wAY/XILBghgBiYCxgAAAAcBMwOqAAD//wAY/XILBghgBiYCxgAAAAcBNAL4AAD//wAY/XILBghgBiYCxgAAAAcBNQK8AAD//wAY/XILBghgBiYCxgAAAAcBNgMoAAD//wAY/XILBghgBiYCxgAAAAcBNwMoAAD//wAY/XILBghgBiYCxgAAAAcBegRZAAD//wAY/XILBghgBiYCxgAAAAcBfgNqAAD//wAY/XILBghgBiYCxgAAAAcBlAMDAAD//wAY/XILBghgBiYCxgAAAAcBmgO4AIH//wAY/XILBghgBiYCxgAAAAcBygLDAJr//wAY/XILBghgBiYCxgAAAAcBywMPAJr//wAY/XILBghgBiYCxgAAAAcBzgLkAJsABAAY/XILBghgAAMABwAfADcAAGURMxEBNSEVASIkAAACNTQSAAAkMzIEAAASFRQCAAAEJzIkJBISNTQCAiQkIyIEBAICFRQSEgQEBSDd/O0FSf1d6P5c/qL+/42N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]==];

Library.InterBoldData = [==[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AK0AsgC3ALoAxgDIAMoA1gDXAN0A6ADpAOoA7gD2AP8BFgEXARkBGgEeAYoBlwGLAdUClwF8ASUBJwGVASYBmAHyAo4B6gHsAcgB4gHpAo8B6wHTAhICEwKLAQIB8AHFApACEAHtAckChgKFAocBgQAEAAUABgADAAIABwALAA4AFgAXABgAGQAvADAAMQAuA6MATABVAFYAVwBTAFIB0QBUAGwAbQBuAG8AewEiAPQAhwCDAIUAiwCGAIoAjACaAKQApQCmAKMAvgC/AMAAvAEjANgA4QDiAOMA3wDeAdIA4AEDAQQBBQEAARwAmAEbAAgAiAAJAIQACgCJAA8AmwAQAJwAEQCdABIAngAUAKEDogCgABoApwAbAKgAHACpAB0AqgAeAKsAIQCzACIAtAAjALUAJAC2ACsAuQAsALgAMgC9ADMAwQA0AMIANQDDADYAuwOkAMUAQgDHAEQAyQOnAEYAzQBHAM4ASADPA6UAzABJAMsATQDaAE4A2wBPANwAUADZAFgA5ABZAOUAWgDmAFsA5wBfAOsAYADsAGEA7QBjAO8AZADwAGUA8QBmAPIAaQD4AGoA+QOmAPcAcAEBAHEBBgByAQcAcwEIAHQBCQB1AQoAeAEYAHwBHQB9AH8BHwCAASAAgQEhALEDuQO6AZwBmwGdAZ4DuAO7Aa0BrgG0AbUBsQGyAbMBtgHkAeUBnwGhA60BwQHAA6wCmAKJAooBtwG4AbkBuwG8Ab0DqQHGAccDrwF7AYIDrgOxA6sDqgOoAaACVAGHAYkBfwGAAX0BeQHxAaIBowOyA7ADswO0A7wDtQO2A7cCpwK0AqsCtQAAAAAAJgAyAD4ASgBWAGIAbgB6AIYAkgC4APQBLgE6AUYBUgFeAWoBmQGlAb0ByQHVAeEB7QH5AgUCEQIdAikCPgJ8AogClAKgAqwC8QL9AwkDFQMhAzoDRgNnA3UDgQONA5kDpQOxA70DyQPUA+AD9QQBBA0EGQQlBDEEPQRJBFUEYQSABIwEuwTHBNcE4wTvBPsFBgVMBXwFiAWUBaAFrAXzBikGNQZBBk0GWQZlBnEGfQaJBpUGzQbzBzcHZgdyB34HigfWB+IH7gf6CAYIEggmCDIIPghkCHAIfAiICJQIoAisCLgIxAjQCNwI/Ak/CUsJgwmlCbEJvQnJCfQKAAoMChgKawp3CoMKjwqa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BNwAgQTcAIEE3ACBBNwAgQSwAIEF+gBXBfoAVwX6AFcF+gBXBfoAVwYOAFcGDgBXBg4AVwYOAFcGDgBXBewAgQXsAIEGZwBEAjUAgQI1/6UCNf/eAjUAgQI1/5ECNf/AAjX/+gI1/8MCNQAKAjUAdgOpAEcDqQBHA6kARwOpAEcDqQBHA6kARwOpAEcDqQBHA6kARwOpAEcEogBCBKIAQgWxAIEFsQCBBIIAgQSCAIEEggCBBIIAgQTUABIHYwCBBggAgQYIAIEGCACBBggAgQYIAIEGCACBBh8AVwYfAFcGHwBXBh8AVwYfAFcGHwBXBh8AVwYfAFcGHwBXBh8AVwgpAFcFKACBBikAVwU+AIEFPgCBBT4AgQU+AIEFPABSBTwAUgU8AFIFPABSBTwAUgU8AFIFSQBEBUkARAVJAEQFzgCBBc4AgQXOAIEFzgCBBc4AgQXOAIEFzgCBBc4AgQXOAIEFzgCBBc4AgQXmACgIOgAoCDoAKAXVACoFxgAoBcYAKAXGACgFxgAoBUMAZQVDAGUFQwBlBUMAZQSYAEMEmABDBJgAQwSYAEMEmABDBJgAQwSYAEMEmABDBJgAQwSYAEMHPQBDBPsATAT7AEwE+wBMBPsATAT7AEwE+wBMBPsATAT7AEwE+wBMBPsATAT8AHsE/AB7BKYATASmAEwEpgBMBKYATASmAEwEpgBMBPwATAT8AEwF+gBMBLQATAS0AEwEtABMBLQATAS0AEwEtABMBLQATAS0AEwEtABMBLQATAMVAMkDIwATAsYAewLlABMCigB7Aq0AewT+AEwE/gBMBP4ATAT+AEwE/gBMBOoAewTq//EE6v+CAiAAagIgAHsCIP+aAiD/tQIg/9MCIAB7AiD/hQIg/+4CIP+3AiD//AIg/8kEQABqAiD/yQIg/4UElgB7BJYAewIgAHsCIP/oA4kAewIgAHsCIAAsAx4AewJoAHsCqwATA9IAewJoAHsCaABoAwoAewc/AHsE6gB7BOoAewTqAHsE6gB7BOoAewTqAHsE2QBMBNkATATZAEwE2QBLBNkATATZAEwE2QBMBNkATATZAEwE2QBMB9MATAT8AHsE/ABMAzMAewMzAHsDMwAuAzMANgRpAEkEaQBJBGkASQRpAEkEaQBJBGkASQU2AIEFMACBAu8AEwLvABMC7wATA4kAEwLvABMCtgB7ArYAewNQAHsCtgB7BOoAewTqAHsE6gB7BPgAewTqAHsE6gB7BOoAewTqAHsE6gB7BOoAewTqAHsE6gB7BOkAewTpAHsE6QB7BOkAewTpAHsE6QB7BOkAewTpAHsE6QB7BOkAewTpAHsEtwAbBr4AGwa+ABsEkQAkBLsAGwS7ABsEuwAbBLsAGwR+AHIEfgByBH4AcgR+AHIFTwB9BMAATAU8AFIEpgBMBIUAGQUPAFcFWgBXA2AAUQT7AGYFHgBcBWAAWwTwAFYFJABXBJgARAUlAFcFJABXBVoAVwNRAGgFHQBcBWAAWwTjAFcE4wBXBSsAWAUrALUFKwCABSsAXAUrAD0FKwBwBSsAWwUrAI0FKwBaBSsAWwUrAFgFKwC1BSsAVQUrAD0FKwB7BSsAewImAD4CJgBoAiYAaAImAGgCJgA+AyAAsgMgAFsDIAAkAyAAWwMgAN8DIABbAyAAsgMgAFsDIAAkAyAAWwMgAN8DIABbBSsBQgUrAUIFKwCYBSsAmAUrAJgFKwCYBSsAowUrAKMFKwCVBSsAiQUrAJwFKwCYBSsAewUrAHcFKwD5BSsAmAUrAJgFKwCYBSsAmAUrAKMFKwCjBSsAlQUrAIkFKwCcBSsAmAUrAHsFKwB3BSsAmwImAAACJgAAAiYAAAVUAEwDrwBEAosAlgUVAJYCjACWBwgAlgR9AEsI+wBLBwgASwR9AF4EcABLBHAAXgLwAJ4C8AA+AvAAqwLwAKsC8ABfAvAAXwOzAIcDswBfCBwAVwLwAJ4C8AA+AvAAqwLwAF8DswCHA7MAXwgcAFcFJgARBg0AggMQABYC7gDpAqsAzwMQABYDtACHBAAAAAUrAEQIAAAACAAAAAO2AJsDtgC8A7YA9wTUAI0E1ACeA7QAhwQAAAAFKwBECAAAAAO2AJsDtgC8A7YA9wTUAI0E1ACeAlYAkQJWAJEClwC9BEYAvQQhAJEEEQCRA+YAZQIrAGUCVgBIBBEASAInAHAETABwBnAAcAiVAHACJwBwBEwAcAZwAHACgwBnAoMAlQeKAJUFBwCVAoMAlQKDAJUCkgBnAoMAlQNgAFMDYABDBTQAUwU0AEMFYwCiBWMAxwVjALQFYwC0BWMAwAVjAMAFYwCxBWMApQVjALgFYwC0BWMAmAVjAJQFYwCiBWMAxwVjALQFYwC0BWMAwAVjAMAFYwCxBWMApQVjALgFYwC0BWMAmAVjAJQFYwDWA88AAASkAJsEpACbA9oAQARuAJsFWACyBUEAWwdGAKMDogBuA6wANgPgAD0BuQBCA5EASgS+AEgEvgCBBH4AVwfNAE4DSgBDA40AagNUAE0DjQBNA14ATQJYACoDjwBNA5EAagG5AGgBuf/3A1EAagG4AGoFEQBqA5EAagN0AE0DjQBqA40ATQJsAGoDOQBRAi8AKgORAGoDdwAuBLkAJgNZADQDfQAuA0YAbAPYAFUD2ABVAo0AYQJ+AGIDkQBZA6kAWQOrAFkDxwBcA8cAXAOmAG8DrgBVA4MAVQNKAEoDtgBVA64AVQODAFUCOgB/AjoAQwI6AIoCOgBcA7AAjgOwAJIDSgBDA40AagNUAE0DjQBNA14ATQJYACoDjwBNA5EAagG5AGgBuf/3A1EAagG4AGoFEQBqA5EAagN0AE0DjQBqA40ATQJsAGoDOQBRAi8AKgORAGoDdwAuBLkAJgNZADQDfQAuA0YAbAPYAFUD2ABVAo0AYQJ+AGIDkQBZA6kAWQOrAFkDxwBcA8cAXAOmAG8DrgBVA4MAVQNKAEoDtgBVA64AVQODAFUCOgB/AjoAQwI6AIoCOgBcA7AAjgOwAJIBo/5pAzQAQAM3AEACIgBIAhIASAL1AEUDEwBIAxcASAMwAEgDMABIAw8AXQMYAEAC5wBAAsAANwMZAEADGABAAucAQAMlAHEDJgB2Ad0AZwHdAC0B9gB0AfkATgH7AF4B9wB8AzQAQAM3AEACIgBIAhIASAL1AEUDEwBIAxcASAMwAEgDMABIAw8AXQMYAEAC5wBAAsAANwMZAEADGABAAucAQAMlAHEDJgB2Ad0AZwHdAC0B9gB0AfkATgH7AF4B9wB8BvEASAarAEgHSABIB/wArQr2AK0N8ACtAswAlARHAJUCzACMBOoA/wNtAJUC3wDpAAAAMgAAAJQAAACMAAAAlQAAAKMB2wAAAdsAAAE4AAACUgAABIwAAAkHAAAEAAAACAAAAAKsAAACAAAAAVQAAAUrAAACgwAAATgAAACXAAAAAAAACMYAgQeYAMUKsADFFWoAxQqwAMUHmAD7CrAA+xVqAPsHmAD7CrAA+wqwAMUN9gDFCrAAxQ32AMUHMwDFBzMAxQeYAMUKsADFFWoAxQqwAMUHmAD7CrAA+xVqAPsHmAD7CrAA+wqwAMUN9gDFCrAAxQ32AMUHBADCCFIAtQhSALULHgAYCwwAQAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLHgAYCx4AGAseABgLDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAsMAEALDABACwwAQAX6AFcGDgBXBbEAgQSCAIEGCACBBT4AgQU8AFIElgB7AiAAcgJoAHsE6gB7AzMAdARpAEkC7wATArYAewAAAHYCgwB5AoMAeQKDAIYEZwB+BGcAfgJsAH4CbAB+AmwAfgRnAH4CbAB+BGcAfgXqACgF5QBXBNwAgQTcAIEF+gBXAjX/ugI1AIEGHwBXBc4AgQXGACgFQwBlBg4AVwOpAEcDqQBHBJgAQwSmAEwEtABMBLQATAT+AEwCIAB3AiD/rgIg//wCIP/JA40AewTZAEwE6gB7BLsAGwR+AHIE+wBMA9IAewTpAHsCgwCfAoMAnwKDAJ8CgwCfB4oAnwJ5AJoEfQBLAoMAnwKDAJ8CgwCfAiYAcAImAHACJgBwAiYAcAImAHAAAAEUAAAAiQTqARQCgwCfBfoAVwYOAFcFsQCBBIIAgQYIAIEFPgCBBTwAUgSWAHsCIAB7AmgAewTqAHsDMwB7BGkASQLvABMCtgB7AAAAfgI4AHkENQB5BDUAeQQ1AHkCOAB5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A50DmwOaA6ADoQACAAIBrQGuAAABsQG2AAIAAQAAAAEACAACAIgAQQNYA1kDWgNbA1wDigNjA4sDXQNeA2QDZQOMA40DjgNfA48DkANgA2EDYgNmA3QDZwNoA2kDagNrA2wDbQNuA5EDbwOSA3UDkwOUA3ADlQOWA5cDmANxA3YDcgNzA4IDgQODA4UDhAN8A30DeAN3A3sDeQOAA3oDfgJsAoQDiAOJA38AAQBBAAIAEQAZABwAIwAkACgAKQAuADYAOABAAEQARwBOAFIAYABnAG8AfQCAAIYAkQCdAKMAqQC1ALoAvADDAMYAyQDMAM4A0gDUANsA3gDsAPMA+gD+AQABDwEbASABSAFJAUoBSwFMAXoBfgG+Ab8BwAHCAcMBxAHFAmoCggKOA60DsAABAAAAAQAIAAIAjgBEAwIDAwMEAwUDBgMHAwgDCQMKAwsDDAMNAw4DDwMQAxEDEgMTAxQDFQMWAxcDGAMZAxoDGwMcAx0DHgMfAyADIQMiAyMDJAMlAyYDJwMoAykDKgMrAywDLQMuAy8DMAMwAzEDMgMzAzQDNgM3AzEDMgMzAzQDNgM3AzUDOgM7AzgDOQM6AzsDPAABAEQAAQAMAA0AEwAVAB8AIAAlACoALQBBAEMARQBKAEsAUQBcAF0AXgBiAGgAawB2AHcAeQB6AH4BKAEpASoBKwEsAS0BLgEvATABMQEyATMBNAE1ATYBNwF6AX4BlAGaAaQBygHLAc4B0AHRAdIB1gHXAdoB3AHdAd4CVAKnAqsCtAK1ArYCugLDAAEAAAABAAgAAgCMAEMCyALJAsoCywLMAs0CzgLPAtAC0QLSAtMC1ALVAtYC1wLYAtkC2gLbAtwC3QLeAt8C4ALhAuIC4wLkAuUC5gLnAugC6QLqAusC7ALtAu4C7wLwAvEC8gLzAvQC9QL1AvYC9wL4AvkC+wL8AvYC9wL4AvkC+wL8AvoC/wMAAv0C/gL/AwADAQABAEMAAQAMAA0AEwAVAB8AIAAqAC0AQQBDAEUASgBLAFEAXABdAF4AYgBoAGsAdgB3AHkAegB+ASgBKQEqASsBLAEtAS4BLwEwATEBMgEzATQBNQE2ATcBegF+AZQBmgGkAcoBywHOAdAB0QHSAdYB1wHaAdwB3QHeAlQCpwKrArQCtQK2AroCwwABAAAAAQAIAAIAKAARADcAOAA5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AAMBpQGaArcAAwGkAacCtwADAaQBpQK3AAMBpAGkArcAAwGkAZ0CtwADAaQBmwK3AAMBpAGaArcAAwGdAacCtwADAZ0BpQK3AAMBnQGkArcAAwGdAZ0CtwADAZ0BmwK3AAMBnQGaArcAAwGbAacCtwADAZsBpQK3AAMBmwGkArcAAwGbAZ0CtwADAZsBmwK3AAMBmwGaArcAAwGaAacCtwADAZoBpQK3AAMBmgGkArcAAwGaAZ0CtwADAZoBmwK3AAMBmgGaArgABAGnAacBpwK4AAQBpwGnAaUCuAAEAacBpwGkArgABAGnAacBnQK4AAQBpwGnAZsCuAAEAacBpwGaArgABAGnAaUBpwK4AAQBpwGlAaUCuAAEAacBpQGkArgABAGnAaUBnQK4AAQBpwGlAZsCuAAEAacBpQGaArgABAGnAaQBpwK4AAQBpwGkAaUCuAAEAacBpAGkArgABAGnAaQBnQK4AAQBpwGkAZsCuAAEAacBpAGaArgABAGnAZ0BpwK4AAQBpwGdAaUCuAAEAacBnQGkArgABAGnAZ0BnQK4AAQBpwGdAZsCuAAEAacBnQGaArgABAGnAZsBpwK4AAQBpwGbAaUCuAAEAacBmwGkArgABAGnAZsBnQK4AAQBpwGbAZsCuAAEAacBmwGaArgABAGnAZoBpwK4AAQBpwGaAaUCuAAEAacBmgGkArgABAGnAZoBnQK4AAQBpwGaAZsCuAAEAacBmgGaArgABAGlAacBpwK4AAQBpQGnAaUCuAAEAaUBpwGkArgABAGlAacBnQK4AAQBpQGnAZsCuAAEAaUBpwGaArgABAGlAaUBpwK4AAQBpQGlAaUCuAAEAaUBpQGkArgABAGlAaUBnQK4AAQBpQGlAZsCuAAEAaUBpQGaArgABAGlAaQBpwK4AAQBpQGkAaUCuAAEAaUBpAGkArgABAGlAaQBnQK4AAQBpQGkAZsCuAAEAaUBpAGaArgABAGlAZ0BpwK4AAQBpQGdAaUCuAAEAaUBnQGkArgABAGlAZ0BnQK4AAQBpQGdAZsCuAAEAaUBnQGaArgABAGlAZsBpwK4AAQBpQGbAaUCuAAEAaUBmwGkArgABAGlAZsBnQK4AAQBpQGbAZsCuAAEAaUBmwGaArgABAGlAZoBpwK4AAQBpQGaAaUCuAAEAaUBmgGkArgABAGlAZoBnQK4AAQBpQGaAZsCuAAEAaUBmgGaArgABAGkAacBpwK4AAQBpAGnAaUCuAAEAaQBpwGkArgABAGkAacBnQK4AAQBpAGnAZsCuAAEAaQBpwGaArgABAGkAaUBpwK4AAQBpAGlAaUCuAAEAaQBpQGkArgABAGkAaUBnQK4AAQBpAGlAZsCuAAEAaQBpQGaArgABAGkAaQBpwK4AAQBpAGkAaUCuAAEAaQBpAGkArgABAGkAaQBnQK4AAQBpAGkAZsCuAAEAaQBpAGaArgABAGkAZ0BpwK4AAQBpAGdAaUCuAAEAaQBnQGkArgABAGkAZ0BnQK4AAQBpAGdAZsCuAAEAaQBnQGaArgABAGkAZsBpwK4AAQBpAGbAaUCuAAEAaQBmwGkArgABAGkAZsBnQK4AAQBpAGbAZsCuAAEAaQBmwGaArgABAGkAZoBpwK4AAQBpAGaAaUCuAAEAaQBmgGkArgABAGkAZoBnQK4AAQBpAGaAZsCuAAEAaQBmgGaArgABAGdAacBpwK4AAQBnQGnAaUCuAAEAZ0BpwGkArgABAGdAacBnQK4AAQBnQGnAZsCuAAEAZ0BpwGaArgABAGdAaUBpwK4AAQBnQGlAaUCuAAEAZ0BpQGkArgABAGdAaUBnQK4AAQBnQGlAZsCuAAEAZ0BpQGaArgABAGdAaQBpwK4AAQBnQGkAaUCuAAEAZ0BpAGkArgABAGdAaQBnQK4AAQBnQGkAZsCuAAEAZ0BpAGaArgABAGdAZ0BpwK4AAQBnQGdAaUCuAAEAZ0BnQGkArgABAGdAZ0BnQK4AAQBnQGdAZsCuAAEAZ0BnQGaArgABAGdAZsBpwK4AAQBnQGbAaUCuAAEAZ0BmwGkArgABAGdAZsBnQK4AAQBnQGbAZsCuAAEAZ0BmwGaArgABAGdAZoBpwK4AAQBnQGaAaUCuAAEAZ0BmgGkArgABAGdAZoBnQK4AAQBnQGaAZsCuAAEAZ0BmgGaArgABAGbAacBpwK4AAQBmwGnAaUCuAAEAZsBpwGkArgABAGbAacBnQK4AAQBmwGnAZsCuAAEAZsBpwGaArgABAGbAaUBpwK4AAQBmwGlAaUCuAAEAZsBpQGkArgABAGbAaUBnQK4AAQBmwGlAZsCuAAEAZsBpQGaArgABAGbAaQBpwK4AAQBmwGkAaUCuAAEAZsBpAGkArgABAGbAaQBnQK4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AAAAAAAAAAD/sAAAAAAAAP+mAAD/rwAAAAD/uwAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/MQAAAAAAAAAAAAAAAAAAAAAAAP/1AAAAAAAAAAAAAAAA/6wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/68AAAAAAAAAAAAAAAAAAAAAAAAAAP8mAAD/OwAAAAAAAP+tAAAAAAAAAAAAAAAAAAAAAP+AAAAAAAAAAAAAAP+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/zsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/CAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8X/xQAAAAAAAAAAAAAAAAAAAAAAAAAAAAkAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/U/8//gAAAAAD/5gAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAP/rAAAAAP/TAAAAAAAA/3sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/5P7pAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+jAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB0AAAAAAAAAAAAAAAAAAAAAAAAAAP/1AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9cAAAAAAAAAAAAAAAAAAAAAAAAAAP+sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/jAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/6wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAD/mAAAAAAAAAAA/+wAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/EAAD/mAAAAAD/owAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8UAAAAAAAAAAAAAACQAAAAAAAD/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/XAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/qAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAAAA/64AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/6L/rAAAAAAAAP/1AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//EAAAAAAAD/6QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/1AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/8wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/UgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/rwAAAAAAAAAAAAAAAAAA/6MAAAAA/4AAAAAA/7sAAAAAAAAAAAAAAAD/mAAAAAAAAAAAAAAAAAAAAAD/mAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAD/gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/wwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/2gAAAAAAAAAAAAAAAP/jAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAANwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9QAAAAAAAAAAAAAAAP/GAAAAAAAAAAAAAAAAAAAAAP+bAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/94AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+GAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/FAAAAAAAAAAD/6gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/K/83/owAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/rwAAAAAAAP/vAAAAAP/2AAAAAAAA/5gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD//gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/ggAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD//AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADIAAAAAAAAAAP8jAAD+3gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+MAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/38AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABvAAAAAAAAAAAAAAAAAAAAAAAAAAD/tQAAAAAAAAAAAAAAAAAAAAAAAAAdAAD/rwAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/xQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/TAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP8yAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+0AAAAAAAAAAAAAAAAAAAABQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/rwAAAAAAAAAA/+oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/GAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/UAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+xAAD/owAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/1QAAAAAAAAAAAAAAAP+vAAD+3gAAAAAAAP/mAAAAAAAAAAAAAAAAAAAAAAAAAAD/tQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD//gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAP8AAAD+3gAAAAAAAP+YAAgAAAAAAAAAAP/gAAAAAP+JAAD/qgAA/4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/94AAAAAAAD/mAAA/+MAAAAAAAAAAAAAAAAAKAAAAAAAAAAA/4MAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+iAAAAAAAA/+4AAAAA/78AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/7QAAAAAAAAAAAAD/8AAAAAAAAAAAAAAAAAAWAAAAAP/aAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/qwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/tgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/tAAAAAAAAAAAAAAAAAAAAGgAAAAAAAP+2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/RAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/6kAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/88AAAAAAAAAAP/eAAAAAAAAAAAAAAAA/5UAAAAAAAAAAAAAAAAAAAAAAAD/qwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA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AAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAP/3AAAAAP99/2MAAAAAAAAAAP+rAAAAAAAAAAAAAAAAAAD/pP/SAAAAAP/IAAAAAAAAAAAAAAAA/6MAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/mAAAAAAAAAAA/68AAAAA/zv/owAAAAAAAAAA/5gAAAAAAAAAAAAAAAAAAP91/7sAAAAA/4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/hAAAAAAAAAAAAAP/+AAAAAP/sAAAAAAAAAAD/4QAAAAD//gAAAAAAAAAAAAAAAAAAAAAAAABdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/ggAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/5kAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/jAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/1gAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/iAAD//wAAAAD/8wAAAAAAAAAAAAD/xP/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAABd//8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/68AAP+oAAAAAAAA/7sAAP+vAAAAAAAAAAD/YgAL/7v/4gAAAAAAAAAA/7sAAAAAAAAAAAAAAAD/gAAAAK7/qAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+vAAAAAAAAAAAAAAAAAAAAAAAAAAD/mAAAAAAAAAAAAAD/4gAAAAAAAAAAAAAAAP/iAAAAAAAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7AAAAAAAAAAAAAA/9AAAAAA/pv/igAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADf7dAAAAAAAA/zEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/SAAAAAAAAAAAAAAAAAAAAEAAAAAAAAP+M/4oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/0gAAAAAAAAAAAAAAAAAA/6MAAAAA/5gAAAAAAAAAAAAAAAAABwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8YAAP+PAAAAAP+MAAAAAAAAAAAAAAAA/8H/qwAA/5j/4QAAAAAAAAAA/6MAAAAAAAAAAAAAAAAAAAAAAAD/jwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/GAAAAAAAAAAAAAP+yAAD/rwAAAAD/rwAAAAAAAAAAAAD/8gAA/9MAAAAAAAAAAP/h/9MAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAUgAAAAAAaQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/JAAAAAAAAAAAADAAAAAAAAAAAAAAAAAAAAAD/4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/GAAD/0gAAAAAAAP91AAAAAP85/0X/eAAAAAAAAAAAAAAAAAAA/7sAAAAAAAD/YgAAAAAAAP+1AAD/xgAAAAAAAAAAAAAAAP9O/0YAAP87AAD/UgAA/vUAAAAA/zv/8AAAAAAAAAAAAAD/gAAAAAAAAP9e/6P/W/9KAAAAAAAA/2IAAAAAAAD+xgAA/9IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAAAAAAAAAAAA/6P/uwAAAAAAAAAA/6MAAAAAAAAAAAAAAAAAAP+vAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAASAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8AAAAAAAAAAAAAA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AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+mAAAAAAAAAAAAAAAAAAAAAP98/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/0QAA/6sAHf/DAAAAAP/N/3UAAP/p/1L/RgAAAAQAAP/hAAAAAAAAAAAAAAAAAAAAAP9RAAAAAP91/2YAAAAAAAAAAAAAAAAAAP/oAAAAAAAA/2kAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPwAAAAAAAAAAAGkAAAAAAAAAAABuAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAP+YAAAAAP8j/zsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/RgAAAAAAAP+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/z//d//7/RgAA/97/uwAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAP/+/68AAAAA/wz/dQAAAAAAAAAAAAAAAAAA/88AAAAAAAAAAAAAAAAAAAAA/8sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/dAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAP/yAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAAAAAAAAD/yQAAAAAAAAAAAAAAAAAAAAAAAP/7//MAAAAA/9kAAAAAAAD/wAAAAAAAAP/HAAAAAAAAAAD/vQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/wAAAAAAAAAAnAAAAAAAAAAD/wP+9/70AAAAAAAAAAP/Z/70AAAAAAAAAAP/aAAD/5gAAAAAAAAAAAAAAAP/AAAAAAAAAAAAAAAAAAAAAAAAA/+wAAAAA/8AAAAAAAAAAAAAAAAAAAAAA/+8AAAAAAAAAAAAAAAD/gP/F/4z+6AAT/4z/rwAAABQAAP9zAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/RAAAAAP9eAAAAAAAAAAAAAAAA/+cAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP6vAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/6sAAAAAAAAAAAAA/7AAAP+k/7wAAAAAAAAAAP+PAAAAAAAAAAAAAAAAAAD/rAAAAAAAAP/LAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAD/aQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/aQAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+tAAAAAP87AAAAAAAAAAAAAAAA/9YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP7SAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8IAAAAA/zIACf/9AAAAAAAHAAD/3wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHAAAABwAAAAAAAAAAAAAAAAAAAAAACQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/vwAAABMAAAAA/9sAAAAA/xX/TQAAAAAAAAAA/8YAAAAAAAAAAAAA/9YAAP97/9QAAP/k/5cAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/5P8+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP87AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAd//UAHQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+7AAAAAP9pAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP9pAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/TAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+B/4QAAAAA/67/hP+EAAD/iwAA/4QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/hAAAAAD/igAA/44AAAAAAAAAAAAAAAAAAAAA/60AAAAAAAAAAAAAAAD/gQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/4QAAAAAAAAAAP+uAAAAAAAAAAD/hAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//EAJAAAAAAAAAAAAAAAAP+7AAAAAAAAAAAAAP+yAAAAAAAAAAAAAAAAAAD/xQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/5AAAAAAAAAAAAAAATAAAAEwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAABYAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD//v/xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7sAAAAAAAAAAAAAAAAAAP+A/5gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uwAAAAAAAAAA/7sAAAAA/0b+9QAAAAAAAAAA/68AAAAAAAAAAP+7AAAAAP+A/7sAAP+7/4wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAtAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/3UAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/DAAAAAAAAP81AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/6AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/iAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAABYAAAAAAAAAAAAAAAAAAQAAAAAAAAAA/8YAAP/1/28AAP/pAAAAAAAAAAD/6f/vAAAAAAAAAAAAAP/yAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/28AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/hv/qAAD++wAAAAAAAAAAAAAAAP95AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+gAAAAAAAAAAAAAAAUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/zAAAABQAAAAAADYAAP/9AAAAAAAAAAAAFwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/bAAAAAP86/2IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/mAAAAAAAAP+YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD0AAAA2AAAAAAAAAAAAAAAAAAAAAAAAAAAAUQAAAFAAAAAAAAAAPQAAAAAAAAAAAAAANgAAAAAAAAAAAAAAVAAAAAAAPwAAAAAAAAAAAAAARQAAAFMAAABFAAAAdAAQAPkAUwAAAAAAAAAA/9sAAAAAAAAAAAAAAAAAXQAiAAAAAAAAAAAAAAA2AAAAAABAAAAAAAAAAAAAAAAAAAAAAABdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/hAAAAAAAAAAAAAP/+AAAAAP/sAAAAAAAAAAD/4QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAyAAAAAAAA/0YARQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/xgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/MAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/TAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+UAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+uAAAAAAAA/+UAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAA/8YAAAAJAAYAAP/oAAAAAAAAAAD/ywAcAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8QAAAAAAAD/tAAAAAAAAAAAAAAACgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/4z/mAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+bAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+b//gAA/1YAAP/iAAAAAAAAAAAAAAAA//0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/zsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/fAAAAAAAAAAAAAAASAAAACgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/UAAAAAAAAAAAAAAAUAAAAAAAAAAAAAAAAAAAAAAAaAAAACQAIAAAAAAAAAAAAAAAAABoADAATAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/5j/mAAA/yMAAP+jAAAAAAAAAAD/pQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALoAAAAAAAAAAAAA/zsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+9AAAAAAAAAAAAAAAAAAD/vQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/zAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+tAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/5UAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAAAQAAAAAAAAAAAAAAAA/4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/4AAAAAAAAAAAAAAAPAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9wAAAAAAAP/qAAAAAAAAAAAAAAAeAAAAAAAAAAAAAAAAAAAAAP/TAAAAAAAJAAD/9gAAAAAAAAAA/9AAHAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/7QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/kAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/iAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9MAAAATAAAAAAAAAAAAAAAAAAAAAAAAABMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgBBAAEAJQAAACoANwAlAEEAnwAzAKEAqwCSAK0ArwCdALEAwwCgAMUA0QCzANMA2ADAANoBCwDGARYBIQD4ASMBJQEEASgBKQEHASsBLAEJAS8BMgELATQBNwEPAVMBUwETAVUBVQEUAVcBVwEVAVoBWgEWAWoBdAEXAX4BfgEiAYEBhgEjAYgBiAEpAYoBjQEqAY8BjwEuAZEBkQEvAZYBlwEwAZkBmgEyAZ8BpAE0AagBqAE6Aa0BtAE7AbkBuQFDAb4BwAFEAcIBwgFHAcQByQFIAcwB1QFOAdgB4QFYAeQB8QFiAfUB+gFwAfwB/wF2AgICDQF6AhACEQGGAhoCGgGIAh4CHgGJAiACIAGKAiICSAGLAksCTwGyAlICUwG3AnoCegG5AqcCqgG6ArYCuQG+Az0DPQHCAz8DSwHDA00DUwHQA1YDYgHXA2YDdAHkA3cDewHzA30DfwH4A4oDigH7A4wDmAH8A5oDoQIJA6MDowIRA6YDpwISA7ADsAIUA8kDyQIVAAIA9AABAAsABQAMAAwAAQANABIABAATAB8AAQAgACUABAAqAC0AAQAuAC4AFQAvADAAAQAxADQAFQA1ADcAAQBBAEIAJgBDAFAAAQBRAFsABABcAFwAAQBdAF0ABABeAGEAAQBiAGcAEgBoAGoADgBrAHUACQB2AHYAGwB3AHgAHwB5AHkAEwB6AH0ADQB+AIEAGACCAIwABwCNAJYAAgCXAJgAAQCZAKsAAgCtAK0AJwCuAK4AAQCvAK8AJwCwALEAAQCyALYAAgC3ALkAAQC6ALsAEAC8AL0AIAC+AMAAEADBAMIAIADDAMMAEADFAMUAEADGAMcAGgDIANAAAQDRANEABgDSANUAAQDWANwAAwDdAOcAAgDoAOgAAwDpAOkAAgDqAO0AAwDuAPMADAD0APUAAQD2APoABgD7AP4AAQD/AQEACAECAQIATwEDAQoACAELAQsAAwEWARYACgEXARgAHgEZARkAHAEaAR0ACgEeASEAGQEiASIAAQEjASMAAgEkASQARgElASUALgEoASgANAEpASkAPgErASsAQQEsASwANgEuAS4ANAEvAS8AUQEwATAARwEyATIANAEzATMAPgE0ATQAQQE1ATUANgE2ATYAUwE3ATcAPQFUAVQAIwFWAVYAIwFYAVgAIwFaAVoADwFqAW0AEQFuAW4ADwFvAW8AFwFwAXAADwFxAXIAEQFzAXMADwF0AXQAFwF5AXkASgF+AX4AMwGBAYEAOwGCAYIAMwGDAYMAOwGEAYQAMAGFAYUAMQGGAYYAMAGIAYgAMQGKAYoAMAGLAYsAMQGMAYwAIQGOAY4AIwGQAZAAIwGSAZIAIwGWAZYAVAGXAZcAFAGZAZkARAGaAZoADwGfAaIAFwGjAaMARQGkAaQADwGoAagAFwGtAa0ALQGuAa4AKAGvAbAAKQGxAbEALQGyAbIAKAGzAbQAJQG5AbkAKAG+AcAAIgHCAcQAHQHFAcUADwHGAcYAOQHHAccAOgHIAcgAOQHJAckAOgHMAc8AEQHQAdAADwHRAdEAFwHSAdIADwHTAdQAEQHVAdUADwHYAdsAEQHcAdwADwHdAd0AFwHeAd4ADwHfAeAAEQHhAeIADwHkAeUAMgHmAecALwHoAegAFwHpAekAPwHqAeoAIQHrAesALwHsAe8AKwHwAfAAPQHxAfEAFAH1AfUAKgH2AfgAJAH5AfkASwH6AfoAJAH7AfsAKgH8AfwATQH9Af0ATgH+Af8AKgIAAgEALAICAgIAJAIDAgMALAIEAgQAJAIFAgUALAIGAgYAUAIHAgcAVQIJAgkAQgIKAgoAVgILAgsAVwIMAgwAQgIVAhYAOAIfAh8ANQIhAiEANQIiAiIAPAIjAiMASQIlAj0ACwI+AkMAFgJFAkYANwJIAkgAFgJKAkoAUgJLAk8AFgJSAlMAFgJUAlQATAJ6AnoASAKmAqYAFAKrAq0ADwKuAq8AEQM9Az0ABAM/A0IAAQNDA0MAEgNEA0YAAQNHA0gAAwNJA0kADANKA0oABgNLA0sAAQNNA00AIgNOA08AHQNQA1AALQNRA1EAKANSA1IALQNTA1MAKANWA1cAJQNYA1gABQNZA1kABANaA1sAAQNcA1wABANdA10AFQNeA14AAQNfA18ABANgA2AACQNhA2EADQNiA2IAGANmA2YABwNnA2oAAgNrA2sAEANsA2wAIANtA20AEANuA24AGgNvA28AAQNwA3AAAgNxA3EACANyA3IACgNzA3MAGQN0A3QAAgN1A3UAAQN3A3gAIgN5A3oAHQN7A3sAIgN9A30AMwN+A34ADwN/A4AAHQOKA4oABAOMA48AAQOQA5AAEgORA5MAAQOUA5UAAwOWA5YADAOXA5cABgOYA5gAAQOaA5sAJQOdA50AQAOfA58AQAOjA6MAQwOmA6YADgOnA6cAAwOwA7AAHQPJA8kAFAACAPgAAQAKAAUACwALAAcADAAMABMADQASABsAEwAUAAQAFQAeAAcAHwAfAC8AIAAkAB8AJQAlABUALgAuABoAMQA0ABoAQQBCAAgAQwBEABYARQBJABwAUQBaAAQAWwBbAAcAXABcACcAXQBdAAQAXgBhABUAYgBnABIAaABqAA0AawB1AAgAdgB2ACYAdwB4ACQAeQB5ABkAegB9AAwAfgCBACAAggCLAAIAjACMACkAjQCWAAMAlwCeAAEAoQChAFAAogCrAAEArQCvACEAsQCxAD8AsgC2AB4AtwC5AAIAugC7AAkAvAC9ACgAvgDAAAkAwQDCACgAwwDDAAkAxQDHAAkAyADJABgA0ADQADEA0QDRAAYA1gDYAAIA2gDcAAIA3QDoAAEA6QDpAB4A6gDtAAoA7gDzAA8A9AD1ABMA9gD+AAYA/wEBAAMBAgECAFYBAwELAAMBFgEWAAsBFwEYACMBGQEZACIBGgEdAAsBHgEhABQBIwEjAAEBJAEkAFEBJQElADgBKAEoAEABKQEpACUBKwErAD0BLAEsAEQBLwEvAFsBMAEwAD0BMQEyAEABNAE0AD0BNQE1AEQBNgE2AF0BNwE3AFcBUwFTAC0BVQFVAC0BVwFXAC0BWgFaABABagFtABEBbgFuABABbwFvAB0BcAFwABABcQFyABEBcwFzABABdAF0AB0BfgF+AD4BgQGBAEkBggGCAD4BgwGDAEkBhAGEADoBhQGFADsBhgGGADoBiAGIADsBigGKADoBiwGLADsBjAGMADQBjQGNAC0BjwGPAC0BkQGRAC0BlgGWAF4BlwGXACUBmQGZACwBmgGaABABnwGhAB0BogGiAE8BowGjAB0BpAGkABABqAGoAB0BrQGtADYBrgGuADIBrwGwADMBsQGxADYBsgGyADIBswG0AC4BuQG5ADIBvgHAACsBwgHCACoBxAHEACoBxQHFABABxgHGAEYBxwHHAEcByAHIAEYByQHJAEcBzAHPABEB0AHQABAB0QHRAB0B0gHSABAB0wHUABEB1QHVABAB2AHbABEB3AHcABAB3QHdAB0B3gHeABAB3wHgABEB4QHhABAB5AHlADwB5gHnADkB6AHoAB0B6QHpAEwB6gHqADQB6wHrADkB7AHvADUB8AHwACUB8QHxAFgB9QH2ADAB9wH3AEIB+AH4ADAB+QH5AFQB+gH6AEUB/AH9AEgB/gH+AFUB/wH/AEICAgIDADACBAIEAEUCBQIFAFkCBgIGAFoCBwIHAF8CCAIIAGACCQIJAE4CCgIKAGECCwILAGICDAIMAE4CDQINAGMCEAIRAEsCGgIaAFwCHgIeAEECIAIgAEECIgIiAEoCIwIjAFMCJAI9AA4CPgJDABcCRAJEAEMCRQJGABcCRwJHAEMCSAJIABcCSwJPABcCUgJTABcCegJ6AFICpwKpABACqgKqABECtgK4ABACuQK5ABEDPQM9AB8DPwM/ABYDQANAABwDQgNCABUDQwNDABIDRANEABgDRwNHAAIDSANIAAoDSQNJAA8DSgNLAAYDTQNNACsDTgNPACoDUANQADYDUQNRADIDUgNSADYDUwNTADIDVgNXAC4DWANYAAUDWQNZABsDWgNbAAcDXANcAB8DXQNdABoDXwNfAAQDYANgAAgDYQNhAAwDYgNiACADZgNmAAIDZwNpAAEDagNqAB4DawNrAAkDbANsACgDbQNuAAkDcANwAAEDcQNxAAMDcgNyAAsDcwNzABQDdAN0AAMDdwN4ACsDeQN6ACoDewN7ACsDfQN9AD4DfgN+ABADfwN/ACoDigOKAB8DjAOMABYDjQONABwDjwOPABUDkAOQABIDkQORABgDlAOUAAIDlQOVAAoDlgOWAA8DlwOYAAYDmgObAC4DnAOcADcDnQOdAE0DngOeADcDnwOfAE0DoAOhADcDowOjAAQDpgOmAA0DpwOnABgDsAOwACoDyQPJACUAAQACAAAACAABAYAABAAAALsKUApQClAKUApQClAKUApQClAKUApGCkYKRgpGCkYKRgpGCkYKRgpACfYKQAmsCZYKRgpGCkYKRgpGCkYKRgmMCPYIqAiiCKIInAiKCIoIigiKCHgIcghyCHIIcghyCHIIcghyCHIIcgpGBvgG8gbkBuQGvgbkBuQGpAZyBr4G5AbkBuQGpApGBkQGPgpGCkYKRgY4CkYKRgpGBioGKgYqBioIcghyCHIIcghyCHIIcghyCHIIcghyCHIIcgYEBf4F3AXSBdIF0gXSBf4FxAXSBdIFsgWABdIF0gVyBdIF0gXSA5gF/gOKA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEA4QDhAOEBdIF0gXSBdIF0gXSCkAKRgpGCkYGKgM6ClAKRgiKBuQG5AbkCkYIcghyBdIKQApGCkYKRgYqAvgF/gACAD4AAQAKAAAAKgAtAAoALwAwAA4ANQA3ABAARQBQABMAaABqAB8AdwB9ACIAiACIACkAjQCWACoAnwChADQAugC7ADcAvQDDADkAxQDHAEAAygDQAEMA0wDVAEoA6gDtAE0A/wELAFEBJgEmAF4BKQEpAF8BLQEtAGABWgFaAGEBbgFuAGIBcAFwAGMBcwFzAGQBlwGXAGUBmQGaAGYBpAGkAGgBxQHFAGkBywHLAGoB0AHQAGsB0gHSAGwB1QHVAG0B3AHcAG4B3gHeAG8B4QHhAHAB4wHjAHEB8AHwAHICBQIFAHMCJAJDAHQCRQJGAJQCSAJIAJYCSwJPAJcCUgJTAJwCpwKpAJ4CtgK4AKEDQANBAKQDRQNGAKYDSANIAKgDUwNTAKkDWANYAKoDXgNeAKsDYQNhAKwDawNrAK0DbQNvAK4DcQNxALEDdAN0ALIDfgN+ALMDjQOOALQDkgOTALYDlQOVALgDpgOmALkDyQPJALoAEAAB/4IAAv+CAAP/ggAE/4IABf+CAAb/ggAH/4IACP+CAAn/ggAK/4IAC/+CAQD/gAHF/14CRf+7Akb/uwNY/4IAEgDW/8oA1//KANj/ygDZ/8oA2v/KANv/ygDc/8oA6P/KAOr/ygDr/8oA7P/KAO3/ygEL/8oDR//KA0j/ygOU/8oDlf/KA6f/ygABA6b/uwADAgkAFAILABMCDAAUAHYADAA2ABMANgAUADYAFQA2ABYANgAXADYAGAA2ABkANgAaADYAGwA2ABwANgAdADYAHgA2AB8ANgAqADYAKwA2ACwANgAtADYALwA2ADAANgA1ADYANgA2ADcANgBDADYARAA2AEUANgBGADYARwA2AEgANgBJADYASgA2AEsANgBMADYATQA2AE4ANgBPADYAUAA2AFwANgBeADYAXwA2AGAANgBhADYAlwA2AJgANgCuADYAsAA2ALEANgC3ADYAuAA2ALkANgC6ABkAuwAZAL4AGQC/ABkAwAAZAMMAGQDFABkAyAA2AMkANgDKADYAywA2AMwANgDNADYAzgA2AM8ANgDQADYA0gA2ANMANgDUADYA1QA2ANYAPgDXAD4A2AA+ANkAPgDaAD4A2wA+ANwAPgDoAD4A6gA+AOsAPgDsAD4A7QA+APQANgD1ADYA+wA2APwANgD9ADYA/gA2AQsAPgEiADYDPwA2A0AANgNBADYDQgA2A0QANgNFADYDRgA2A0cAPgNIAD4DSwA2A1oANgNbADYDXgA2A2sAGQNtABkDbwA2A3UANgOMADYDjQA2A44ANgOPADYDkQA2A5IANgOTADYDlAA+A5UAPgOYADYDpwA+AAMAaf+JAGr/iQB5/64ADAAB/7IAAv+yAAP/sgAE/7IABf+yAAb/sgAH/7IACP+yAAn/sgAK/7IAC/+yA1j/sgAEAGj/XgBp/14Aav9eA6b/XgADAHb/jwB3/4oAeP+KAAIAaf+JAGr/iQAIANH/+QD2//kA9//5APj/+QD5//kA+v/5A0r/+QOX//kAAQOiAEoACQC6AD0AuwA9AL4APQC/AD0AwAA9AMMAPQDFAD0DawA9A20APQADAPv//gHK/7YB4v/CAAEBMf/8AAEB4wAdAAsA0QApAPYAKQD3ACkA+AApAPkAKQD6ACkBeQApAeMAHQNKACkDlwApA6MARQAMALoAWAC7AFgAvgBYAL8AWADAAFgAwwBYAMUAWADGAFgAxwBYA2sAWANtAFgDbgBYAAYAvABOAMEATgDCAE4BJgAHAeMAAANsAE4ACQC6AFgAuwBYAL4AWAC/AFgAwABYAMMAWADFAFgDawBYA20AWAADAL0ARgEmAAcB4wAAAAEAwABSAF4ADABGABMARgAUAEYAFQBGABYARgAXAEYAGABGABkARgAaAEYAGwBGABwARgAdAEYAHgBGAB8ARgAqAEYAKwBGACwARgAtAEYALwBGADAARgA1AEYANgBGADcARgBDAEYARABGAEUARgBGAEYARwBGAEgARgBJAEYASgBGAEsARgBMAEYATQBGAE4ARgBPAEYAUABGAFwARgBeAEYAXwBGAGAARgBhAEYAlwBGAJgARgCuAEYAsABGALEARgC3AEYAuQBGAMgARgDJAEYAygBGAMsARgDMAEYAzQBGAM4ARgDPAEYA0ABGANIARgDTAEYA1ABGANUARgD0AEYA9QBGAPsARgD8AEYA/QBGAP4ARgEiAEYBlwBGAfEARgKmAEYDPwBGA0AARgNBAEYDQgBGA0QARgNFAEYDRgBGA0sARgNaAEYDWwBGA14ARgNvAEYDdQBGA4wARgONAEYDjgBGA48ARgORAEYDkgBGA5MARgOYAEYDyQBGAAEDogAsAAQAaP9pAGn/aQBq/2kDpv9pAAQAhv+aAIj/QgCL/3cAv/+2AAEB1f+7AAEBxf+7ABMBAP+AAVr/sAFu/7ABcP+wAXP/sAGa/7ABpP+wAcX/sAHQ/7AB0v+wAdX/sAHc/7AB3v+wAeH/sAHi/7ACq/+wAqz/sAKt/7ADfv+wACUA//+FAQD/hQEB/4UBAv+FAQP/hQEE/4UBBf+FAQb/hQEH/4UBCP+FAQn/hQEK/4UBGf+YAR7/rgEf/64BIP+uASH/rgFa/7ABbv+wAXD/sAFz/7ABmv+wAaT/sAHF/7AB0P+wAdL/sAHV/7AB3P+wAd7/sAHh/7AB4v+wAqv/sAKs/7ACrf+wA3H/hQNz/64Dfv+wAAIBAP+AAcX/XgAFAHr/pQB7/6UAfP+lAH3/pQNh/6UAEgFa/7UBbv+1AXD/tQFz/7UBmv+1AaT/tQHF/7UB0P+1AdL/tQHc/7UB3v+1AeH/tQHi/7UCq/+1Aqz/tQKt/7UDU/9FA37/tQASAVr/ngFu/54BcP+eAXP/ngGa/54BpP+eAcX/ngHQ/54B0v+eAdz/ngHe/54B4f+eAeL/ngKr/54CrP+eAq3/ngNT/0UDfv+eAAEDU/9FAAIB4wAdA6IASgABAcr/sgABAAIAAAAIAAEBTgAEAAAAoggmCCYIJggmCCYIJggmCCYIJggmCCAIIAggCCAIIAggCCAIIAgSCAwIDAf6B/oH1Ae2B9QHnAdiCCAIIAggCCAIIAggCCAIIAggCCAHVAggBxoG6AcaCAwIDAgMCAwIDAgMCAwIDAgMCAwIDAbGBrwGvAauBowGjAaMBowGggaCBoIGggZwBnAGcAZwBnAGcAZwBnAGcAZwBhYGDAYMBgwF+gXoBeIF3AXSBeIFyAXIBcIFuAWyBaAFoAWgBY4FsgWyBbIFsgWyBbIFsgWyBbIGcAZwBnAFiAZwBnAGcAZwBnAGcAZwBnAGcAV2BXAFcAV2BXYFdgV2BMYEZAQ6BBAD8gOoA5YFoAK4ArICsgKyArICnAf6B9QFyAWyBbIIJgggCCAIDAaMBoIF+gZwBXYGcAf6B9QFyAWyBbIIIAKcAloFyAACACwAAQAKAAAADQAUAAoAHwAfABIAQQBJABMAUQBaABwAXABdACYAaACBACgAjQCWAEIAoACgAEwArQCvAE0AvAC9AFAAwADCAFIAxwDJAFUAywDMAFgA0QDRAFoA2ADYAFsA3gDfAFwA9AD0AF4A9gELAF8BFgEYAHUBGgEdAHgBIgEiAHwBeAF4AH0BfAF8AH4BmQGZAH8BxQHFAIABywHLAIEB0QHRAIIB4gHjAIMB7AHvAIUB8wHzAIkDPwNAAIoDRANEAIwDSgNLAI0DWANZAI8DXwNiAJEDbANsAJUDcQNyAJYDdAN0AJgDjAONAJkDkQORAJsDlwOYAJwDowOjAJ4DpQOnAJ8AEABB/wwAQv8MAIb/rwCL/68Ao/+YAN7/mADf/5gBAf+vAQL/LwEb/7sBeP+7AZb/mAHA/1IBw/+vAcr/XgHj/4wABQB6/7sAe/+7AHz/uwB9/7sDYf+7AAEBeP+vADcADf+vAA7/rwAP/68AEP+vABH/rwAS/68AIP+vACH/rwAi/68AI/+vACT/rwAl/68AUf+vAFL/rwBT/68AVP+vAFX/rwBW/68AV/+vAFj/rwBZ/68AWv+vAFv/rwBd/68AaP+MAGn/jABq/4wAa/+vAGz/rwBt/68Abv+vAG//rwBw/68Acf+vAHL/rwBz/68AdP+vAHX/rwB2/14AxgDFAMcAxQEW/14BGv9eARv/XgEc/14BHf9eAz3/rwNZ/68DXP+vA1//rwNg/68DbgDFA3L/XgOK/68Dpv+MAAQAaP+MAGn/jABq/4wDpv+MABIAaP9eAGn/XgBq/14Adv9pAHf/aQB4/2kAef+MAHr/RgB7/0YAfP9GAH3/RgB+/4AAf/+AAID/gACB/4ADYf9GA2L/gAOm/14ABwB2/68Aef+jAHr/mAB7/5gAfP+YAH3/mANh/5gACgBo/68Aaf+vAGr/rwEW/5gBGv+YARv/mAEc/5gBHf+YA3L/mAOm/68ACgBo/3UAaf91AGr/dQB2/7sAev91AHv/dQB8/3UAff91A2H/dQOm/3UAGABo/4wAaf+MAGr/jAB2/4AAd/+vAHj/rwB6/2kAe/9pAHz/aQB9/2kBFv+7ARf/uwEY/7sBGv+7ARv/uwEc/7sBHf+7Aez/rwHt/68B7v+vAe//rwNh/2kDcv+7A6b/jAAqAAH/rwAC/68AA/+vAAT/rwAF/68ABv+vAAf/rwAI/68ACf+vAAr/rwAL/68AQf+vAEL/rwBo/4wAaf+MAGr/jAB2/5gAfv+vAH//rwCA/68Agf+vAZn/mAGt/4wBsf+MAbP/AAG0/wABvv8vAb//LwHA/y8DTf8vA1D/jANS/4wDVv8AA1f/AANY/68DYv+vA3f/LwN4/y8De/8vA5r/AAOb/wADpv+MAAEBeP+7AAQAav+AAcD/aQHK/7sB4/9eAAEAav9pAAQBrf91AbH/dQNQ/3UDUv91AAQAaP+YAGn/mABq/5gDpv+YAAEByv/GAAIDogBFA6MARQABA6IARQACAcr/UgHi/3UAAgDHAEUCpgCXAAECpgCXAAEAvQBRAAQAxgBFAMcARQKmAJcDbgBFAAQAvgBFAMAARQDHAEUCpgCXAAIAwQBRAeP/4wAWAGgARQBpAEUAagBFALgAUQC6AEUAuwBFALwAUQC9AFEAvgBFAL8ARQDAAFEAwQBRAMIAUQDDAEUAxQBFAMYAUQDHAFEDawBFA2wAUQNtAEUDbgBRA6YARQAEAGr/aQHK/68B4v+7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//8ATP5IBIQGEwYmALIAAAAHA78AogAA//8ATP5IBIQGDwYmALIAAAAHA8EAtgAA//8ATP5IBIQGFQYmALIAAAAHA74BTAAA//8ATP5IBIQGjgYmALIAAAAHA9QBZQAAAAEAewAABHAF0gAWAABBESERIREjNjYzMhYWFREhETQmIyIGBgGl/tYBJh8ttY5zrF/+1WpfP2E3Anr9hgXS/WiMmmS8hP1EAodpdTdo////8QAABHAF0gYmALcAAAAHA8//dAIm////ggAABHAHlQYmALcAAAAHA7//QQGC//8AagAAAbUGFQYmALsAAAAGA77vAAABAHsAAAGlBFAAAwAAcxEhEXsBKgRQ+7AA////mgAAAoYGDgYmALsAAAAHA73+mwAA////tQAAAmsGAgYmALsAAAAHApX/EQAA////0wAAAaUGEwYmALsAAAAHApP/RwAA//8AewAAAkwGEwYmALsAAAAGApINAP///4UAAAKbBhMGJgC7AAAABwO//0UAAP///+4AAAIxBdYGJgC7AAAABwKU/1oAAP///7cAAAJoBg8GJgC7AAAABwPB/1kAAP////z+VAHMBhUGJgC7AAAAJgPEuwAABgO+7wAAAf/J/l4BpgRQAAwAAFMhERYGBiMjNTMyNjV6ASsBYLV+Si5IOwRQ+3B7nEvsP0H//wBq/l4D1QYVBCYAuwAAACYDvu8AACcAxAIgAAAABwO+Ag8AAP///8n+XgG2BhUGJgDEAAAABgO+7wD///+F/l4CmwYTBiYAxAAAAAcDv/9FAAAAAwB7AAAEkgXSAAYACgAOAABBETMBIQEjAREhESEBNwEBiSsBbgFb/h5G/iYBKgGO/rHHAecBQgFmAaj91v3aBdL6LgHj1P1JAP//AHv+IQSSBdIGJgDIAAAABwKRAUQAAAABAHsAAAGlBdIAAwAAQREhEQGl/tYF0vouBdL////oAAACNgXSBiYAygAAAAYD0ugA//8AewAAA3YF0gQmAMoAAAAHAb8BiAJQ//8AewAAAkwHlQYmAMoAAAAHApIADQGC//8ALP4hAaUF0gYmAMoAAAAGApH6AP//AHsAAAMLBh0EJgDKAAAABwPGAYwAAAABAHv/+wJXBdIADwAARSImNREhERQWMzI2NxcGBgHJraEBKiYuFRoKJRdKBZCWBLH7djUvAwPdBgz//wAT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]==];

Library.InterWidthsSemiBold = {
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        504, 620, 1038, 1306, 1327, 2012, 1344, 640, 740, 740, 1093, 1366, 615, 941, 615, 763,
        1341, 847, 1259, 1292, 1354, 1245, 1295, 1163, 1295, 1295, 615, 633, 1366, 1366, 1366, 1117,
        2045, 1475, 1342, 1503, 1467, 1237, 1197, 1527, 1513, 554, 1175, 1425, 1151, 1870, 1537, 1565,
        1312, 1571, 1332, 1327, 1337, 1493, 1472, 2071, 1456, 1443, 1325, 740, 763, 740, 974, 961,
        685, 1161, 1261, 1176, 1261, 1194, 778, 1264, 1236, 522, 523, 1151, 522, 1829, 1235, 1229,
        1261, 1261, 794, 1105, 722, 1236, 1181, 1700, 1146, 1183, 1132, 916, 721, 916, 1366, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        504, 621, 1176, 1276, 1522, 1142, 634, 1150, 1235, 1860, 932, 1277, 1366, 0, 1346, 900,
        926, 1366, 902, 922, 685, 1243, 1215, 615, 668, 636, 985, 1277, 1673, 1749, 1833, 1117,
        1475, 1475, 1475, 1475, 1475, 1475, 2069, 1503, 1237, 1237, 1237, 1237, 554, 554, 554, 554,
        1534, 1537, 1565, 1565, 1565, 1565, 1565, 1366, 1565, 1493, 1493, 1493, 1493, 1443, 1334, 1304,
        1161, 1161, 1161, 1161, 1161, 1161, 1854, 1176, 1194, 1194, 1194, 1194, 522, 522, 522, 522,
        1203, 1235, 1229, 1229, 1229, 1229, 1229, 1366, 1229, 1236, 1236, 1236, 1236, 1183, 1262, 1183
};

Library.InterWidthsBold = {
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        475, 651, 1094, 1318, 1340, 2044, 1364, 663, 752, 752, 1134, 1379, 643, 948, 643, 784,
        1370, 864, 1275, 1310, 1376, 1264, 1316, 1176, 1317, 1316, 643, 658, 1379, 1379, 1379, 1149,
        2076, 1514, 1347, 1509, 1469, 1244, 1200, 1530, 1516, 565, 1186, 1457, 1154, 1891, 1544, 1567,
        1320, 1577, 1342, 1340, 1353, 1486, 1510, 2106, 1493, 1478, 1347, 752, 784, 752, 986, 975,
        716, 1176, 1276, 1190, 1276, 1204, 803, 1278, 1258, 544, 544, 1174, 544, 1855, 1258, 1241,
        1276, 1276, 819, 1129, 751, 1258, 1207, 1726, 1169, 1211, 1150, 947, 750, 947, 1379, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        475, 652, 1190, 1295, 1549, 1157, 683, 1150, 1258, 1862, 940, 1332, 1379, 1344, 1345, 877,
        930, 1379, 913, 937, 716, 1272, 1214, 643, 735, 653, 992, 1332, 1707, 1777, 1864, 1149,
        1514, 1514, 1514, 1514, 1514, 1514, 2092, 1509, 1244, 1244, 1244, 1244, 565, 565, 565, 565,
        1551, 1544, 1567, 1567, 1567, 1567, 1567, 1379, 1567, 1486, 1486, 1486, 1486, 1478, 1359, 1334,
        1176, 1176, 1176, 1176, 1176, 1176, 1853, 1190, 1204, 1204, 1204, 1204, 544, 544, 544, 544,
        1216, 1258, 1241, 1241, 1241, 1241, 1241, 1379, 1241, 1258, 1258, 1258, 1258, 1211, 1276, 1211
};

function Library:SetupFonts()
    local function LoadFace(FileName, EncodedData, Candidates)
        local Asset = Library:LoadCustomAsset(FileName, EncodedData, Candidates);
        if not Asset then
            return nil;
        end;
        local Ok, Face = pcall(function()
            return Font.new(Asset);
        end);
        if Ok and Face then
            return Face;
        end;
        return nil;
    end;
    Library.FontFace = LoadFace('Alacrity/assets/Inter-SemiBold.ttf', Library.InterSemiBoldData, { 'Inter-SemiBold.ttf' });
    Library.FontFaceBold = LoadFace('Alacrity/assets/Inter-Bold.ttf', Library.InterBoldData, { 'Inter-Bold.ttf' });
    if not Library.FontFaceBold then
        Library.FontFaceBold = Library.FontFace;
    end;
    Library.HudTextWidths = {};
    Library.HudTextPending = {};
    Library.UseInterFont = Library.FontFace ~= nil;
end;

Library:SetupFonts();

function Library:ApplyFontFace(Instance, Style)
    if not Instance then
        return;
    end;
    if not Instance:IsA('TextLabel') and not Instance:IsA('TextBox') and not Instance:IsA('TextButton') then
        return;
    end;
    local Face;
    if Style == 'Bold' then
        Face = Library.FontFaceBold or Library.FontFace;
    elseif Style == 'Medium' then
        Face = Library.FontFace or Library.FontFaceBold;
    else
        Face = Library.FontFace;
    end;
    if not Face then
        return;
    end;
    pcall(function()
        Instance.FontFace = Face;
    end);
end;

function Library:ApplyFontStyle(Instance, Style)
    if not Instance then
        return;
    end;
    Style = Style or 'Regular';
    Instance:SetAttribute('LibraryFontStyle', Style);
    Library:ApplyFontFace(Instance, Style);
end;

Library.DefaultLogoData = [==[iVBORw0KGgoAAAANSUhEUgAAABEAAAAOCAYAAADJ7fe0AAABqElEQVR4ASySi7msIAyEJzYgVHTdysTK9FYEVpDzD5hP8pwMIbubkFBMLVu7WlJqOWupWUs5V8Y6jJrHkfAmSSrtc5KUphQagTdFShGN+CCWwJLBEgWGeJvWvk+GEoQb3OgGp8FJoZsSRlPS5E4QbZ8Fb8+HrOJc5NacSJpDtZZb00P7Qi3hOYDwYxmVUk1wkPqI9ZhCHid1lLKf9BOl4JMFEgIiay8yItmDHlASzJl5Tf5Ehx4pWi31cG1hpG8nqRCS0YTXe/8JSVDjHTQmkR4TUrZ/UtKSEDsJWfa9nLYstlV+GYOpPKwDPJ7ysJYSUj+r8GwyNGyMr/WMaEyv8Y4rzQAj9W8fwmqSkbsoCWzb635IoW3fKzdEkyUTmzIgiYMzW2cQCul8h5/nwkze/Cnkxf5z6HQf46qlno5pmFMJxuQJBoM5vF/qczI/da/1hiQU0sPSGiBGlmNNAS3mx/9v14Wyl+P14lMNwicyn22MfvXRf4MpAhQ3TjJxexKvb1XIKSJOKWT86OPn6ZlEEpRovvz89ACPl+5af/scHwD1XH4IKiGhPwAAAP//qUhb5QAAAAZJREFUAwBovsdL4oW+CQAAAABJRU5ErkJggg===]==];

Library.CustomLogoURL   = nil;
Library.CustomLogoFile  = nil;
Library.CustomLogoSize  = nil;

function Library:GetCustomLogoAspect()
    local Size = Library.CustomLogoSize;
    if Size and type(Size.X) == 'number' and type(Size.Y) == 'number' and Size.X > 0 and Size.Y > 0 then
        return Size.X / Size.Y;
    end;
    return nil;
end;

function Library:GetWatermarkLogoSize()
    local Aspect = Library:GetCustomLogoAspect();
    if not Aspect then
        return 15, 12;
    end;
    local H = math.min(12, 15 / Aspect);
    return H * Aspect, H;
end;

function Library:RefreshIntroLogo()
    local Intro = Library.Intro;
    if not Intro or not Intro.Frame then
        return;
    end;
    local Frame = Intro.Frame;
    if Library.LogoAsset then
        if Intro.SplashFallback then
            pcall(function() Intro.SplashFallback:Destroy() end);
            Intro.SplashFallback = nil;
        end;
        if Intro.Splash and Intro.Splash.Parent then
            Intro.Splash.Image = Library.LogoAsset;
            if Library.LogoAssetNeedsCrop then
                Intro.Splash.ImageRectOffset = Library.LogoCropOffset or Vector2.new(0, 0);
                Intro.Splash.ImageRectSize = Library.LogoCropSize or Vector2.new(0, 0);
            else
                Intro.Splash.ImageRectOffset = Vector2.new(0, 0);
                Intro.Splash.ImageRectSize = Vector2.new(0, 0);
            end;
        else
            if Intro.Splash then
                pcall(function() Intro.Splash:Destroy() end);
            end;
            Intro.Splash = Library:Create('ImageLabel', {
                Name = 'Splash';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                AnchorPoint = Vector2.new(0.5, 0.5);
                Position = UDim2.fromScale(0.5, 0.5);
                Image = Library.LogoAsset;
                ImageColor3 = Color3.new(1, 1, 1);
                ImageTransparency = 1;
                ScaleType = Enum.ScaleType.Fit;
                Size = UDim2.fromOffset(0, 0);
                ZIndex = 1001;
                Parent = Frame;
            });
        end;
    else
        if Intro.Splash then
            pcall(function() Intro.Splash:Destroy() end);
            Intro.Splash = nil;
        end;
        if not (Intro.SplashFallback and Intro.SplashFallback.Parent) then
            if Intro.SplashFallback then
                pcall(function() Intro.SplashFallback:Destroy() end);
            end;
            Intro.SplashFallback = Library:CreateLabel({
                Name = 'Splash';
                AnchorPoint = Vector2.new(0.5, 0.5);
                Position = UDim2.fromScale(0.5, 0.5);
                Text = 'A';
                Font = Library.FontBold;
                TextSize = 96;
                TextColor3 = Color3.new(1, 1, 1);
                TextTransparency = 1;
                ZIndex = 1001;
                Parent = Frame;
            });
        end;
    end;
end;

function Library:RefreshWindowLogos()
    local Size = Library.CustomLogoSize;
    local BoxW, BoxH = 24, 18;
    if Size and type(Size.X) == 'number' and type(Size.Y) == 'number' and Size.X > 0 and Size.Y > 0 then
        BoxW, BoxH = Size.X, Size.Y;
    end;
    local Aspect = Library:GetCustomLogoAspect() or (17 / 14);
    for _, Window in ipairs(Library.Windows or {}) do
        local Pill = Window.LogoPill;
        if Pill then
            if Library.LogoAsset then
                local Image = Pill:FindFirstChild('LogoImage');
                if not Image then
                    local Old = Pill:FindFirstChild('LogoFallback');
                    if Old then Old:Destroy() end;
                    Image = Library:Create('ImageLabel', {
                        Name = 'LogoImage';
                        BackgroundColor3 = Library.MainColor;
                        BackgroundTransparency = 1;
                        ImageColor3 = Library.MainColor;
                        ImageTransparency = 0;
                        ScaleType = Enum.ScaleType.Fit;
                        AnchorPoint = Vector2.new(0.5, 0.5);
                        Position = UDim2.fromScale(0.5, 0.5);
                        Size = UDim2.fromOffset(BoxW, BoxH);
                        ZIndex = 4;
                        Parent = Pill;
                    });
                    Library:AddToRegistry(Image, { ImageColor3 = 'MainColor' });
                    Library:Create('UIAspectRatioConstraint', {
                        AspectRatio = Aspect;
                        AspectType = Enum.AspectType.FitWithinMaxSize;
                        DominantAxis = Enum.DominantAxis.Width;
                        Parent = Image;
                    });
                end;
                Image.Image = Library.LogoAsset;
                Image.Size = UDim2.fromOffset(BoxW, BoxH);
                if Library.LogoAssetNeedsCrop then
                    Image.ImageRectOffset = Library.LogoCropOffset or Vector2.new(0, 0);
                    Image.ImageRectSize = Library.LogoCropSize or Vector2.new(0, 0);
                else
                    Image.ImageRectOffset = Vector2.new(0, 0);
                    Image.ImageRectSize = Vector2.new(0, 0);
                end;
                local Constraint = Image:FindFirstChildOfClass('UIAspectRatioConstraint');
                if Constraint then
                    Constraint.AspectRatio = Aspect;
                end;
                Window.LogoImage = Image;
                Window.LogoFallback = nil;
            else
                local Image = Pill:FindFirstChild('LogoImage');
                if Image then Image:Destroy() end;
                local Fallback = Pill:FindFirstChild('LogoFallback');
                if not Fallback then
                    Fallback = Library:CreateLabel({
                        Name = 'LogoFallback';
                        Size = UDim2.fromScale(1, 1);
                        Text = 'A';
                        Font = Library.FontBold;
                        TextSize = Library.FontSize + 2;
                        TextColor3 = Library.MainColor;
                        TextXAlignment = Enum.TextXAlignment.Center;
                        TextYAlignment = Enum.TextYAlignment.Center;
                        ZIndex = 4;
                        Parent = Pill;
                    });
                    Library:AddToRegistry(Fallback, { TextColor3 = 'MainColor' });
                end;
                Window.LogoImage = nil;
                Window.LogoFallback = Fallback;
            end;
        end;
    end;
end;

function Library:SyncLogoVisuals()
    if Library.RefreshIntroLogo then
        Library:RefreshIntroLogo();
    end;
    if Library.RefreshWatermarkLogo then
        Library:RefreshWatermarkLogo();
    end;
    if Library.RefreshWindowLogos then
        Library:RefreshWindowLogos();
    end;
end;

function Library:ResolveLogo()
    local Resolved = false;
    if Library.CustomLogoURL and type(writefile) == 'function' and type(getcustomasset) == 'function' then
        local Ok, Asset = pcall(function()
            local file = 'Alacrity/assets/CustomLogo_' .. tostring(#Library.CustomLogoURL) .. '.png';
            if not isfile(file) then
                writefile(file, game:HttpGet(Library.CustomLogoURL));
            end;
            return getcustomasset(file);
        end);
        if Ok and Asset then
            Library.LogoAsset = Asset;
            Library.LogoAssetNeedsCrop = false;
            Library.LogoCropOffset = Vector2.new(0, 0);
            Library.LogoCropSize = Vector2.new(0, 0);
            Resolved = true;
        end;
    end;

    if not Resolved and Library.CustomLogoFile and type(getcustomasset) == 'function' then
        local Ok, Asset = pcall(function()
            return getcustomasset(Library.CustomLogoFile);
        end);
        if Ok and Asset then
            Library.LogoAsset = Asset;
            Library.LogoAssetNeedsCrop = false;
            Library.LogoCropOffset = Vector2.new(0, 0);
            Library.LogoCropSize = Vector2.new(0, 0);
            Resolved = true;
        end;
    end;

    if not Resolved and type(writefile) == 'function' and type(getcustomasset) == 'function' then
        local Ok, Asset = pcall(function()
            local file = 'Alacrity/assets/Logo.png';
            if not isfile(file) then
                writefile(file, DecodeBase64(Library.DefaultLogoData));
            end;
            return getcustomasset(file);
        end);
        if Ok and Asset then
            Library.LogoAsset = Asset;
            Library.LogoAssetNeedsCrop = false;
            Library.LogoCropOffset = Vector2.new(0, 0);
            Library.LogoCropSize = Vector2.new(0, 0);
            Resolved = true;
        end;
    end;

    if not Resolved then
        Library.LogoAsset = nil;
        Library.LogoAssetNeedsCrop = false;
        Library.LogoCropOffset = Vector2.new(0, 0);
        Library.LogoCropSize = Vector2.new(0, 0);
    end;
    Library:SyncLogoVisuals();
end;

Library:ResolveLogo();

Library.IconSheetData = [==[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]==];

Library.IconSheetAsset = Library:LoadCustomAsset('Alacrity/assets/Icons.png', Library.IconSheetData, { 'AlacrityIcons.png' });
Library.IconSheetSize = 32;

Library.IconIndices = {
    crosshair = 0, rage = 0, combat = 0, aimbot = 0, aim = 0, weapon = 0,
    target = 1, legit = 1, trigger = 1,
    eye = 2, player = 2, visuals = 2, visual = 2, esp = 2,
    globe = 3, world = 3, map = 3,
    sparkle = 4, skins = 4, skin = 4,
    sliders = 5, misc = 5,
    folder = 6, config = 6, settings = 6,
    grid = 7, home = 7, main = 7, dashboard = 7,
    user = 8, character = 8, avatar = 8,
};
function Library:GetIconIndex(Icon)
    if type(Icon) == 'number' then
        return math.clamp(math.floor(Icon), 0, 8);
    end;
    local Key = tostring(Icon or ''):lower();
    if Library.IconIndices[Key] ~= nil then
        return Library.IconIndices[Key];
    end;
    if Key:find('rage', 1, true) or Key:find('combat', 1, true) or Key:find('aim', 1, true) or Key:find('weapon', 1, true) or Key:find('gun', 1, true) then
        return 0;
    elseif Key:find('legit', 1, true) or Key:find('trigger', 1, true) or Key:find('target', 1, true) then
        return 1;
    elseif Key:find('visual', 1, true) or Key:find('esp', 1, true) or Key:find('player', 1, true) then
        return 2;
    elseif Key:find('world', 1, true) or Key:find('map', 1, true) or Key:find('scene', 1, true) then
        return 3;
    elseif Key:find('skin', 1, true) or Key:find('spark', 1, true) then
        return 4;
    elseif Key:find('misc', 1, true) or Key:find('slider', 1, true) then
        return 5;
    elseif Key:find('config', 1, true) or Key:find('setting', 1, true) or Key:find('folder', 1, true) then
        return 6;
    elseif Key:find('char', 1, true) or Key:find('user', 1, true) or Key:find('avatar', 1, true) then
        return 8;
    end;
    return 7;
end;

function Library:SetFontSize(Size)
    Library.FontSize = Size
    for _, descendant in pairs(ScreenGui:GetDescendants()) do
        if descendant:IsA("TextLabel") or descendant:IsA("TextBox") or descendant:IsA("TextButton") then
            local offset = descendant:GetAttribute("FontSizeOffset")
            if offset then
                descendant.TextSize = Size + offset
            end
        end
    end
    local mobileUI = CoreGui:FindFirstChild("AlacrityMobileUI")
    if mobileUI then
        for _, descendant in pairs(mobileUI:GetDescendants()) do
            if descendant:IsA("TextLabel") or descendant:IsA("TextBox") or descendant:IsA("TextButton") then
                local offset = descendant:GetAttribute("FontSizeOffset")
                if offset then
                    descendant.TextSize = Size + offset
                end
            end
        end
    end
end

local RainbowStep = 0
local Hue = 0

function Library:CreateAnimation(Speed, Initial, OnUpdate)
    local Animation = {
        Speed = Speed or 12;
        Value = Initial or 0;
        Target = Initial or 0;
        OnUpdate = OnUpdate;
    };
    table.insert(Library.Animations, Animation);
    return Animation;
end;

function Library:CreateTicker(OnUpdate)
    local Ticker = {
        Speed = 0;
        Value = 0;
        Target = 0;
        Tick = true;
        OnUpdate = OnUpdate;
    };
    table.insert(Library.Animations, Ticker);
    return Ticker;
end;

function Library:StepAnimations(Delta)
    Delta = Delta or 0;
    for _, Animation in next, Library.Animations do
        if Animation.Tick then
            if Animation.OnUpdate then
                Animation.OnUpdate(Animation.Value, Delta);
            end;
            continue;
        end;
        local Target = Animation.Target;
        local Current = Animation.Value;
        if Current ~= Target then
            local New = Current + (Target - Current) * math.min(Animation.Speed * Delta, 1);
            if math.abs(Target - New) < 0.001 then
                New = Target;
            end;
            Animation.Value = New;
            if Animation.OnUpdate then
                Animation.OnUpdate(New, Delta);
            end;
        end;
    end;
end;

local function SmoothStep(Edge0, Edge1, X)
    local T = math.clamp((X - Edge0) / (Edge1 - Edge0), 0, 1);
    return T * T * (3 - 2 * T);
end;
Library.SmoothStep = SmoothStep;

function Library:OutCubic(T)
    local U = 1 - math.clamp(T, 0, 1);
    return 1 - U * U * U;
end;

local VELOCITY_BIND_MODES = { 'toggle', 'hold on', 'hold off' };
local LEGACY_BIND_KEYS = {
    mb1 = 'lmb', lmb = 'lmb', mousebutton1 = 'lmb', mouse1 = 'lmb', touch = 'lmb';
    mb2 = 'rmb', rmb = 'rmb', mousebutton2 = 'rmb', mouse2 = 'rmb';
    mb3 = 'mmb', mmb = 'mmb', mousebutton3 = 'mmb', mouse3 = 'mmb';
    mb4 = 'mb4', x1 = 'mb4', xbutton1 = 'mb4';
    mb5 = 'mb5', x2 = 'mb5', xbutton2 = 'mb5';
    shift = 'shift', leftshift = 'shift', rightshift = 'shift';
    ctrl = 'ctrl', control = 'ctrl', leftctrl = 'ctrl', rightctrl = 'ctrl', leftcontrol = 'ctrl', rightcontrol = 'ctrl';
    alt = 'alt', leftalt = 'alt', rightalt = 'alt', leftmenu = 'alt', rightmenu = 'alt', menu = 'alt';
    space = 'space', spacebar = 'space';
    enter = 'enter', ['return'] = 'enter', keypadenter = 'enter';
    esc = 'esc', escape = 'esc';
    tab = 'tab';
    caps = 'caps', capslock = 'caps';
    insert = 'insert';
    delete = 'delete', del = 'delete';
    home = 'home';
    ['end'] = 'end';
    pgup = 'pgup', pageup = 'pgup', prior = 'pgup';
    pgdn = 'pgdn', pagedown = 'pgdn', ['next'] = 'pgdn';
    left = 'left', leftarrow = 'left';
    right = 'right', rightarrow = 'right';
    up = 'up', uparrow = 'up';
    down = 'down', downarrow = 'down';
};
local LEGACY_DIGIT_KEYS = { zero = '0', one = '1', two = '2', three = '3', four = '4', five = '5', six = '6', seven = '7', eight = '8', nine = '9' };
for Index = 1, 12 do
    LEGACY_BIND_KEYS['f' .. Index] = 'f' .. Index;
end;

local function NormalizeBindKey(Key)
    if type(Key) ~= 'string' then
        return nil;
    end;
    local Raw = Key:gsub('^%s+', ''):gsub('%s+$', '');
    if Raw == '' then
        return nil;
    end;
    local Lower = Raw:lower();
    if Lower == 'none' or Lower == 'null' or Lower == 'nil' then
        return nil;
    end;
    Lower = Lower:gsub('^enum%.keycode%.', ''):gsub('^enum%.userinputtype%.', '');
    if #Lower == 1 then
        if Lower:match('[a-z]') then
            return Lower:upper();
        elseif Lower:match('%d') then
            return Lower;
        end;
    end;
    local Mapped = LEGACY_BIND_KEYS[Lower];
    if Mapped then
        return Mapped;
    end;
    if LEGACY_DIGIT_KEYS[Lower] then
        return LEGACY_DIGIT_KEYS[Lower];
    end;
    return 'unknown';
end;
Library.NormalizeBindKey = NormalizeBindKey;

local function BindKeyName(Key)
    if Key == nil or Key == '' or Key == 'None' or Key == 'none' then
        return 'none';
    end;
    return tostring(Key);
end;
Library.BindKeyName = BindKeyName;

local function NormalizeLegacyMode(Mode)
    if type(Mode) ~= 'string' then
        return 'Toggle';
    end;
    local Lower = Mode:lower();
    if Lower == 'always' then
        return 'Always';
    elseif Lower == 'hold' or Lower == 'hold on' or Lower == 'hold_on' or Lower == 'holdon' then
        return 'Hold';
    elseif Lower == 'hold off' or Lower == 'hold_off' or Lower == 'holdoff' then
        return 'HoldOff';
    end;
    return 'Toggle';
end;
Library.NormalizeLegacyMode = NormalizeLegacyMode;

local function BindModeFromLegacy(Mode)
    if Mode == 'Always' then
        return 'always';
    elseif Mode == 'Hold' then
        return 'hold on';
    elseif Mode == 'HoldOff' then
        return 'hold off';
    end;
    return 'toggle';
end;
Library.BindModeFromLegacy = BindModeFromLegacy;

local function LegacyModeFromBind(Mode)
    if Mode == 'always' then
        return 'Always';
    elseif Mode == 'hold on' then
        return 'Hold';
    elseif Mode == 'hold off' then
        return 'HoldOff';
    end;
    return 'Toggle';
end;
Library.LegacyModeFromBind = LegacyModeFromBind;

local function NormalizeBindMode(Mode)
    if type(Mode) ~= 'string' then
        return 'toggle';
    end;
    local Lower = Mode:lower();
    if Lower == 'always' then
        return 'always';
    elseif Lower == 'hold on' or Lower == 'hold' or Lower == 'hold_on' or Lower == 'holdon' then
        return 'hold on';
    elseif Lower == 'hold off' or Lower == 'hold_off' or Lower == 'holdoff' then
        return 'hold off';
    end;
    return 'toggle';
end;
Library.NormalizeBindMode = NormalizeBindMode;

local function BindModeName(Mode)
    if Mode == 'hold on' or Mode == 'hold off' or Mode == 'always' then
        return Mode;
    end;
    return 'toggle';
end;
Library.BindModeName = BindModeName;

local function ByteColor(Color, Alpha)
    return {
        R = math.floor(Color.R * 255 + 0.5);
        G = math.floor(Color.G * 255 + 0.5);
        B = math.floor(Color.B * 255 + 0.5);
        A = Alpha == nil and 255 or Alpha;
    };
end;
local function CopyByteColor(C)
    return { R = C.R, G = C.G, B = C.B, A = C.A };
end;
local function MixByteColor(A, B, T)
    T = math.clamp(T or 0, 0, 1);
    return {
        R = math.floor(A.R + (B.R - A.R) * T + 0.5);
        G = math.floor(A.G + (B.G - A.G) * T + 0.5);
        B = math.floor(A.B + (B.B - A.B) * T + 0.5);
        A = math.floor(A.A + (B.A - A.A) * T + 0.5);
    };
end;
local function LightenByteColor(C, Factor)
    return {
        R = math.min(math.floor(C.R * Factor), 255);
        G = math.min(math.floor(C.G * Factor), 255);
        B = math.min(math.floor(C.B * Factor), 255);
        A = C.A;
    };
end;
local function DarkenByteColor(C, Factor)
    return {
        R = math.floor(C.R * Factor);
        G = math.floor(C.G * Factor);
        B = math.floor(C.B * Factor);
        A = C.A;
    };
end;
local function ByteToColor3(C)
    return Color3.fromRGB(math.clamp(C.R, 0, 255), math.clamp(C.G, 0, 255), math.clamp(C.B, 0, 255));
end;
local function ByteTransparency(C)
    return 1 - (math.clamp(C.A, 0, 255) / 255);
end;
local function WithAlpha(C, A)
    local Copy = CopyByteColor(C);
    Copy.A = math.clamp(math.floor(A), 0, 255);
    return Copy;
end;

function Library:GetStyleTokens()
    local Main = Library.MainColor;
    local Back = Library.BackgroundColor;
    local Font = Library.FontColor;
    local Accent = Library.AccentColor;
    return {
        window_bg = ByteColor(Back, 175);
        popup_bg = ByteColor(Back, 170);
        combo_popup_bg = ByteColor(Back, 170);
        child_bg = ByteColor(Main, 82);
        keybind_bg = ByteColor(Main, 82);
        keybind_border = { R = 0, G = 0, B = 0, A = 0 };
        keybind_waiting = ByteColor(Accent, 255);
        accent = ByteColor(Accent, 255);
        text = ByteColor(Font, 235);
        text_dim = ByteColor(Accent, 82);
        checkbox_mark_icon = ByteColor(Main, 255);
        combo_popup_item_hovered = ByteColor(Main, 120);
        combo_popup_item_selected = ByteColor(Accent, 42);
        popup_border = { R = 0, G = 0, B = 0, A = 0 };
    };
end;

local function NewTween()
    return { From = 0, To = 0, Value = 0, Target = 0, Duration = 0.2, Elapsed = 0, Finished = true };
end;
local function FadeStart(Tween, To, Duration)
    Tween.From = Tween.Value;
    Tween.To = To;
    Tween.Target = To;
    Tween.Duration = Duration;
    Tween.Elapsed = 0;
    Tween.Finished = false;
end;
local function TweenStep(Tween, Delta)
    if Tween.Finished then
        return Tween.Value;
    end;
    Tween.Elapsed = Tween.Elapsed + Delta;
    if Tween.Elapsed >= Tween.Duration then
        Tween.Value = Tween.To;
        Tween.Finished = true;
        return Tween.Value;
    end;
    local T = Tween.Elapsed / Tween.Duration;
    local Ease = 1 - (1 - T) * (1 - T);
    Tween.Value = Tween.From + (Tween.To - Tween.From) * Ease;
    return Tween.Value;
end;
local function TweenVisible(Tween)
    return Tween.Target > 0 or not Tween.Finished;
end;
local function NewSpring(Value)
    return { Value = Value or 0, Target = Value or 0, Velocity = 0, Stiffness = 200, Damping = 20 };
end;
local function SpringSnap(Spring, Value)
    Spring.Value = Value;
    Spring.Target = Value;
    Spring.Velocity = 0;
end;
local function SpringStep(Spring, Delta)
    if Delta <= 0 then
        return Spring.Value;
    end;
    local Diff = Spring.Target - Spring.Value;
    local Accel = Diff * Spring.Stiffness - Spring.Velocity * Spring.Damping;
    Spring.Velocity = Spring.Velocity + Accel * Delta;
    Spring.Value = Spring.Value + Spring.Velocity * Delta;
    return Spring.Value;
end;
Library.NewTween = NewTween;
Library.FadeStart = FadeStart;
Library.TweenStep = TweenStep;
Library.TweenVisible = TweenVisible;
Library.NewSpring = NewSpring;
Library.SpringSnap = SpringSnap;
Library.SpringStep = SpringStep;

local function PointInRect(X, Y, RX, RY, RW, RH)
    return X >= RX and X <= RX + RW and Y >= RY and Y <= RY + RH;
end;
Library.PointInRect = PointInRect;

function Library:GetPointerPosition()
    local X = (Mouse and Mouse.X) or 0;
    local Y = (Mouse and Mouse.Y) or 0;
    return X, Y;
end;

local function InputPosition(Input)
    local Pos = Input and Input.Position;
    if Pos ~= nil then
        local X, Y = Pos.X, Pos.Y;
        if type(X) == 'number' and type(Y) == 'number' then
            return X, Y;
        end;
    end;
    return Library:GetPointerPosition();
end;
Library.InputPosition = InputPosition;

function Library:GetWindowBounds(Inst)
    local Top = Inst;
    local Cur = Inst;
    while Cur do
        if Cur == Library.ScreenGui or Cur.Parent == nil then
            break;
        end;
        if Cur.Parent == Library.ScreenGui then
            Top = Cur;
            break;
        end;
        Cur = Cur.Parent;
    end;
    if not Top or not Top.AbsolutePosition then
        return 0, 0, 1920, 1080;
    end;
    local Pos, Size = Top.AbsolutePosition, Top.AbsoluteSize;
    return Pos.X, Pos.Y, Pos.X + Size.X, Pos.Y + Size.Y;
end;

function Library:IsAncestorVisible(Inst)
    local Cur = Inst;
    while Cur do
        if Cur.Visible == false then
            return false;
        end;
        if Cur == Library.ScreenGui then
            break;
        end;
        Cur = Cur.Parent;
    end;
    return true;
end;

function Library:TruncateText(Text, MaxWidth, Font, Size)
    Text = tostring(Text or '');
    if MaxWidth <= 0 then
        return '';
    end;
    Font = Font or Library.Font;
    Size = Size or Library.FontSize;
    local FullW = Library:GetTextBounds(Text, Font, Size);
    if FullW <= MaxWidth then
        return Text;
    end;
    local Best, Low, High = 0, 0, #Text;
    while Low <= High do
        local Mid = math.floor((Low + High) / 2);
        local Candidate = Text:sub(1, Mid) .. '...';
        local CandidateW = Library:GetTextBounds(Candidate, Font, Size);
        if CandidateW <= MaxWidth then
            Best = Mid;
            Low = Mid + 1;
        else
            High = Mid - 1;
        end;
    end;
    if Best == 0 then
        return '...';
    end;
    return Text:sub(1, Best) .. '...';
end;

function Library:IsOverlayBlocking()
    return Library.ActiveBindOverlay ~= nil;
end;

function Library:IsBindCaptureBlocking()
    return Library.ActiveBindOverlay ~= nil or Library.ListeningBind ~= nil or Library.ActiveKeybind ~= nil or Library.ConsumedInput == true;
end;

function Library:IsPointerOverOpenedFrame(X, Y)
    for Frame, _ in next, Library.OpenedFrames do
        local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize;
        if X >= AbsPos.X and X <= AbsPos.X + AbsSize.X and Y >= AbsPos.Y and Y <= AbsPos.Y + AbsSize.Y then
            return true;
        end;
    end;
    return false;
end;

Library.BindRegistry = {};
Library.PrevKeyState = {};
Library.HeldBindKeys = {};
Library.NextBindId = 0;
Library.ListeningBind = nil;
Library.ActiveKeybind = nil;
Library.ActiveBindOverlay = nil;
Library.ConsumedInput = false;

local function TokenFromInput(Input)
    local UIType = Input and Input.UserInputType;
    if UIType == Enum.UserInputType.Keyboard then
        if Input.KeyCode ~= nil and Input.KeyCode.Name ~= nil then
            return NormalizeBindKey(Input.KeyCode.Name);
        end;
        return nil;
    elseif UIType == Enum.UserInputType.MouseButton1 then
        return 'lmb';
    elseif UIType == Enum.UserInputType.MouseButton2 then
        return 'rmb';
    elseif UIType == Enum.UserInputType.MouseButton3 then
        return 'mmb';
    end;
    return nil;
end;
Library.TokenFromInput = TokenFromInput;

function Library:TrackBindInput(Input, Processed)
    if Processed then
        return;
    end;
    local Token = TokenFromInput(Input);
    if Token then
        Library.HeldBindKeys[Token] = true;
    end;
end;

function Library:ReleaseBindInput(Input)
    local Token = TokenFromInput(Input);
    if Token then
        Library.HeldBindKeys[Token] = nil;
    end;
end;

function Library:ResolveBind(Obj)
    if type(Obj) == 'function' then
        local Ok, Result = pcall(Obj);
        Obj = Ok and Result or nil;
    end;
    if type(Obj) ~= 'table' then
        return nil;
    end;
    if Obj.Owner ~= nil and Obj.Kind ~= nil and Obj.Mode ~= nil then
        return Obj;
    end;
    if type(Obj.Bind) == 'table' and Obj.Bind.Owner ~= nil and Obj.Bind.Kind ~= nil then
        return Obj.Bind;
    end;
    return nil;
end;

function Library:CreateBind(Owner, Kind, Options)
    Options = Options or {};
    local Bind = {
        Id = Library.NextBindId + 1;
        Owner = Owner;
        Kind = Kind;
        Key = NormalizeBindKey(Options.Key);
        Mode = NormalizeBindMode(Options.Mode);
        Active = false;
        Value = false;
        Excludes = Options.Excludes;
        Label = Options.Label;
        ValueText = Options.ValueText;
        NoHUD = Options.NoHUD or false;
        BadgeVisible = false;
        BadgeScreenRect = nil;
        ButtonScreenRect = nil;
    };
    Library.NextBindId = Bind.Id;
    if Bind.Mode == 'always' then
        Bind.Active = true;
        Bind.Value = true;
    elseif Bind.Key ~= nil then
        if Bind.Mode == 'toggle' then
            if Owner and Owner.Type == 'Toggle' then
                Bind.Active = Owner.Value and true or false;
                Bind.Value = Bind.Active;
            elseif Owner then
                Bind.Active = Owner.Toggled and true or false;
                Bind.Value = Bind.Active;
            end;
        end;
    end;
    table.insert(Library.BindRegistry, Bind);
    return Bind;
end;

function Library:ApplyBindValue(Bind, Value)
    if not Bind then
        return;
    end;
    Value = Value and true or false;
    Bind.Value = Value;
    Bind.Active = Value;
    local Owner = Bind.Owner;
    if not Owner then
        return;
    end;
    if Bind.Kind == 'toggle' then
        if Owner.Value ~= Value then
            Owner:SetValue(Value);
        end;
    elseif Bind.Kind == 'keypicker' then
        if Owner.OnBindStateChanged then
            Owner:OnBindStateChanged(Value);
        end;
    end;
end;

function Library:SetBindKey(Bind, Key)
    if not Bind then
        return;
    end;
    local Token = NormalizeBindKey(Key);
    Bind.Key = Token;
    if Token then
        Library.PrevKeyState[Token] = Library.HeldBindKeys[Token] == true;
    end;
    local Owner = Bind.Owner;
    if not Token then
        Bind.Active = false;
        if Bind.Kind == 'keypicker' then
            Bind.Value = false;
            if Owner then
                Owner.Toggled = false;
            end;
        elseif Bind.Kind == 'toggle' and Owner then
            Bind.Value = Owner.Value and true or false;
        end;
    elseif Bind.Mode == 'toggle' then
        if Bind.Kind == 'keypicker' and Owner then
            Bind.Active = Owner.Toggled and true or false;
            Bind.Value = Bind.Active;
        elseif Bind.Kind == 'toggle' and Owner then
            Bind.Active = Owner.Value and true or false;
            Bind.Value = Bind.Active;
        end;
    elseif Bind.Mode == 'always' then
        Bind.Active = true;
        Bind.Value = true;
    end;
    if Owner then
        if Bind.Kind == 'keypicker' and Owner.OnBindKeyChanged then
            Owner:OnBindKeyChanged(Token);
        elseif Owner.UpdateBindVisual then
            Owner:UpdateBindVisual();
        end;
    end;
    if Library.AttemptSave then
        Library:AttemptSave();
    end;
end;

function Library:SetBindMode(Bind, Mode)
    if not Bind then
        return;
    end;
    Mode = NormalizeBindMode(Mode);
    Bind.Mode = Mode;
    local Owner = Bind.Owner;
    if Mode == 'always' then
        Bind.Active = true;
        Bind.Value = true;
    elseif Mode == 'toggle' then
        if Bind.Kind == 'toggle' and Owner and Owner.Value ~= nil then
            Bind.Active = Bind.Key ~= nil and (Owner.Value and true or false) or false;
            Bind.Value = Bind.Active;
        elseif Bind.Kind == 'keypicker' and Owner then
            Bind.Active = Bind.Key ~= nil and (Owner.Toggled and true or false) or false;
            Bind.Value = Bind.Active;
        end;
    elseif Bind.Key == nil then
        Bind.Active = false;
        Bind.Value = false;
    end;
    if Owner then
        if Bind.Kind == 'keypicker' and Owner.OnBindModeChanged then
            Owner:OnBindModeChanged();
        elseif Owner.UpdateBindVisual then
            Owner:UpdateBindVisual();
        end;
    end;
end;

function Library:CycleBindMode(Bind)
    if not Bind then
        return;
    end;
    local Idx = table.find(VELOCITY_BIND_MODES, Bind.Mode) or 0;
    local Mode = VELOCITY_BIND_MODES[(Idx % #VELOCITY_BIND_MODES) + 1];
    Library:SetBindMode(Bind, Mode);
end;

function Library:ProcessBinds()
    local Held = Library.HeldBindKeys;
    local Prev = Library.PrevKeyState;
    local Registry = Library.BindRegistry;
    for Index = 1, #Registry do
        local Bind = Registry[Index];
        if Bind.Key ~= nil and Bind.Mode ~= 'always' then
            local Key = Bind.Key;
            local HeldNow = Held[Key] == true;
            local WasHeld = Prev[Key] == true;
            local JustPressed = HeldNow and not WasHeld;
            if Bind.Mode == 'toggle' then
                if JustPressed then
                    local Ex = Library:ResolveBind(Bind.Excludes);
                    if Ex and Ex.Value then
                        Ex.Active = false;
                        Library:ApplyBindValue(Ex, false);
                    end;
                    Bind.Active = not Bind.Active;
                    Library:ApplyBindValue(Bind, Bind.Active);
                end;
            elseif Bind.Mode == 'hold on' then
                Bind.Active = HeldNow;
                Library:ApplyBindValue(Bind, HeldNow);
                if HeldNow then
                    local Ex = Library:ResolveBind(Bind.Excludes);
                    if Ex and Ex.Value then
                        Ex.Active = false;
                        Library:ApplyBindValue(Ex, false);
                    end;
                end;
            elseif Bind.Mode == 'hold off' then
                Bind.Active = not HeldNow;
                Library:ApplyBindValue(Bind, not HeldNow);
            end;
        end;
    end;
    for Index = 1, #Registry do
        local Bind = Registry[Index];
        local Ex = Library:ResolveBind(Bind.Excludes);
        if Ex and Bind.Value and Ex.Value then
            Ex.Active = false;
            Library:ApplyBindValue(Ex, false);
        end;
    end;
    for Index = 1, #Registry do
        local Bind = Registry[Index];
        if Bind.Key ~= nil and Bind.Mode ~= 'always' then
            Prev[Bind.Key] = Held[Bind.Key] == true;
        end;
    end;
end;

InputService.InputBegan:Connect(function(Input, Processed)
    Library:TrackBindInput(Input, Processed);
end);
InputService.InputEnded:Connect(function(Input)
    Library:ReleaseBindInput(Input);
end);
if InputService.WindowFocusReleased then
    InputService.WindowFocusReleased:Connect(function()
        for Key in next, Library.HeldBindKeys do
            Library.HeldBindKeys[Key] = nil;
        end;
    end);
end;

function Library:StartIntro()
    if Library.Intro or Library.IntroDone or Library.IntroEnabled == false then
        return;
    end;
    local Intro = { Elapsed = 0; BarPhase = 0 };
    local Frame = Library:Create('Frame', {
        Name = 'Intro';
        BackgroundColor3 = Color3.fromRGB(36, 36, 40);
        BackgroundTransparency = 1 - 153 / 255;
        BorderSizePixel = 0;
        Size = UDim2.fromScale(1, 1);
        ZIndex = 1000;
        Parent = ScreenGui;
    });
    Intro.Frame = Frame;
    Library.Intro = Intro;
    Library:RefreshIntroLogo();
    local Track = Library:Create('Frame', {
        Name = 'Track';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0.5, 0);
        Size = UDim2.fromOffset(200, 8);
        ClipsDescendants = true;
        ZIndex = 1001;
        Parent = Frame;
    });
    Library:AddCorner(Track, 4);
    local Bar = Library:Create('Frame', {
        Name = 'Bar';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Size = UDim2.fromOffset(0, 8);
        ZIndex = 1002;
        Parent = Track;
    });
    local BarCorner = Library:AddCorner(Bar, 4);
    Intro.Track = Track;
    Intro.Bar = Bar;
    Intro.BarCorner = BarCorner;
end;

local function IsUIRevealed()
    for _, W in ipairs(Library.Windows) do
        local Holder = W.Holder or W;
        if Holder and Holder.Visible and (Holder:GetAttribute('Reveal') or 0) >= 0.9999 then
            return true;
        end;
    end;
    return false;
end;

local function IsAnyWindowOpening()
    for _, W in ipairs(Library.Windows) do
        local Holder = W.Holder or W;
        if Holder and Holder.Visible then
            return true;
        end;
    end;
    return false;
end;

function Library:FinishIntro()
    local Intro = Library.Intro;
    if not Intro then return end;
    if Intro.Frame then Intro.Frame:Destroy() end;
    Library.Intro = nil;
    Library.IntroDone = true;
end;

function Library:StepIntro(Delta)
    local Intro = Library.Intro;
    if not Intro then return end;
    Delta = Delta or 0;
    Intro.Elapsed = Intro.Elapsed + Delta;
    Intro.BarPhase = Intro.BarPhase + Delta;
    local Elapsed = Intro.Elapsed;
    local Minimum = Library.IntroDuration or 0;
    local Windows = Library.Windows or {};
    local Ready = false;
    if #Windows > 0 then
        if IsUIRevealed() then
            Ready = true;
        elseif IsAnyWindowOpening() then
            Intro.WindowWait = 0;
        else
            Intro.WindowWait = (Intro.WindowWait or 0) + Delta;
            if Intro.WindowWait >= 1 then
                Ready = true;
            end;
        end;
    else
        Ready = Elapsed >= math.max(Minimum, 8);
    end;
    if Elapsed >= Minimum and Ready then
        Library:FinishIntro();
        return;
    end;
    local Camera = workspace.CurrentCamera;
    local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1920, 1080);
    local SW, SH = Viewport.X, Viewport.Y;
    local Reveal = SmoothStep(0, 0.30, Elapsed);
    local Aspect = Library.IntroLogoAspect or (17 / 14);
    if Library.CustomLogoSize and Library.CustomLogoSize.X > 0 and Library.CustomLogoSize.Y > 0 then
        Aspect = Library.CustomLogoSize.X / Library.CustomLogoSize.Y;
    end;
    local DrawW, DrawH = SW * 0.28, (SW * 0.28) / Aspect;
    if DrawH > SH * 0.42 then
        DrawH = SH * 0.42;
        DrawW = DrawH * Aspect;
    end;
    local Scale = 0.92 + (1.0 - 0.92) * Reveal;
    local DW, DH = DrawW * Scale, DrawH * Scale;
    local AnchorY = math.floor(SH * 0.5 + DH * 0.5);
    if Intro.Splash then
        Intro.Splash.Size = UDim2.fromOffset(DW, DH);
        Intro.Splash.ImageTransparency = 1 - Reveal;
    elseif Intro.SplashFallback then
        Intro.SplashFallback.Size = UDim2.fromOffset(DW, DH);
        Intro.SplashFallback.TextTransparency = 1 - Reveal;
    end;
    local Emergence = SmoothStep(0.12, 0.65, Elapsed);
    local PadX = 28;
    local TrackW = math.clamp(DW + PadX * 2, 200, SW * 0.46);
    local BarStartY = AnchorY - 6;
    local BarRestY = AnchorY + 18;
    local TrackY = BarStartY + (BarRestY - BarStartY) * Emergence;
    Intro.Track.Size = UDim2.fromOffset(TrackW, 8);
    Intro.Track.Position = UDim2.new(0.5, 0, 0, TrackY);
    Intro.Track.BackgroundTransparency = 1 - 0.2 * Emergence;
    local Cycle = 1.45;
    local TNorm = (Intro.BarPhase % Cycle) / Cycle;
    local ScaleX, TxFrac;
    if TNorm <= 0.4 then
        local SegU = SmoothStep(0, 1, TNorm / 0.4);
        ScaleX = 0.4 * SegU;
        TxFrac = 0;
    else
        local SegU = SmoothStep(0, 1, (TNorm - 0.4) / 0.6);
        ScaleX = 0.4 + (0.5 - 0.4) * SegU;
        TxFrac = SegU;
    end;
    local BarW = TrackW * ScaleX;
    Intro.Bar.Position = UDim2.fromOffset(TxFrac * TrackW, 0);
    Intro.Bar.Size = UDim2.fromOffset(BarW, 8);
    Intro.Bar.Visible = BarW >= 1;
    Intro.Bar.BackgroundTransparency = 1 - Emergence;
    if Intro.BarCorner then
        Intro.BarCorner.CornerRadius = UDim.new(0, math.min(4, BarW * 0.5));
    end;
end;

table.insert(Library.Signals, RenderStepped:Connect(function(Delta)
    Library:ProcessBinds();
    Library.ConsumedInput = false;
    Library:StepAnimations(Delta);
    Library:StepIntro(Delta);
    RainbowStep = RainbowStep + Delta

    if RainbowStep >= (1 / 60) then
        RainbowStep = 0

        Hue = Hue + (1 / 400);
        if Hue > 1 then
            Hue = 0;
        end;

        Library.CurrentRainbowHue = Hue;
        Library.CurrentRainbowColor = Color3.fromHSV(Hue, 0.8, 1);
    end
end))

local function GetPlayersString()
    local PlayerList = Players:GetPlayers();
    for i = 1, #PlayerList do
        PlayerList[i] = PlayerList[i].Name;
    end;
    table.sort(PlayerList, function(str1, str2) return str1 < str2 end);

    return PlayerList;
end;

local function GetTeamsString()
    local TeamList = Teams:GetTeams();
    for i = 1, #TeamList do
        TeamList[i] = TeamList[i].Name;
    end;
    table.sort(TeamList, function(str1, str2) return str1 < str2 end);

    return TeamList;
end;

function Library:SafeCallback(f, ...)
    if (not f) then
        return;
    end;
    if not Library.NotifyOnError then
        return f(...);
    end;

    local success, event = pcall(f, ...);
    if not success then
        local _, i = event:find(":%d+: ");
        if not i then
            return Library:Notify(event);
        end;
        return Library:Notify(event:sub(i + 1), 3);
    end;
end;

function Library:AttemptSave()
    if Library.SaveManager then
        Library.SaveManager:Save();
    end;
end;

function Library:Create(Class, Properties)
    local _Instance = Class;
    if type(Class) == 'string' then
        _Instance = Instance.new(Class);
    end;
    for Property, Value in next, Properties do
        _Instance[Property] = Value;
    end;

    if _Instance:IsA("TextLabel") or _Instance:IsA("TextBox") or _Instance:IsA("TextButton") then
        if Properties.TextSize then
            _Instance:SetAttribute("FontSizeOffset", Properties.TextSize - Library.FontSize)
        else
            _Instance:SetAttribute("FontSizeOffset", 0)
        end
        local Style;
        local PropsFont = Properties and Properties.Font;
        if PropsFont ~= nil then
            if PropsFont == Library.FontBold or PropsFont == Enum.Font.GothamBold or PropsFont == Enum.Font.GothamBlack then
                Style = 'Bold';
            elseif PropsFont == Library.FontMedium or PropsFont == Enum.Font.GothamMedium then
                Style = 'Medium';
            else
                Style = 'Regular';
            end;
        else
            Style = _Instance:GetAttribute("LibraryFontStyle");
            if not Style then
                local Font = _Instance.Font;
                if Font == Library.FontBold or Font == Enum.Font.GothamBold or Font == Enum.Font.GothamBlack then
                    Style = 'Bold';
                elseif Font == Library.FontMedium or Font == Enum.Font.GothamMedium then
                    Style = 'Medium';
                else
                    Style = 'Regular';
                end;
            end;
        end;
        Library:ApplyFontStyle(_Instance, Style);
    end

    return _Instance;
end;

function Library:AddCorner(Instance, Radius)
    return Library:Create('UICorner', {
        CornerRadius = UDim.new(0, Radius or Library.Rounding.Control);
        Parent = Instance;
    });
end;

function Library:AddStroke(Instance, ColorKey, Transparency, Thickness)
    local Stroke = Library:Create('UIStroke', {
        Color = Library[ColorKey or 'OutlineColor'];
        Thickness = Thickness or 1;
        Transparency = Transparency or 0;
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
        LineJoinMode = Enum.LineJoinMode.Round;
        Parent = Instance;
    });

    if ColorKey then
        Library:AddToRegistry(Stroke, { Color = ColorKey });
    end;
    return Stroke;
end;

function Library:ApplyTextStroke(Inst)
    Inst.TextStrokeTransparency = 1;
end;

function Library:ApplyGlow(Inst)

end;

function Library:CreateLabel(Properties, IsHud)
    local _Instance = Library:Create('TextLabel', {
        BackgroundTransparency = 1;
        Font = Library.Font;
        TextColor3 = Library.FontColor;
        TextSize = Library.FontSize + 1;
        TextStrokeTransparency = 1;
    });
    Library:ApplyTextStroke(_Instance);

    Library:AddToRegistry(_Instance, {
        TextColor3 = 'FontColor';
    }, IsHud);
    return Library:Create(_Instance, Properties);
end;

function Library:MakeDraggable(Instance, Cutoff, IsWindow)
    Instance.Active = true;
    Instance.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            if Library.ActivePopup then
                return;
            end;
            if IsWindow and (Instance:GetAttribute('Reveal') or 1) < 0.98 then
                return;
            end;
            local StartPos = Instance.Position
            local DragStart = Input.Position

            local Allowed = false
            if type(Cutoff) == 'function' then
                Allowed = Cutoff(Input) and true or false
            else
                Allowed = (DragStart.Y - Instance.AbsolutePosition.Y) <= (Cutoff or 40)
            end
            if not Allowed then
                return
            end

            local Dragging = true
            local HasMoved = false
            local Wireframe = nil
            local ChangedConn, EndedConn

            ChangedConn = InputService.InputChanged:Connect(function(Change)
                if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                    local Delta = Change.Position - DragStart

                    if IsWindow and Library.WireframeDrag then
                        if not HasMoved and Delta.Magnitude > 2 then
                            HasMoved = true

                            Wireframe = Library:Create("Frame", {
                                Size = Instance.Size,
                                Position = Instance.Position,
                                AnchorPoint = Instance.AnchorPoint,
                                BackgroundTransparency = 1,
                                Active = false,
                                ZIndex = 100000,
                                Parent = ScreenGui
                            })

                            Library:Create("UIStroke", {
                                Color = Color3.fromRGB(255, 255, 255),
                                Thickness = 1,
                                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                                Parent = Wireframe
                            })
                        end

                        if HasMoved and Wireframe then
                            Wireframe.Position = UDim2.new(
                                StartPos.X.Scale, StartPos.X.Offset + Delta.X,
                                StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y
                            )
                        end
                    else
                        Instance.Position = UDim2.new(
                            StartPos.X.Scale, StartPos.X.Offset + Delta.X,
                            StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y
                        )
                    end
                end
            end)

            EndedConn = InputService.InputEnded:Connect(function(EndInput)
                if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                    Dragging = false
                    ChangedConn:Disconnect()
                    EndedConn:Disconnect()

                    if IsWindow and Library.WireframeDrag and HasMoved and Wireframe then
                        Instance.Position = Wireframe.Position

                        Wireframe:Destroy()
                        Wireframe = nil
                    end
                end
            end)
        end
    end)
end;

function Library:MakeResizable(Instance, MinSize, MaxSize)
    MinSize = MinSize or Vector2.new(400, 300)
    MaxSize = MaxSize or Vector2.new(1400, 1000)

    local Grip = Library:Create('TextButton', {
        Name = 'ResizeGrip',
        Text = '',
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(1, -16, 1, -16),
        ZIndex = 25,
        Parent = Instance,
    })

    Grip.InputBegan:Connect(function(Input)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1
            and Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if Library.ActivePopup then
            return
        end
        if (Instance:GetAttribute('Reveal') or 1) < 0.98 then
            return
        end

        local StartPos = Instance.Position
        local Anchor = Instance.AnchorPoint
        local StartAbs = Instance.AbsoluteSize
        local StartW, StartH = StartAbs.X, StartAbs.Y
        local DragStart = Input.Position
        local Wireframe = nil
        local ChangedConn, EndedConn

        local function ApplySize(NewW, NewH)
            local SizeX, SizeY = NewW, NewH
            if Library.WireframeDrag then
                if not Wireframe then
                    Wireframe = Library:Create('Frame', {
                        Size = Instance.Size,
                        Position = Instance.Position,
                        AnchorPoint = Instance.AnchorPoint,
                        BackgroundTransparency = 1,
                        Active = false,
                        ZIndex = 100000,
                        Parent = ScreenGui,
                    })
                    Library:Create('UIStroke', {
                        Color = Color3.fromRGB(255, 255, 255),
                        Thickness = 1,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                        Parent = Wireframe,
                    })
                end
                Wireframe.Position = UDim2.new(
                    StartPos.X.Scale, StartPos.X.Offset + Anchor.X * (SizeX - StartW),
                    StartPos.Y.Scale, StartPos.Y.Offset + Anchor.Y * (SizeY - StartH)
                )
                Wireframe.Size = UDim2.fromOffset(SizeX, SizeY)
            else
                Instance.Size = UDim2.fromOffset(SizeX, SizeY)
                Instance.Position = UDim2.new(
                    StartPos.X.Scale, StartPos.X.Offset + Anchor.X * (SizeX - StartW),
                    StartPos.Y.Scale, StartPos.Y.Offset + Anchor.Y * (SizeY - StartH)
                )
            end
        end

        ChangedConn = InputService.InputChanged:Connect(function(Change)
            if Change.UserInputType ~= Enum.UserInputType.MouseMovement and Change ~= Input then
                return
            end

            local Delta = Change.Position - DragStart
            local NewW = math.clamp(StartW + Delta.X, MinSize.X, MaxSize.X)
            local NewH = math.clamp(StartH + Delta.Y, MinSize.Y, MaxSize.Y)
            ApplySize(NewW, NewH)
        end)

        EndedConn = InputService.InputEnded:Connect(function(EndInput)
            if EndInput ~= Input and EndInput.UserInputType ~= Enum.UserInputType.Touch then
                return
            end

            ChangedConn:Disconnect()
            EndedConn:Disconnect()

            if Library.WireframeDrag and Wireframe then
                Instance.Position = Wireframe.Position
                Instance.Size = Wireframe.Size
                Wireframe:Destroy()
                Wireframe = nil
            end
        end)
    end)
end;

function Library:AddToolTip(InfoStr, HoverInstance)
    local X, Y = Library:GetTextBounds(InfoStr, Library.Font, Library.FontSize - 1);
    local Tooltip = Library:Create('Frame', {
        BackgroundColor3 = Library.BackgroundColor,
        BackgroundTransparency = 1 - 225 / 255,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(X + 14, Y + 9),
        ZIndex = 950,
        Parent = Library.ScreenGui,

        Visible = false,
    });
    Library:AddCorner(Tooltip, 6);

    local Label = Library:CreateLabel({
        Position = UDim2.fromOffset(7, 4),
        Size = UDim2.fromOffset(X, Y);
        TextSize = Library.FontSize - 1;
        Text = InfoStr,
        TextColor3 = Library.FontColor,
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = Tooltip.ZIndex + 1,

        Parent = Tooltip;
    });
    Library:AddToRegistry(Tooltip, {
        BackgroundColor3 = 'BackgroundColor';
    });
    Library:AddToRegistry(Label, {
        TextColor3 = 'FontColor',
    });
    local IsHovering = false

    HoverInstance.MouseEnter:Connect(function()
        if Library:MouseIsOverOpenedFrame(HoverInstance) then
            return
        end

        IsHovering = true

        Tooltip.Position = UDim2.fromOffset(Mouse.X + 15, Mouse.Y + 12)
        Tooltip.Visible = true

        while IsHovering do
            RunService.Heartbeat:Wait()
            Tooltip.Position = UDim2.fromOffset(Mouse.X + 15, Mouse.Y + 12)
        end
    end)

    HoverInstance.MouseLeave:Connect(function()
        IsHovering = false
        Tooltip.Visible = false
    end)
end

function Library:OnHighlight(HighlightInstance, Instance, Properties, PropertiesDefault)
    HighlightInstance.MouseEnter:Connect(function()
        local Reg = Library.RegistryMap[Instance];

        for Property, ColorIdx in next, Properties do
            Instance[Property] = Library[ColorIdx] or ColorIdx;

            if Reg and Reg.Properties[Property] then
                Reg.Properties[Property] = ColorIdx;
            end;
        end;
    end)

    HighlightInstance.MouseLeave:Connect(function()
        local Reg = Library.RegistryMap[Instance];

        for Property, ColorIdx in next, PropertiesDefault do
            Instance[Property] = Library[ColorIdx] or ColorIdx;

            if Reg and Reg.Properties[Property] then
                Reg.Properties[Property] = ColorIdx;
            end;
        end;
    end)
end;

function Library:MouseIsOverOpenedFrame(Instance)
    if Library.ActiveBindOverlay ~= nil or Library.ListeningBind ~= nil or Library.ActiveKeybind ~= nil then
        return true;
    end;
    if Library:IsBlockedByPopup(Instance) then
        return true;
    end;
    for Frame, _ in next, Library.OpenedFrames do
        local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize;
        if Mouse.X >= AbsPos.X and Mouse.X <= AbsPos.X + AbsSize.X
            and Mouse.Y >= AbsPos.Y and Mouse.Y <= AbsPos.Y + AbsSize.Y then

            return true;
        end;
    end;
end;

function Library:IsMouseOverFrame(Frame)
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize;
    if Mouse.X >= AbsPos.X and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y and Mouse.Y <= AbsPos.Y + AbsSize.Y then

        return true;
    end;
end;

function Library:IsInsidePopup(Instance)
    local Current = Instance;
    while Current and Current ~= Library.ScreenGui do
        if Current:GetAttribute('PopupLayer') then
            return true;
        end;
        Current = Current.Parent;
    end;
    return false;
end;

function Library:IsBlockedByPopup(Instance)
    if Library.ActivePopup == nil then
        return false;
    end;
    if Instance and Library:IsInsidePopup(Instance) then
        return false;
    end;
    return true;
end;

function Library:RaiseZLayer(Root, Base, Key)
    if not Root then return end;
    Base = Base or 900;
    Key = Key or 'PopupOverlayZ';
    local function Raise(Inst)
        if not Inst:IsA('GuiObject') then return end;
        if Inst:GetAttribute(Key) then return end;
        Inst:SetAttribute(Key, true);
        Inst.ZIndex = Base + math.max(1, tonumber(Inst.ZIndex) or 1);
    end;
    Raise(Root);
    for _, Descendant in ipairs(Root:GetDescendants()) do
        Raise(Descendant);
    end;
end;

function Library:UpdateDependencyBoxes()
    for _, Depbox in next, Library.DependencyBoxes do
        Depbox:Update();
    end;
end;

function Library:MapValue(Value, MinA, MaxA, MinB, MaxB)
    return (1 - ((Value - MinA) / (MaxA - MinA))) * MinB + ((Value - MinA) / (MaxA - MinA)) * MaxB;
end;

function Library:MeasureInterText(Text, Size, Bold)
    if not Library.FontFace then
        return nil;
    end;
    local Widths = Bold and Library.InterWidthsBold or Library.InterWidthsSemiBold;
    if not Widths or type(Text) ~= 'string' then
        return nil;
    end;
    local Total, MaxTotal = 0, 0;
    for Idx = 1, #Text do
        local Byte = string.byte(Text, Idx);
        if Byte == 10 then
            if Total > MaxTotal then
                MaxTotal = Total;
            end;
            Total = 0;
        elseif Byte == 13 then
        elseif Byte >= 32 and Byte <= 126 then
            Total = Total + (Widths[Byte + 1] or 0);
        else
            return nil;
        end;
    end;
    if Total > MaxTotal then
        MaxTotal = Total;
    end;
    local Divisor = Bold and (Library.InterBoundsHeightBold or 2968) or (Library.InterBoundsHeightSemiBold or 2958);
    return math.ceil(MaxTotal * (Size or Library.FontSize) / Divisor);
end;

function Library:GetHudTextBucket(Root, Face, Size)
    local FaceMap = Root[Face];
    if not FaceMap then
        FaceMap = {};
        Root[Face] = FaceMap;
    end;
    local SizeMap = FaceMap[Size];
    if not SizeMap then
        SizeMap = {};
        FaceMap[Size] = SizeMap;
    end;
    return SizeMap;
end;

function Library:ResetHudTextWidths()
    Library.HudTextWidths = {};
    Library.HudTextPending = {};
end;

function Library:RequestHudTextWidth(Text, Size, Face)
    if type(Text) ~= 'string' or Text == '' or not Face then
        return;
    end;
    local Supported = false;
    pcall(function()
        Supported = type(TextService.GetTextBoundsAsync) == 'function';
    end);
    if not Supported then
        return;
    end;
    local Cache = Library:GetHudTextBucket(Library.HudTextWidths, Face, Size);
    if Cache[Text] ~= nil then
        return;
    end;
    local Pending = Library:GetHudTextBucket(Library.HudTextPending, Face, Size);
    if Pending[Text] ~= nil then
        return;
    end;
    Pending[Text] = true;
    local Ok = pcall(function()
        task.spawn(function()
            local Width = nil;
            pcall(function()
                local Params = Instance.new('GetTextBoundsParams');
                Params.Text = Text;
                Params.Font = Face;
                Params.Size = Size;
                Params.Width = 0;
                pcall(function()
                    Params.RichText = false;
                end);
                local OkBounds, Bounds = pcall(function()
                    return TextService:GetTextBoundsAsync(Params);
                end);
                if OkBounds and Bounds and type(Bounds.X) == 'number' and Bounds.X >= 0 then
                    Width = math.ceil(Bounds.X - 0.001);
                end;
                pcall(function()
                    Params:Destroy();
                end);
            end);
            if Width ~= nil then
                Cache[Text] = Width;
                Pending[Text] = nil;
            else
                Pending[Text] = 'failed';
            end;
        end);
    end);
    if not Ok then
        Pending[Text] = 'failed';
    end;
end;

function Library:MeasureHudText(Text, Size, Bold)
    Text = tostring(Text or '');
    Size = Size or Library.FontSize;
    if Text == '' then
        return 0;
    end;
    local Face = Library.FontFace;
    if Bold then
        Face = Library.FontFaceBold or Face;
    end;
    if not Face then
        return Library:GetTextBounds(Text, Bold and Library.FontBold or Library.Font, Size);
    end;
    local Cache = Library:GetHudTextBucket(Library.HudTextWidths, Face, Size);
    local Width = Cache[Text];
    if Width == nil then
        Library:RequestHudTextWidth(Text, Size, Face);
        Width = Cache[Text];
        if Width == nil then
            Width = Library:GetTextBounds(Text, Bold and Library.FontBold or Library.Font, Size);
        end;
    end;
    return Width;
end;

function Library:GetTextBounds(Text, Font, Size, Resolution)
    Text = tostring(Text or '');
    Size = Size or Library.FontSize;
    Font = Font or Library.Font;
    local IsBold = Font == Library.FontBold or Font == Enum.Font.GothamBold or Font == Enum.Font.GothamBlack;
    if Library.FontFace and (Font == Library.Font or IsBold or Font == Library.FontMedium or Font == Enum.Font.GothamMedium) then
        local InterWidth = Library:MeasureInterText(Text, Size, IsBold);
        if InterWidth then
            local Bounds = TextService:GetTextSize(Text, Size, Font, Resolution or Vector2.new(1920, 1080));
            return InterWidth, Bounds.Y;
        end;
    end;
    local Bounds = TextService:GetTextSize(Text, Size, Font, Resolution or Vector2.new(1920, 1080))
    return Bounds.X, Bounds.Y
end;

function Library:GetDarkerColor(Color)
    local H, S, V = Color3.toHSV(Color);
    return Color3.fromHSV(H, S, V / 1.5);
end;

function Library:LightenColor(Color, Factor)
    return Color3.new(
        math.clamp(Color.R * Factor, 0, 1),
        math.clamp(Color.G * Factor, 0, 1),
        math.clamp(Color.B * Factor, 0, 1)
    );
end;

Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor);

Library.ThemePresets = {
    {
        Name = 'Default';
        Accent = Color3.fromRGB(173, 192, 255);
        Main = Color3.fromRGB(17, 17, 17);
        Background = Color3.fromRGB(31, 31, 35);
        Font = Color3.fromRGB(221, 229, 255);
    };
    {
        Name = 'Purple';
        Accent = Color3.fromRGB(190, 164, 255);
        Main = Color3.fromRGB(18, 17, 23);
        Background = Color3.fromRGB(34, 31, 43);
        Font = Color3.fromRGB(235, 229, 255);
    };
    {
        Name = 'Mint';
        Accent = Color3.fromRGB(122, 224, 181);
        Main = Color3.fromRGB(14, 20, 19);
        Background = Color3.fromRGB(25, 39, 35);
        Font = Color3.fromRGB(222, 246, 238);
    };
    {
        Name = 'Orange';
        Accent = Color3.fromRGB(255, 171, 112);
        Main = Color3.fromRGB(22, 17, 15);
        Background = Color3.fromRGB(43, 32, 26);
        Font = Color3.fromRGB(255, 232, 214);
    };
    {
        Name = 'Gray';
        Accent = Color3.fromRGB(210, 214, 224);
        Main = Color3.fromRGB(18, 18, 20);
        Background = Color3.fromRGB(35, 35, 39);
        Font = Color3.fromRGB(232, 235, 242);
    };
};

function Library:RefreshThemeSwatches()
    for Idx, Swatch in next, Library.ThemeSwatches do
        if Swatch.Ring and Swatch.Ring.Parent then
            local Active = (Idx == Library.ThemePresetIndex);
            Swatch.Ring.Visible = Active;
            if Swatch.Anim then

                Swatch.Anim.Target = (Active or Swatch.Hovered) and 1 or 0;
            end;
        end;
    end;
end;

function Library:ApplyThemePreset(Index, NoSave)
    local Preset = Library.ThemePresets[Index];
    if not Preset then
        return;
    end;

    Library.ThemePresetIndex = Index;
    Library.AccentColor = Preset.Accent;
    Library.MainColor = Preset.Main;
    Library.BackgroundColor = Preset.Background;
    Library.FontColor = Preset.Font;
    Library.OutlineColor = Preset.Main:Lerp(Preset.Accent, 0.10);
    Library.AccentColorDark = Library:GetDarkerColor(Preset.Accent);

    Library:UpdateColorsUsingRegistry();
    Library:RefreshThemeSwatches();

    if not NoSave then
        Library:AttemptSave();
    end;
end;

function Library:AddToRegistry(Instance, Properties, IsHud)
    local Idx = #Library.Registry + 1;
    local Data = {
        Instance = Instance;
        Properties = Properties;
        Idx = Idx;
    };

    table.insert(Library.Registry, Data);
    Library.RegistryMap[Instance] = Data;

    if IsHud then
        table.insert(Library.HudRegistry, Data);
    end;
end;

function Library:RemoveFromRegistry(Instance)
    local Data = Library.RegistryMap[Instance];

    if Data then
        for Idx = #Library.Registry, 1, -1 do
            if Library.Registry[Idx] == Data then
                table.remove(Library.Registry, Idx);
            end;
        end;

        for Idx = #Library.HudRegistry, 1, -1 do
            if Library.HudRegistry[Idx] == Data then
                table.remove(Library.HudRegistry, Idx);
            end;
        end;

        Library.RegistryMap[Instance] = nil;
    end;
end;

function Library:UpdateColorsUsingRegistry()
    for Idx, Object in next, Library.Registry do
        for Property, ColorIdx in next, Object.Properties do
            if type(ColorIdx) == 'string' then
                Object.Instance[Property] = Library[ColorIdx];
            elseif type(ColorIdx) == 'function' then
                Object.Instance[Property] = ColorIdx()
            end
        end;
    end;

    for _, Animation in next, Library.Animations do
        if Animation.OnUpdate then
            Animation.OnUpdate(Animation.Value);
        end;
    end;
end;

function Library:GiveSignal(Signal)
    table.insert(Library.Signals, Signal)
end

function Library:Unload()
     if Library.DestroyAllBlurModules then
        Library:DestroyAllBlurModules();
    end;

    for Idx = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Idx)
        Connection:Disconnect()
    end

    if Library.OnUnload then
        Library.OnUnload()
    end

    Library._unloaded = true
    ScreenGui:Destroy()
end

function Library:OnUnload(Callback)
    Library.OnUnload = Callback
end

Library:GiveSignal(ScreenGui.DescendantRemoving:Connect(function(Instance)
    if Library.RegistryMap[Instance] then
        Library:RemoveFromRegistry(Instance);
    end;
end))

Library.ListeningBadgeRect = nil;
Library.BindOverlayUI = nil;

function Library:IsBindOverlayBlocking()
    return Library.ActiveBindOverlay ~= nil;
end;

function Library:IsPointerInBindOverlay(X, Y)
    local Overlay = Library.ActiveBindOverlay;
    if not Overlay then
        return false;
    end;
    return PointInRect(X, Y, Overlay.X, Overlay.Y, 150, 80);
end;

function Library:CancelKeybindCapture()
    if Library.ActiveKeybind then
        local KeyPicker = Library.ActiveKeybind;
        Library.ActiveKeybind = nil;
        if KeyPicker.RefreshWaitVisual then
            KeyPicker:RefreshWaitVisual();
        end;
    end;
    if Library.ListeningBind then
        local Bind = Library.ListeningBind;
        Library.ListeningBind = nil;
        Library.ListeningBadgeRect = nil;
        if Bind.Owner and Bind.Owner.UpdateBindVisual then
            Bind.Owner:UpdateBindVisual();
        end;
    end;
end;

function Library:FinishKeybindCapture(KeyPicker, Token)
    if Library.ActiveKeybind ~= KeyPicker then
        return;
    end;
    Library.ActiveKeybind = nil;
    if KeyPicker.ApplyCapturedKey then
        KeyPicker:ApplyCapturedKey(Token);
    end;
    if KeyPicker.RefreshWaitVisual then
        KeyPicker:RefreshWaitVisual();
    end;
end;

local function EnsureBindOverlayUI()
    if Library.BindOverlayUI then
        return Library.BindOverlayUI;
    end;
    local Root = Library:Create('Frame', {
        Name = 'BindOverlay';
        Active = true;
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, 0);
        Size = UDim2.fromOffset(150, 0);
        Visible = false;
        ClipsDescendants = true;
        ZIndex = 51000;
        Parent = ScreenGui;
    });
    Library:AddCorner(Root, Library.Rounding.Popup);
    local RootBlur = Library:AddBlurImage(Root, Library.Rounding.Popup, 51000);
    local UI = { Root = Root; Blur = RootBlur; Items = {}; X = 0; Y = 0; };
    for Index = 0, 2 do
        local Item = Library:Create('Frame', {
            Name = 'Item' .. Index;
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(4, 4 + Index * 24);
            Size = UDim2.fromOffset(142, 24);
            ZIndex = 51001;
            Parent = Root;
        });
        local Hover = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            Visible = false;
            ZIndex = 51002;
            Parent = Item;
        });
        local HoverSquare;
        if Index == 0 or Index == 2 then
            Library:AddCorner(Hover, Library.Rounding.Popup);
            HoverSquare = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = Index == 0 and UDim2.new(0, 0, 1, -8) or UDim2.fromOffset(0, 0);
                Size = UDim2.new(1, 0, 0, 8);
                ZIndex = 51002;
                Parent = Hover;
            });
        end;
        local Pulse, PulseSquare;
        if Index == 0 then
            Pulse = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                Visible = false;
                ZIndex = 51003;
                Parent = Item;
            });
            Library:AddCorner(Pulse, Library.Rounding.Popup);
            PulseSquare = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 0, 1, -8);
                Size = UDim2.new(1, 0, 0, 8);
                ZIndex = 51003;
                Parent = Pulse;
            });
        end;
        local LeftLabel, RightLabel;
        if Index == 2 then
            LeftLabel = Library:CreateLabel({
                Size = UDim2.fromScale(1, 1);
                TextSize = Library.FontSize;
                Text = 'clear bind';
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Center;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 51004;
                Parent = Item;
            });
            Library:RemoveFromRegistry(LeftLabel);
        else
            LeftLabel = Library:CreateLabel({
                Position = UDim2.fromOffset(8, 0);
                Size = UDim2.new(1, -16, 1, 0);
                TextSize = Library.FontSize;
                Text = Index == 0 and 'key' or 'mode';
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 51004;
                Parent = Item;
            });
            Library:RemoveFromRegistry(LeftLabel);
            RightLabel = Library:CreateLabel({
                Position = UDim2.fromOffset(8, 0);
                Size = UDim2.new(1, -16, 1, 0);
                TextSize = Library.FontSize;
                Text = '';
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Right;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 51004;
                Parent = Item;
            });
            Library:RemoveFromRegistry(RightLabel);
        end;
        UI.Items[Index + 1] = {
            Frame = Item;
            Hover = Hover;
            HoverSquare = HoverSquare;
            Pulse = Pulse;
            PulseSquare = PulseSquare;
            LeftLabel = LeftLabel;
            RightLabel = RightLabel;
        };
    end;

    local Overlay = {
        UI = UI;
        Bind = nil;
        Anchor = nil;
        X = 0;
        Y = 0;
        Closing = false;
        Listening = false;
        Active = false;
        OpenAnim = 0;
        ItemAnims = { 0, 0, 0 };
        HoverAnims = { 0, 0, 0 };
        ListenPulse = 0;
    };
    Library.BindOverlayUI = Overlay;

    Library:CreateTicker(function(_, Delta)
        if not Overlay.Active then
            return;
        end;
        Delta = Delta or 0;
        local UI = Overlay.UI;
        local RootFrame = UI.Root;
        if not Overlay.Closing and Overlay.Anchor and not Library:IsAncestorVisible(Overlay.Anchor) then
            Overlay.Closing = true;
            Overlay.Listening = false;
        end;
        local Speed = Overlay.Closing and 18 or 16;
        local Target = Overlay.Closing and 0 or 1;
        Overlay.OpenAnim = Overlay.OpenAnim + (Target - Overlay.OpenAnim) * math.min(Speed * Delta, 1);
        if Overlay.OpenAnim < 0.01 and Overlay.Closing then
            Overlay.OpenAnim = 0;
            Overlay.Active = false;
            Overlay.Closing = false;
            Overlay.Listening = false;
            Overlay.Bind = nil;
            Overlay.Anchor = nil;
            RootFrame.Visible = false;
            if Library.ActiveBindOverlay == Overlay then
                Library.ActiveBindOverlay = nil;
            end;
            return;
        end;
        local EaseT = Library:OutCubic(Overlay.OpenAnim);
        local AlphaMult = EaseT;
        local AnimatedH = 80 * EaseT;
        RootFrame.Visible = true;
        RootFrame.Position = UDim2.fromOffset(Overlay.X, Overlay.Y);
        RootFrame.Size = UDim2.fromOffset(150, math.max(0.01, AnimatedH));
        RootFrame.BackgroundColor3 = Library.BackgroundColor;
        RootFrame.BackgroundTransparency = 1 - (170 / 255) * AlphaMult;
        Library:SetBlurAlpha(UI.Blur, AlphaMult);

        local Bind = Overlay.Bind;
        local KeyText = Overlay.Listening and '...' or (Bind and BindKeyName(Bind.Key) or 'none');
        local ModeText = Bind and BindModeName(Bind.Mode) or 'toggle';
        local MX, MY = Library:GetPointerPosition();
        if Overlay.Listening then
            Overlay.ListenPulse = Overlay.ListenPulse + Delta * 3;
            if Overlay.ListenPulse > 6.28318 then
                Overlay.ListenPulse = Overlay.ListenPulse - 6.28318;
            end;
        end;
        for Index = 1, 3 do
            local ItemIndex = Index - 1;
            local Item = UI.Items[Index];
            local ItemDelay = ItemIndex * 0.05;
            local ItemProgress = math.clamp(Overlay.OpenAnim - ItemDelay, 0, 1) / (1 - math.min(ItemDelay, 0.25));
            local IA = math.min(Overlay.ItemAnims[Index] + 20 * Delta, ItemProgress);
            Overlay.ItemAnims[Index] = IA;
            local ItemEase = Library:OutCubic(IA);
            local ItemAlpha = ItemEase * AlphaMult;
            local Slide = (1 - ItemEase) * 6;
            local ItemX = Overlay.X + 4;
            local ItemY = Overlay.Y + 4 + ItemIndex * 24;
            local IsHovered = not Overlay.Closing
                and PointInRect(MX, MY, ItemX, ItemY, 142, 24)
                and not (Overlay.Listening and ItemIndex ~= 0);
            local HA = Overlay.HoverAnims[Index];
            HA = HA + ((IsHovered and 1 or 0) - HA) * math.min(18 * Delta, 1);
            Overlay.HoverAnims[Index] = HA;
            Item.Frame.Position = UDim2.fromOffset(4, 4 + ItemIndex * 24 + Slide);
            local HoverAlpha = (120 / 255) * ItemAlpha * HA;
            local HoverVisible = HA > 0.01;
            Item.Hover.Visible = HoverVisible;
            Item.Hover.BackgroundColor3 = Library.MainColor;
            Item.Hover.BackgroundTransparency = 1 - HoverAlpha;
            if Item.HoverSquare then
                Item.HoverSquare.Visible = HoverVisible;
                Item.HoverSquare.BackgroundColor3 = Library.MainColor;
                Item.HoverSquare.BackgroundTransparency = 1 - HoverAlpha;
            end;
            if ItemIndex == 0 then
                local Listening = Overlay.Listening;
                local Pulse = math.sin(Overlay.ListenPulse) * 0.5 + 0.5;
                local PulseAlpha = (30 / 255) * ItemAlpha * (0.5 + 0.5 * Pulse);
                Item.Pulse.Visible = Listening;
                Item.Pulse.BackgroundColor3 = Library.AccentColor;
                Item.Pulse.BackgroundTransparency = 1 - PulseAlpha;
                Item.PulseSquare.Visible = Listening;
                Item.PulseSquare.BackgroundColor3 = Library.AccentColor;
                Item.PulseSquare.BackgroundTransparency = 1 - PulseAlpha;
            end;
            local Left = Item.LeftLabel;
            if ItemIndex == 2 then
                local Col = Library.AccentColor:Lerp(Library.FontColor, HA);
                local Alpha = (82 + (235 - 82) * HA) * ItemAlpha;
                Left.TextColor3 = Col;
                Left.TextTransparency = 1 - Alpha / 255;
            else
                Left.TextColor3 = Library.AccentColor;
                Left.TextTransparency = 1 - (82 / 255) * ItemAlpha;
                local Right = Item.RightLabel;
                local IsWaiting = ItemIndex == 0 and Overlay.Listening;
                local ValueText = ItemIndex == 0 and KeyText or ModeText;
                Right.Text = ValueText;
                local BaseColor = IsWaiting and Library.AccentColor or Library.FontColor;
                local BaseAlpha = IsWaiting and 255 or 235;
                local LightColor = Color3.fromRGB(
                    math.clamp(math.floor(BaseColor.R * 255 * 1.3), 0, 255),
                    math.clamp(math.floor(BaseColor.G * 255 * 1.3), 0, 255),
                    math.clamp(math.floor(BaseColor.B * 255 * 1.3), 0, 255)
                );
                Right.TextColor3 = BaseColor:Lerp(LightColor, HA);
                Right.TextTransparency = 1 - (BaseAlpha * ItemAlpha) / 255;
            end;
        end;
    end);
    return Overlay;
end;

function Library:OpenBindOverlay(Bind, X, Y, Anchor)
    if not Bind or Library.ActiveBindOverlay then
        return;
    end;
    local Overlay = EnsureBindOverlayUI();
    if Overlay.Active then
        Overlay.Closing = true;
        Overlay.Listening = false;
        Overlay.Bind = nil;
    end;
    Overlay.Bind = Bind;
    Overlay.Anchor = Anchor;
    Overlay.X = math.clamp(X, 0, math.max(0, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1920) - 150));
    Overlay.Y = math.clamp(Y, 0, math.max(0, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 1080) - 80));
    Overlay.Closing = false;
    Overlay.Listening = false;
    Overlay.Active = true;
    Overlay.OpenAnim = 0;
    Overlay.ListenPulse = 0;
    Overlay.ItemAnims = { 0, 0, 0 };
    Overlay.HoverAnims = { 0, 0, 0 };
    Library.ActiveBindOverlay = Overlay;
    return Overlay;
end;

function Library:CloseBindOverlay()
    local Overlay = Library.ActiveBindOverlay;
    if not Overlay then
        return;
    end;
    Overlay.Closing = true;
    Overlay.Listening = false;
end;

function Library.HandleBindInput(Input, Processed)
    local UIT = Input.UserInputType;
    local X, Y = InputPosition(Input);
    local IsLMB = UIT == Enum.UserInputType.MouseButton1 or UIT == Enum.UserInputType.Touch;
    local IsRMB = UIT == Enum.UserInputType.MouseButton2;
    local IsKeyboard = UIT == Enum.UserInputType.Keyboard;

    local Overlay = Library.ActiveBindOverlay;
    if Overlay then
        local UI = Overlay.UI;
        local InPopup = PointInRect(X, Y, Overlay.X, Overlay.Y, 150, 80);
        if Overlay.Closing then
            if IsLMB or IsRMB then
                Library.ConsumedInput = true;
            end;
            return;
        end;
        if Overlay.Listening then
            if IsLMB then
                Library.ConsumedInput = true;
                if not InPopup then
                    Overlay.Listening = false;
                end;
                return;
            elseif IsRMB then
                Library.ConsumedInput = true;
                if Overlay.Bind then
                    Library:SetBindKey(Overlay.Bind, 'rmb');
                end;
                Overlay.Listening = false;
                return;
            elseif IsKeyboard then
                Library.ConsumedInput = true;
                local Token = TokenFromInput(Input);
                if Token == 'esc' then
                    Token = nil;
                end;
                if Overlay.Bind then
                    Library:SetBindKey(Overlay.Bind, Token);
                    if Token == nil then
                        Overlay.Bind.Active = false;
                    end;
                end;
                Overlay.Listening = false;
                return;
            end;
            Library.ConsumedInput = true;
            return;
        end;
        if IsLMB or IsRMB then
            Library.ConsumedInput = true;
            if not InPopup then
                Overlay.Closing = true;
                return;
            end;
            if IsRMB then
                return;
            end;
            for ItemIndex = 0, 2 do
                if PointInRect(X, Y, Overlay.X + 4, Overlay.Y + 4 + ItemIndex * 24, 142, 24) then
                    if ItemIndex == 0 then
                        Overlay.Listening = true;
                    elseif ItemIndex == 1 then
                        if Overlay.Bind then
                            Library:CycleBindMode(Overlay.Bind);
                        end;
                    elseif ItemIndex == 2 then
                        if Overlay.Bind then
                            Library:SetBindKey(Overlay.Bind, nil);
                            Overlay.Bind.Active = false;
                            Library:SetBindMode(Overlay.Bind, 'toggle');
                        end;
                        Overlay.Closing = true;
                    end;
                    return;
                end;
            end;
            return;
        end;
        if IsKeyboard then
            Library.ConsumedInput = true;
        end;
        return;
    end;

    local KeyPicker = Library.ActiveKeybind;
    if KeyPicker then
        if IsLMB then
            local Button = KeyPicker.Button;
            local Inside = false;
            if Button then
                local Pos, Size = Button.AbsolutePosition, Button.AbsoluteSize;
                Inside = PointInRect(X, Y, Pos.X, Pos.Y, Size.X, Size.Y);
            end;
            if not Inside then
                Library.ConsumedInput = true;
                Library:FinishKeybindCapture(KeyPicker, 'lmb');
            end;
            return;
        elseif IsRMB then
            Library.ConsumedInput = true;
            Library:FinishKeybindCapture(KeyPicker, 'rmb');
            return;
        elseif IsKeyboard then
            Library.ConsumedInput = true;
            local Token = TokenFromInput(Input);
            if Token == 'esc' then
                Token = nil;
            end;
            Library:FinishKeybindCapture(KeyPicker, Token);
            return;
        end;
        return;
    end;

    local ListeningBind = Library.ListeningBind;
    if ListeningBind then
        local Owner = ListeningBind.Owner;
        local function Refresh()
            if Owner and Owner.UpdateBindVisual then
                Owner:UpdateBindVisual();
            end;
        end;
        if IsLMB then
            local R = Library.ListeningBadgeRect;
            local InBadge = R and PointInRect(X, Y, R.X, R.Y, R.W, R.H);
            Library.ConsumedInput = true;
            if not InBadge then
                Library.ListeningBind = nil;
                Library.ListeningBadgeRect = nil;
                Refresh();
            end;
            return;
        elseif IsRMB then
            Library.ConsumedInput = true;
            Library.ListeningBind = nil;
            Library.ListeningBadgeRect = nil;
            Library:SetBindKey(ListeningBind, 'rmb');
            Refresh();
            return;
        elseif IsKeyboard then
            Library.ConsumedInput = true;
            Library.ListeningBind = nil;
            Library.ListeningBadgeRect = nil;
            local Token = TokenFromInput(Input);
            if Token == 'esc' then
                Token = nil;
            end;
            Library:SetBindKey(ListeningBind, Token);
            if Token == nil then
                ListeningBind.Active = false;
            end;
            Refresh();
            return;
        end;
        return;
    end;
end;

InputService.InputBegan:Connect(function(Input, Processed)
    Library.HandleBindInput(Input, Processed);
end);

local BaseAddons = {};
do
    local Funcs = {};

    function Funcs:AddColorPicker(Idx, Info)
        local ToggleLabel = self.TextLabel;
        assert(Info.Default, 'AddColorPicker: Missing default value.');

        local ColorPicker = {
            Value = Info.Default;
            Default = Info.Default;
            Transparency = Info.Transparency or 0;
            DefaultTransparency = Info.Transparency or 0;
            Type = 'ColorPicker';
            Title = type(Info.Title) == 'string' and Info.Title or 'Color picker',
            Callback = Info.Callback or function(Color) end;
        };

        function ColorPicker:SetHSVFromRGB(Color)
            local H, S, V = Color3.toHSV(Color);
            ColorPicker.Hue = H;
            ColorPicker.Sat = S;
            ColorPicker.Vib = V;
        end;

        ColorPicker:SetHSVFromRGB(ColorPicker.Value);
        local DisplayFrame = Library:Create('Frame', {
            BackgroundColor3 = ColorPicker.Value;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 26, 0, 16);
            ZIndex = 6;
            Parent = ToggleLabel;
        });
        Library:AddCorner(DisplayFrame, 4);
        local CheckerFrame = Library:Create('ImageLabel', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 1, 0, 1);
            Size = UDim2.new(1, -2, 1, -2);
            ZIndex = 5;
            Image = 'http://www.roblox.com/asset/?id=12977615774';
            Visible = not not Info.Transparency;
            Parent = DisplayFrame;
        });
        Library:AddCorner(CheckerFrame, 3);

        local PickerW = Info.Transparency and 208 or 186;
        local PickerFrameOuter = Library:Create('Frame', {
            Name = 'Color';
            Active = true;
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = Library.Transparency.Popup;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + DisplayFrame.AbsoluteSize.Y + 2),
            Size = UDim2.fromOffset(PickerW, 208);
            Visible = false;
            ClipsDescendants = true;
            ZIndex = 15;
            Parent = ScreenGui,
        });
        Library:AddCorner(PickerFrameOuter, Library.Rounding.Popup);
        Library:AddBlurImage(PickerFrameOuter, Library.Rounding.Popup, 15);
        Library:AddUIBlur(PickerFrameOuter);
        Library:AddToRegistry(PickerFrameOuter, { BackgroundColor3 = 'BackgroundColor'; });
        DisplayFrame:GetPropertyChangedSignal('AbsolutePosition'):Connect(function()
            PickerFrameOuter.Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + DisplayFrame.AbsoluteSize.Y + 2);
        end)
        PickerFrameOuter:GetPropertyChangedSignal('Visible'):Connect(function()
            if PickerFrameOuter.Visible then
                Library.OpenedFrames[PickerFrameOuter] = true;
            else
                Library.OpenedFrames[PickerFrameOuter] = nil;
            end;
        end);

        local PickerFrameInner = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 16;
            Parent = PickerFrameOuter;
        });
        local Highlight = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 0, 0, 0);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        local SatVibMapOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 8, 0, 8);
            Size = UDim2.new(0, 170, 0, 170);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(SatVibMapOuter, 4);
        local SatVibMapInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            ClipsDescendants = true;
            Parent = SatVibMapOuter;
        });
        Library:AddCorner(SatVibMapInner, 4);
        local SatVibMap = Library:Create('ImageLabel', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Image = 'rbxassetid://4155801252';
            Parent = SatVibMapInner;
        });
        Library:AddCorner(SatVibMap, 4);
        local CursorOuter = Library:Create('ImageLabel', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            Size = UDim2.new(0, 6, 0, 6);
            BackgroundTransparency = 1;
            Image = 'http://www.roblox.com/asset/?id=9619665977';
            ImageColor3 = Color3.new(0, 0, 0);
            ZIndex = 19;
            Parent = SatVibMap;
        });
        local CursorInner = Library:Create('ImageLabel', {
            Size = UDim2.new(0, CursorOuter.Size.X.Offset - 2, 0, CursorOuter.Size.Y.Offset - 2);
            Position = UDim2.new(0, 1, 0, 1);
            BackgroundTransparency = 1;
            Image = 'http://www.roblox.com/asset/?id=9619665977';
            ZIndex = 20;
            Parent = CursorOuter;
        })

        local HueSelectorOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 8, 0, 186);
            Size = UDim2.new(0, 170, 0, 14);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        Library:AddCorner(HueSelectorOuter, 4);

        local HueSelectorInner = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Parent = HueSelectorOuter;
        });
        Library:AddCorner(HueSelectorInner, 4);

        local HueCursor = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            AnchorPoint = Vector2.new(0.5, 0.5);
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0.5, 0);
            Size = UDim2.new(0, 4, 0, 18);
            ZIndex = 19;
            Parent = HueSelectorInner;
        });
        Library:AddCorner(HueCursor, 2);
        local HueCursorStroke = Library:Create('UIStroke', {
            Color = Color3.new(0, 0, 0);
            Transparency = 120 / 255;
            Thickness = 1;
            Parent = HueCursor;
        });

        local HueBoxOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Position = UDim2.fromOffset(8, 230),
            Size = UDim2.fromOffset(104, 24),
            Visible = false;
            ZIndex = 18,
            Parent = PickerFrameInner;
        });
        local HueBoxInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Card;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18,
            Parent = HueBoxOuter;
        });
        Library:AddCorner(HueBoxInner, 6);
        local HueBox = Library:Create('TextBox', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -12, 1, 0);
            Font = Library.Font;
            PlaceholderColor3 = Library.AccentColor;
            PlaceholderText = 'Hex color',
            Text = '#FFFFFF',
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize - 1;
            TextStrokeTransparency = 1;
            TextXAlignment = Enum.TextXAlignment.Center;
            ZIndex = 20,
            Parent = HueBoxInner;
        });

        local RgbBoxBase = Library:Create(HueBoxOuter:Clone(), {
            Position = UDim2.fromOffset(118, 230),
            Size = UDim2.fromOffset(104, 24),
            Parent = PickerFrameInner
        });
        local RgbBox = Library:Create(RgbBoxBase.Frame:FindFirstChild('TextBox'), {
            Text = '255, 255, 255',
            PlaceholderText = 'RGB color',
            TextColor3 = Library.FontColor
        });
        local TransparencyBoxOuter, TransparencyBoxInner, TransparencyCursor;

        if Info.Transparency then

            TransparencyBoxOuter = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.fromOffset(186, 8);
                Size = UDim2.fromOffset(14, 192);
                ZIndex = 19;
                ClipsDescendants = true;
                Parent = PickerFrameInner;
            });
            Library:AddCorner(TransparencyBoxOuter, 4);
            local TransparencyChecker = Library:Create('ImageLabel', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                Image = 'http://www.roblox.com/asset/?id=12978095818';
                ZIndex = 19;
                Parent = TransparencyBoxOuter;
            });
            Library:AddCorner(TransparencyChecker, 4);
            TransparencyBoxInner = Library:Create('Frame', {
                BackgroundColor3 = ColorPicker.Value;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 20;
                Parent = TransparencyBoxOuter;
            });
            Library:AddCorner(TransparencyBoxInner, 4);
            local AlphaGradient = Library:Create('UIGradient', {
                Rotation = 90;
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                });
                Parent = TransparencyBoxInner;
            });

            TransparencyCursor = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(1, 1, 1);
                AnchorPoint = Vector2.new(0.5, 0.5);
                BorderSizePixel = 0;
                Size = UDim2.new(0, 18, 0, 4);
                ZIndex = 21;
                Parent = TransparencyBoxOuter;
            });
            Library:AddCorner(TransparencyCursor, 2);
            Library:Create('UIStroke', {
                Color = Color3.new(0, 0, 0);
                Transparency = 120 / 255;
                Thickness = 1;
                Parent = TransparencyCursor;
            });
        end;

        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, -16, 0, 16);
            Position = UDim2.fromOffset(8, 7);
            Visible = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextSize = Library.FontSize - 1;
            Text = ColorPicker.Title,
            TextWrapped = false;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 16;
            Parent = PickerFrameInner;
        });
        local ContextMenu = {}
        do
            ContextMenu.Options = {}
            ContextMenu.Container = Library:Create('Frame', {
                BorderColor3 = Color3.new(),
                ZIndex = 14,
                Visible = false,
                Parent = ScreenGui
            })

            ContextMenu.Inner = Library:Create('Frame', {
                BackgroundColor3 = Library.BackgroundColor;
                BackgroundTransparency = Library.Transparency.Popup;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 15;
                Parent = ContextMenu.Container;
            });
            Library:AddCorner(ContextMenu.Inner, 8);
            Library:Create('UIListLayout', {
                Name = 'Layout',
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Padding = UDim.new(0, 2);
                Parent = ContextMenu.Inner;
            });
            Library:Create('UIPadding', {
                Name = 'Padding',
                PaddingTop = UDim.new(0, 4),
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 5),
                PaddingRight = UDim.new(0, 5),
                Parent = ContextMenu.Inner,
            });
            local function updateMenuPosition()
                ContextMenu.Container.Position = UDim2.fromOffset(
                    (DisplayFrame.AbsolutePosition.X + DisplayFrame.AbsoluteSize.X) + 4,
                    DisplayFrame.AbsolutePosition.Y + 1
                )
            end

            local function updateMenuSize()
                local menuWidth = 60
                for i, label in next, ContextMenu.Inner:GetChildren() do
                    if label:IsA('TextLabel') then
                        menuWidth = math.max(menuWidth, label.TextBounds.X)
                    end
                end

                ContextMenu.Container.Size = UDim2.fromOffset(
                    menuWidth + 10,
                    ContextMenu.Inner.Layout.AbsoluteContentSize.Y + 8
                )
            end

            DisplayFrame:GetPropertyChangedSignal('AbsolutePosition'):Connect(updateMenuPosition)
            ContextMenu.Inner.Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(updateMenuSize)

            task.spawn(updateMenuPosition)
            task.spawn(updateMenuSize)

            Library:AddToRegistry(ContextMenu.Inner, {
                BackgroundColor3 = 'BackgroundColor';
                BorderColor3 = 'OutlineColor';
            });

            function ContextMenu:Show()
                if Library:IsInsidePopup(DisplayFrame) then
                    Library:RaiseZLayer(self.Container, 800, 'OverlayZ');
                end;
                self.Container.Visible = true
            end

            function ContextMenu:Hide()
                self.Container.Visible = false
            end

            function ContextMenu:AddOption(Str, Callback)
                if type(Callback) ~= 'function' then
                    Callback = function() end
                end

                local Button = Library:CreateLabel({
                    Active = false;
                    Size = UDim2.new(1, 0, 0, 17);
                    TextSize = Library.FontSize - 1;
                    Text = Str;
                    TextColor3 = Library.AccentColor;
                    ZIndex = 16;
                    Parent = self.Inner;
                    TextXAlignment = Enum.TextXAlignment.Left,
                });
                Library.RegistryMap[Button].Properties.TextColor3 = 'AccentColor';
                Button.TextTransparency = 0.35;
                Button.MouseEnter:Connect(function()
                    Button.TextColor3 = Library.FontColor;
                    Button.TextTransparency = Library.Transparency.Text;
                    Library.RegistryMap[Button].Properties.TextColor3 = 'FontColor';
                end);
                Button.MouseLeave:Connect(function()
                    Button.TextColor3 = Library.AccentColor;
                    Button.TextTransparency = 0.35;
                    Library.RegistryMap[Button].Properties.TextColor3 = 'AccentColor';
                end);
                Button.InputBegan:Connect(function(Input)
                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end

                    Callback()
                end)
            end

            ContextMenu:AddOption('Copy color', function()
                Library.ColorClipboard = ColorPicker.Value
                Library:Notify('Copied color!', 2)
            end)

            ContextMenu:AddOption('Paste color', function()
                if not Library.ColorClipboard then
                    return Library:Notify('You have not copied a color!', 2)
                end
                ColorPicker:SetValueRGB(Library.ColorClipboard)
            end)

            ContextMenu:AddOption('Copy HEX', function()
                pcall(setclipboard, ColorPicker.Value:ToHex())
                Library:Notify('Copied hex code to clipboard!', 2)
            end)

            ContextMenu:AddOption('Copy RGB', function()
                pcall(setclipboard, table.concat({ math.floor(ColorPicker.Value.R * 255), math.floor(ColorPicker.Value.G * 255), math.floor(ColorPicker.Value.B * 255) }, ', '))
                Library:Notify('Copied RGB values to clipboard!', 2)
            end)

        end

        Library:AddToRegistry(PickerFrameInner, { BackgroundColor3 = 'BackgroundColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(Highlight, { BackgroundColor3 = 'AccentColor'; });
        Library:AddToRegistry(SatVibMapInner, { BackgroundColor3 = 'BackgroundColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(HueBoxInner, { BackgroundColor3 = 'MainColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(RgbBoxBase.Frame, { BackgroundColor3 = 'MainColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(RgbBox, { TextColor3 = 'FontColor', });
        Library:AddToRegistry(HueBox, { TextColor3 = 'FontColor', });

        local SequenceTable = {};
        for Hue = 0, 1, 0.1 do
            table.insert(SequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)));
        end;

        local HueSelectorGradient = Library:Create('UIGradient', {
            Color = ColorSequence.new(SequenceTable);
            Rotation = 0;
            Parent = HueSelectorInner;
        });
        HueBox.FocusLost:Connect(function(enter)
            if enter then
                local success, result = pcall(Color3.fromHex, HueBox.Text)
                if success and typeof(result) == 'Color3' then
                    ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color3.toHSV(result)
                end
            end

            ColorPicker:Display()
        end)

        RgbBox.FocusLost:Connect(function(enter)
            if enter then
                local r, g, b = RgbBox.Text:match('(%d+),%s*(%d+),%s*(%d+)')
                if r and g and b then
                    ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color3.toHSV(Color3.fromRGB(r, g, b))
                end
            end

            ColorPicker:Display()
        end)

        function ColorPicker:Display()
            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib);
            SatVibMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1);

            Library:Create(DisplayFrame, {
                BackgroundColor3 = ColorPicker.Value;
                BackgroundTransparency = ColorPicker.Transparency;
                BorderColor3 = Library:GetDarkerColor(ColorPicker.Value);
            });
            if TransparencyBoxInner then
                TransparencyBoxInner.BackgroundColor3 = ColorPicker.Value;
                TransparencyCursor.Position = UDim2.new(0.5, 0, ColorPicker.Transparency, 0);
            end;

            CursorOuter.Position = UDim2.new(ColorPicker.Sat, 0, 1 - ColorPicker.Vib, 0);
            HueCursor.Position = UDim2.new(ColorPicker.Hue, 0, 0.5, 0);

            HueBox.Text = '#' .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({ math.floor(ColorPicker.Value.R * 255), math.floor(ColorPicker.Value.G * 255), math.floor(ColorPicker.Value.B * 255) }, ', ')

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value);
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value);
        end;

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func;
            Func(ColorPicker.Value)
        end;

        function ColorPicker:Show()
            for Frame, Val in next, Library.OpenedFrames do
                if Frame.Name == 'Color' then
                    Frame.Visible = false;
                    Library.OpenedFrames[Frame] = nil;
                end;
            end;
            if Library:IsInsidePopup(DisplayFrame) then
                Library:RaiseZLayer(PickerFrameOuter, 800, 'OverlayZ');
            end;

            PickerFrameOuter.Visible = true;
            Library.OpenedFrames[PickerFrameOuter] = true;
        end;
        function ColorPicker:Hide()
            PickerFrameOuter.Visible = false;
            Library.OpenedFrames[PickerFrameOuter] = nil;
        end;
        function ColorPicker:SetValue(HSV, Transparency)
            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3]);
            ColorPicker.Transparency = Transparency or 0;
            ColorPicker:SetHSVFromRGB(Color);
            ColorPicker:Display();
        end;

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Transparency or 0;
            ColorPicker:SetHSVFromRGB(Color);
            ColorPicker:Display();
        end;

        SatVibMap.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                local function UpdateColor(PosX, PosY)
                    local MinX = SatVibMap.AbsolutePosition.X;
                    local MaxX = MinX + SatVibMap.AbsoluteSize.X;
                    local MouseX = math.clamp(PosX, MinX, MaxX);

                    local MinY = SatVibMap.AbsolutePosition.Y;
                    local MaxY = MinY + SatVibMap.AbsoluteSize.Y;
                    local MouseY = math.clamp(PosY, MinY, MaxY);

                    ColorPicker.Sat = (MouseX - MinX) / (MaxX - MinX);
                    ColorPicker.Vib = 1 - ((MouseY - MinY) / (MaxY - MinY));
                    ColorPicker:Display();
                end

                UpdateColor(Input.Position.X, Input.Position.Y)

                local ChangedConn = InputService.InputChanged:Connect(function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        UpdateColor(Change.Position.X, Change.Position.Y)
                    end
                end)

                local EndedConn
                EndedConn = InputService.InputEnded:Connect(function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        Library:AttemptSave()
                    end
                end)
            end
        end);
        HueSelectorInner.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                local function UpdateHue(PosX)
                    local MinX = HueSelectorInner.AbsolutePosition.X;
                    local MaxX = MinX + HueSelectorInner.AbsoluteSize.X;
                    local MouseX = math.clamp(PosX, MinX, MaxX);

                    ColorPicker.Hue = ((MouseX - MinX) / (MaxX - MinX));
                    ColorPicker:Display();
                end

                UpdateHue(Input.Position.X)

                local ChangedConn = InputService.InputChanged:Connect(function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        UpdateHue(Change.Position.X)
                    end
                end)

                local EndedConn
                EndedConn = InputService.InputEnded:Connect(function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        Library:AttemptSave()
                    end
                end)
            end
        end);
        DisplayFrame.InputBegan:Connect(function(Input)
    if Input.UserInputType ~= Enum.UserInputType.MouseButton1
        and Input.UserInputType ~= Enum.UserInputType.Touch then
        return;
    end;
    if PickerFrameOuter.Visible then
        ColorPicker:Hide();
    else
        ColorPicker:Show();
    end;
end);

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input, Processed)
            if Processed then return end;
            if not PickerFrameOuter.Visible then return end;
            if Input.UserInputType ~= Enum.UserInputType.MouseButton1
                and Input.UserInputType ~= Enum.UserInputType.Touch then
                return;
            end;

            local X, Y = InputPosition(Input);

            local PAbs, PSize = PickerFrameOuter.AbsolutePosition, PickerFrameOuter.AbsoluteSize;
            if PointInRect(X, Y, PAbs.X, PAbs.Y, PSize.X, PSize.Y) then
                return;
            end;

            local DAbs, DSize = DisplayFrame.AbsolutePosition, DisplayFrame.AbsoluteSize;
            if PointInRect(X, Y, DAbs.X, DAbs.Y, DSize.X, DSize.Y) then
                return;
            end;

            PickerFrameOuter.Visible = false;
        end));

        if TransparencyBoxInner then
            TransparencyBoxOuter.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    local function UpdateAlpha(PosY)
                        local MinY = TransparencyBoxOuter.AbsolutePosition.Y;
                        local MaxY = MinY + TransparencyBoxOuter.AbsoluteSize.Y;
                        local MouseY = math.clamp(PosY, MinY, MaxY);

                        ColorPicker.Transparency = (MouseY - MinY) / (MaxY - MinY);
                        ColorPicker:Display();
                    end

                    UpdateAlpha(Input.Position.Y)

                    local ChangedConn = InputService.InputChanged:Connect(function(Change)
                        if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                            UpdateAlpha(Change.Position.Y)
                        end
                    end)

                    local EndedConn
                    EndedConn = InputService.InputEnded:Connect(function(EndInput)
                        if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                            ChangedConn:Disconnect()
                            EndedConn:Disconnect()
                            Library:AttemptSave()
                        end
                    end)
                end
            end);
        end;

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
                local AbsPos, AbsSize = PickerFrameOuter.AbsolutePosition, PickerFrameOuter.AbsoluteSize;
                local DFPos = DisplayFrame.AbsolutePosition;
                local DFSize = DisplayFrame.AbsoluteSize;

                if Mouse.X < AbsPos.X or Mouse.X > AbsPos.X + AbsSize.X
                    or Mouse.Y < DFPos.Y or Mouse.Y > AbsPos.Y + AbsSize.Y then

                    if not (Mouse.X >= DFPos.X and Mouse.X <= DFPos.X + DFSize.X
                        and Mouse.Y >= DFPos.Y and Mouse.Y <= DFPos.Y + DFSize.Y) then
                        ColorPicker:Hide();
                    end
                end;

                if not Library:IsMouseOverFrame(ContextMenu.Container) then
                    ContextMenu:Hide()
                end
            end;

            if Input.UserInputType == Enum.UserInputType.MouseButton2 and ContextMenu.Container.Visible then
                if not Library:IsMouseOverFrame(ContextMenu.Container) and not Library:IsMouseOverFrame(DisplayFrame) then
                    ContextMenu:Hide()
                end
            end
        end))

        function ColorPicker:GetTransparency()
            return ColorPicker.Transparency;
        end;

        function ColorPicker:OnTransparencyChanged(Func)
            ColorPicker.TransparencyChanged = Func;
            Func(ColorPicker.Transparency);
        end;

        local _OrigDisplay = ColorPicker.Display;
        ColorPicker.Display = function(self)
            _OrigDisplay(self);
            Library:SafeCallback(ColorPicker.TransparencyChanged, ColorPicker.Transparency);
        end;

        ColorPicker:Display();
        ColorPicker.DisplayFrame = DisplayFrame

        Options[Idx] = ColorPicker;

        return self;
    end;

    function Funcs:AddColorPickerAlpha(Idx, Info)
        Info = Info or {};
        if Info.Transparency == nil then
            Info.Transparency = 0;
        end;
        return Funcs.AddColorPicker(self, Idx, Info);
    end;

    function Funcs:AddKeyPicker(Idx, Info)
        Info = Info or {};
        local ParentObj = self;
        local Container = self.Container;
        local ParentCard = self;
        if self.Type == 'Toggle' or self.Type == 'Label' then
            ParentCard = self.ParentCard;
        elseif not self.Resize then
            ParentCard = self.ParentCard or self.Card;
        end;
        if not Container and ParentCard then
            Container = ParentCard.Container;
        end;
        assert(Info.Default ~= nil or Info.Key ~= nil, 'AddKeyPicker: Missing default value.');

        local KeyPicker = {
            Value = 'None';
            Default = Info.Default or Info.Key;
            DefaultMode = NormalizeLegacyMode(Info.Mode or 'Toggle');
            Toggled = false;
            Mode = NormalizeLegacyMode(Info.Mode or 'Toggle');
            Type = 'KeyPicker';
            Callback = Info.Callback or function(Value) end;
            ChangedCallback = Info.ChangedCallback or function(New) end;
            SyncToggleState = Info.SyncToggleState or false;
            ParentObject = ParentObj;
            _syncing = false;
        };
        local Bind = Library:CreateBind(KeyPicker, 'keypicker', {
            Key = Info.Default or Info.Key or 'None';
            Mode = BindModeFromLegacy(KeyPicker.Mode);
            Label = Info.Text or tostring(Idx);
            NoHUD = Info.NoUI or Info.NoHUD or false;
        });
        KeyPicker.Bind = Bind;
        KeyPicker.Value = Bind.Key or 'None';
        if Bind.Mode == 'always' then
            KeyPicker.Toggled = true;
        elseif ParentObj and ParentObj.Type == 'Toggle' and KeyPicker.SyncToggleState then
            KeyPicker.Toggled = ParentObj.Value and true or false;
            if Bind.Mode == 'toggle' then
                Bind.Active = KeyPicker.Toggled;
                Bind.Value = KeyPicker.Toggled;
            end;
        end;

        local Row, Button, ButtonLabel, SideLabel, Stroke, WaitGlow, Gradient;
        local Hovered = false;
        local Hover = 0;
        local Wait = 0;
        local Pulse = 0;

        local function UpdateVisual()
            if not Button then
                return;
            end;
            local IsWaiting = Library.ActiveKeybind == KeyPicker;
            local Main = Library.MainColor;
            local Accent = Library.AccentColor;
            local Font = Library.FontColor;
            local BgFactor = 1 + Hover * 0.05;
            Button.BackgroundColor3 = Color3.fromRGB(
                math.clamp(math.floor(Main.R * 255 * BgFactor), 0, 255),
                math.clamp(math.floor(Main.G * 255 * BgFactor), 0, 255),
                math.clamp(math.floor(Main.B * 255 * BgFactor), 0, 255)
            );
            Button.BackgroundTransparency = 1 - 82 / 255;
            if Wait > 0.01 then
                local PulseI = (math.sin(Pulse) * 0.5 + 0.5) * 0.4 + 0.6;
                local Shift = math.sin(Pulse * 0.5) * 0.5 + 0.5;
                local BaseAccent = ByteColor(Accent, 255);
                local ColL = LightenByteColor(BaseAccent, 1 + PulseI * 0.3);
                local ColR = DarkenByteColor(BaseAccent, 0.7 + PulseI * 0.2);
                local LeftCol = Shift > 0.5 and ColR or ColL;
                local RightCol = Shift > 0.5 and ColL or ColR;
                WaitGlow.Visible = true;
                WaitGlow.BackgroundTransparency = math.clamp(1 - Wait * 0.4, 0, 1);
                Gradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, ByteToColor3(LeftCol));
                    ColorSequenceKeypoint.new(1, ByteToColor3(RightCol));
                });
                local WaitingBorder = LightenByteColor(BaseAccent, 1 + PulseI * 0.2);
                Stroke.Color = ByteToColor3(WaitingBorder);
                Stroke.Transparency = math.clamp(1 - Wait, 0, 1);
            else
                WaitGlow.Visible = false;
                Stroke.Color = Library.Black;
                Stroke.Transparency = 1;
            end;
            local TextMix = math.max(Hover, Wait);
            local TextAlpha = 82 + (235 - 82) * TextMix;
            local TextColor = Accent:Lerp(Font, TextMix);
            local KeyText = IsWaiting and '...' or BindKeyName(Bind.Key);
            ButtonLabel.Text = KeyText;
            ButtonLabel.TextColor3 = TextColor;
            ButtonLabel.TextTransparency = math.clamp(1 - TextAlpha / 255, 0, 1);
            SideLabel.TextColor3 = TextColor;
            SideLabel.TextTransparency = math.clamp(1 - TextAlpha / 255, 0, 1);
        end;

        if not Info.NoUI and Container then
            Row = Library:Create('Frame', {
                Name = 'KeyPicker_' .. tostring(Idx);
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 22);
                ZIndex = 5;
                Parent = Container;
            });
            Button = Library:Create('Frame', {
                Name = 'Keybind';
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = 1 - 82 / 255;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(0, 0);
                Size = UDim2.fromOffset(80, 22);
                Active = true;
                ClipsDescendants = false;
                ZIndex = 6;
                Parent = Row;
            });
            Library:AddCorner(Button, Library.Rounding.Keybind);
            WaitGlow = Library:Create('Frame', {
                Name = 'WaitGlow';
                BackgroundColor3 = Color3.new(1, 1, 1);
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(2, 2);
                Size = UDim2.new(1, -4, 1, -4);
                Visible = false;
                ZIndex = 7;
                Parent = Button;
            });
            Library:AddCorner(WaitGlow, math.max(0, Library.Rounding.Keybind - 2));
            Gradient = Library:Create('UIGradient', {
                Rotation = 0;
                Parent = WaitGlow;
            });
            ButtonLabel = Library:CreateLabel({
                Size = UDim2.fromScale(1, 1);
                TextSize = Library.FontSize;
                Text = BindKeyName(Bind.Key);
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Center;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 8;
                Parent = Button;
            });
            Library:RemoveFromRegistry(ButtonLabel);
            SideLabel = Library:CreateLabel({
                Position = UDim2.fromOffset(88, 0);
                Size = UDim2.new(1, -98, 1, 0);
                TextSize = Library.FontSize;
                Text = Info.Text or '';
                TextWrapped = false;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Center;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 6;
                Parent = Row;
            });
            Library:RemoveFromRegistry(SideLabel);
            Stroke = Library:Create('UIStroke', {
                Color = Library.Black;
                Thickness = 1;
                Transparency = 1;
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
                Parent = Button;
            });
            Button.MouseEnter:Connect(function()
                Hovered = true;
            end);
            Button.MouseLeave:Connect(function()
                Hovered = false;
            end);
            Button.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Library.ConsumedInput or Library.ActiveBindOverlay or Library.ListeningBind then
                        return;
                    end;
                    if Library:IsBlockedByPopup(Button) then
                        return;
                    end;
                    if Library.ActiveKeybind == KeyPicker then
                        return;
                    end;
                    if Library.ActiveKeybind then
                        Library:CancelKeybindCapture();
                    end;
                    Library.ActiveKeybind = KeyPicker;
                    Library.ConsumedInput = true;
                    UpdateVisual();
                end;
            end);
            if ParentCard and ParentCard.AddBlank then
                ParentCard:AddBlank(Info.BlankSize or 8);
            end;
            if ParentCard and ParentCard.Resize then
                ParentCard:Resize();
            end;
            KeyPicker.Button = Button;
            KeyPicker.Row = Row;
            KeyPicker.ButtonLabel = ButtonLabel;
            KeyPicker.SideLabel = SideLabel;
            KeyPicker.Stroke = Stroke;
            KeyPicker.WaitGlow = WaitGlow;
            KeyPicker.Gradient = Gradient;
        end;

        function KeyPicker:UpdateVisual()
            UpdateVisual();
        end;

        function KeyPicker:RefreshWaitVisual()
            UpdateVisual();
        end;

        function KeyPicker:Update()
            if Info.NoUI then
                return;
            end;
            local State = KeyPicker:GetState();
            if KeyPicker.SyncToggleState and ParentObj and ParentObj.Type == 'Toggle' and not KeyPicker._syncing then
                if ParentObj.Value ~= State then
                    KeyPicker._syncing = true;
                    ParentObj:SetValue(State);
                    KeyPicker._syncing = false;
                end;
            end;
            UpdateVisual();
        end;

        function KeyPicker:GetState()
            if Bind.Mode == 'always' then
                return true;
            elseif Bind.Mode == 'hold on' or Bind.Mode == 'hold off' then
                return Bind.Value == true;
            end;
            return KeyPicker.Toggled == true;
        end;

        function KeyPicker:OnBindKeyChanged(Token)
            KeyPicker.Value = Token or 'None';
            UpdateVisual();
        end;

        function KeyPicker:OnBindModeChanged()
            KeyPicker.Mode = LegacyModeFromBind(Bind.Mode);
            KeyPicker:Update();
        end;

        function KeyPicker:OnBindStateChanged(Value)
            if KeyPicker.Toggled == Value then
                return;
            end;
            KeyPicker.Toggled = Value;
            if KeyPicker.SyncToggleState and ParentObj and ParentObj.Type == 'Toggle' and not KeyPicker._syncing then
                KeyPicker._syncing = true;
                ParentObj:SetValue(Value);
                KeyPicker._syncing = false;
            end;
            Library:SafeCallback(KeyPicker.Callback, Value);
            Library:SafeCallback(KeyPicker.Clicked, Value);
            KeyPicker:Update();
        end;

        function KeyPicker:ApplyCapturedKey(Token)
            Library:SetBindKey(Bind, Token);
            if Token == nil then
                Bind.Active = false;
                KeyPicker.Toggled = false;
            end;
            UpdateVisual();
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyPicker.Value);
            Library:SafeCallback(KeyPicker.Changed, KeyPicker.Value);
            Library:AttemptSave();
            KeyPicker:Update();
        end;

        function KeyPicker:SetValue(Data)
            local Key, Mode;
            if type(Data) == 'table' then
                Key = Data[1];
                if Key == nil then
                    Key = Data.Key;
                end;
                Mode = Data[2];
                if Mode == nil then
                    Mode = Data.Mode;
                end;
            elseif type(Data) == 'string' then
                Key = Data;
            end;
            if Key ~= nil then
                Library:SetBindKey(Bind, Key == 'None' and nil or Key);
            end;
            if Mode ~= nil then
                KeyPicker.Mode = NormalizeLegacyMode(Mode);
                Library:SetBindMode(Bind, BindModeFromLegacy(KeyPicker.Mode));
            end;
            KeyPicker.Value = Bind.Key or 'None';
            KeyPicker:Update();
            Library:AttemptSave();
        end;

        function KeyPicker:OnClick(Callback)
            KeyPicker.Clicked = Callback;
        end;

        function KeyPicker:OnChanged(Callback)
            KeyPicker.Changed = Callback;
            Callback(KeyPicker.Value);
        end;

        function KeyPicker:DoClick()
            if ParentObj and ParentObj.Type == 'Toggle' and KeyPicker.SyncToggleState then
                ParentObj:SetValue(not ParentObj.Value);
                KeyPicker.Toggled = ParentObj.Value;
            end;
            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled);
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled);
        end;

        if ParentObj and ParentObj.Addons then
            table.insert(ParentObj.Addons, KeyPicker);
        end;
        table.insert(Library.KeyPickerList, KeyPicker);
        Options[Idx] = KeyPicker;

        if Button then
            Library:CreateTicker(function(_, Delta)
                if not Row then
                    return;
                end;
                Delta = Delta or 0;
                local IsWaiting = Library.ActiveKeybind == KeyPicker;
                if IsWaiting and not Library:IsAncestorVisible(Row) then
                    Library.ActiveKeybind = nil;
                    IsWaiting = false;
                    UpdateVisual();
                end;
                local HoveredActive = Hovered and not Library.ActiveBindOverlay and (Library.ActiveKeybind == nil or IsWaiting) and not Library.ListeningBind;
                Hover = Hover + ((HoveredActive and 1 or 0) - Hover) * math.min(12 * Delta, 1);
                Wait = Wait + ((IsWaiting and 1 or 0) - Wait) * math.min(12 * Delta, 1);
                if IsWaiting then
                    Pulse = Pulse + Delta * 3;
                    if Pulse > 6.28318 then
                        Pulse = Pulse - 6.28318;
                    end;
                end;
                UpdateVisual();
            end);
        end;
        UpdateVisual();

        return self;
    end;

    BaseAddons.__index = Funcs;
    BaseAddons.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;

local BaseCard = {};

do
    local Funcs = {};
    function Funcs:AddBlank(Size)
        local Card = self;
        local Container = Card.Container;
        Library:Create('Frame', {
            Name = 'Blank';
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, Size);
            ZIndex = 1;
            Parent = Container;
        });
    end;

    function Funcs:AddPopup(...)
        local A, B = ...;
        local Label, Width;
        if type(A) == 'table' then
            Label = A.Label or A[1];
            Width = A.Width or A[2];
        else
            Label = A;
            if type(B) == 'table' then
                Width = B.Width;
            else
                Width = B;
            end;
        end;
        Label = tostring(Label or '##popup');
        Width = tonumber(Width) or 200;

        local Card = self;
        local Container = Card.Container;
        assert(Container, 'AddPopup: no card container.');

        local Children = Container:GetChildren();
        local Row, BestOrder;
        for Idx = #Children, 1, -1 do
            local Child = Children[Idx];
            if Child:IsA('GuiObject') and Child.Name ~= 'Blank' and Child.Visible ~= false then
                local Order = Child.LayoutOrder or 0;
                if not BestOrder or Order > BestOrder then
                    Row = Child;
                    BestOrder = Order;
                end;
            end;
        end;
        if not Row then
            Row = Library:Create('Frame', {
                Name = 'PopupRow';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 16);
                ZIndex = 5;
                LayoutOrder = 1;
                Parent = Container;
            });
        elseif Row:GetAttribute('PopupRow') == 'Dropdown' or Row:GetAttribute('PopupRow') == 'Input' then
            local Siblings = Container:GetChildren();
            for Idx = #Siblings, 1, -1 do
                if Siblings[Idx] == Row then
                    for Back = Idx - 1, 1, -1 do
                        local Prev = Siblings[Back];
                        if Prev:IsA('GuiObject') and Prev.Name ~= 'Blank' and Prev.Visible ~= false then
                            if Prev:IsA('TextLabel') then
                                Row = Prev;
                            end;
                            break;
                        end;
                    end;
                    break;
                end;
            end;
        end;

        local RowH = Row.Size.Y.Offset;
        if Row.Size.Y.Scale > 0 then
            RowH = math.max(RowH, Row.AbsoluteSize.Y);
        end;
        if RowH <= 0 then RowH = 16; end;
        local DotsH = math.max(RowH, 16);

        local DotsHost = Library:Create('Frame', {
            Name = 'PopupDots';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Active = true;
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(16, DotsH);
            ZIndex = 50;
            Parent = Row;
        });

        local function UpdateDotsHost()
            local CPos, CSize = Container.AbsolutePosition, Container.AbsoluteSize;
            local RPos, RSize = Row.AbsolutePosition, Row.AbsoluteSize;
            local X = (CPos.X + CSize.X - 16) - RPos.X;
            local Y = 0;
            if RSize.Y > 0 then
                Y = math.floor((RSize.Y - DotsH) * 0.5);
            end;
            DotsHost.Position = UDim2.fromOffset(math.floor(X), Y);
        end;
        UpdateDotsHost();
        Container:GetPropertyChangedSignal('AbsoluteSize'):Connect(UpdateDotsHost);
        Container:GetPropertyChangedSignal('AbsolutePosition'):Connect(UpdateDotsHost);
        Row:GetPropertyChangedSignal('AbsolutePosition'):Connect(UpdateDotsHost);
        Row:GetPropertyChangedSignal('AbsoluteSize'):Connect(UpdateDotsHost);

        local DotFrames = {};
        for I = 0, 2 do
            local Dot = Library:Create('Frame', {
                Name = 'Dot' .. tostring(I + 1);
                BackgroundColor3 = Library.AccentColor;
                BackgroundTransparency = Library.Transparency.Dim;
                BorderSizePixel = 0;
                AnchorPoint = Vector2.new(0.5, 0.5);
                Position = UDim2.new(0, 1 + I * 7, 0.5, 0);
                Size = UDim2.fromOffset(3, 3);
                ZIndex = 51;
                Parent = DotsHost;
            });
            Library:AddCorner(Dot, 999);
            Library:AddToRegistry(Dot, { BackgroundColor3 = 'AccentColor' });
            DotFrames[I + 1] = Dot;
        end;

        local PopupFrame = Library:Create('Frame', {
            Name = 'Popup_' .. Label;
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Active = true;
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(Width, 0);
            ClipsDescendants = true;
            Visible = false;
            ZIndex = 600;
            Parent = ScreenGui;
        });
        PopupFrame:SetAttribute('PopupLayer', true);
        Library:AddCorner(PopupFrame, Library.Rounding.Popup);
        local PopupBlur = Library:AddBlurImage(PopupFrame, Library.Rounding.Popup, 600);
        Library:AddUIBlur(PopupFrame);
        Library:AddToRegistry(PopupFrame, { BackgroundColor3 = 'BackgroundColor' });

        local Blocker = Library:Create('Frame', {
            Name = 'PopupBlocker';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Active = true;
            Size = UDim2.fromScale(1, 1);
            Visible = false;
            ZIndex = 599;
            Parent = ScreenGui;
        });

        local Scroll = Library:Create('ScrollingFrame', {
            Name = 'Scroll';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Active = true;
            Position = UDim2.fromOffset(10, 10);
            Size = UDim2.new(1, -20, 0, 0);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            ScrollingDirection = Enum.ScrollingDirection.Y;
            ScrollBarThickness = 0;
            BottomImage = '';
            TopImage = '';
            ZIndex = 601;
            Parent = PopupFrame;
        });
        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Scroll;
        });

        local Popup = {
            Label = Label;
            Width = Width;
            Frame = PopupFrame;
            Container = Scroll;
            Dots = DotsHost;
            DotsHost = DotsHost;
            Blocker = Blocker;
            ContentHeight = 0;
            FullHeight = 0;
            IsOpen = false;
            IsPopup = true;
        };

        local function RaisePopupZ(Inst)
            if not Inst:IsA('GuiObject') then return end;
            if Inst:GetAttribute('PopupZRaised') then return end;
            Inst:SetAttribute('PopupZRaised', true);
            Inst.ZIndex = 600 + math.max(1, tonumber(Inst.ZIndex) or 1);
        end;
        local function NormalizePopupZ()
            for _, Child in ipairs(Scroll:GetChildren()) do
                RaisePopupZ(Child);
                for _, Descendant in ipairs(Child:GetDescendants()) do
                    RaisePopupZ(Descendant);
                end;
            end;
        end;

        local OpenAnim;
        local function ApplyOpen()
            local Value = 0;
            if OpenAnim then Value = OpenAnim.Value or 0; end;
            local Eased = Library:OutCubic(Value);
            PopupFrame.Size = UDim2.fromOffset(Width, Popup.FullHeight * Eased);
            PopupFrame.BackgroundTransparency = 1 - (170 / 255) * Eased;
            Library:SetBlurAlpha(PopupBlur, Eased);
            if Value <= 0.001 and OpenAnim and OpenAnim.Target == 0 then
                PopupFrame.Visible = false;
                Blocker.Visible = false;
            end;
        end;

        local function UpdatePopupPosition()
            UpdateDotsHost();
            local Abs = DotsHost.AbsolutePosition;
            local Size = DotsHost.AbsoluteSize;
            PopupFrame.Position = UDim2.fromOffset(math.floor(Abs.X), math.floor(Abs.Y + Size.Y + 4));
        end;

        function Popup:Resize()
            NormalizePopupZ();
            local Size = 0;
            for _, Element in next, Scroll:GetChildren() do
                if (not Element:IsA('UIListLayout')) and Element:IsA('GuiObject') and Element.Visible then
                    Size = Size + Element.Size.Y.Offset;
                end;
            end;
            Popup.ContentHeight = Size;
            Popup.FullHeight = math.min(Size + 20, 400);
            Scroll.Size = UDim2.new(1, -20, 0, math.max(0, Popup.FullHeight - 20));
            Scroll.CanvasSize = UDim2.new(0, 0, 0, Size);
            ApplyOpen();
        end;

        local Hovered = false;
        local HoverAnim, DotOpenAnim;
        local function UpdateDotsVisual()
            local K = math.max(HoverAnim.Value, DotOpenAnim.Value);
            local T = Library.Transparency.Dim + (0 - Library.Transparency.Dim) * K;
            for _, Dot in ipairs(DotFrames) do
                Dot.BackgroundTransparency = T;
            end;
        end;
        HoverAnim = Library:CreateAnimation(12, 0, UpdateDotsVisual);
        DotOpenAnim = Library:CreateAnimation(10, 0, UpdateDotsVisual);
        OpenAnim = Library:CreateAnimation(14, 0, ApplyOpen);
        UpdateDotsVisual();

        local function AncestorsVisible(Obj)
            local Current = Obj;
            while Current and Current ~= ScreenGui do
                if Current:IsA('GuiObject') and Current.Visible == false then
                    return false;
                end;
                Current = Current.Parent;
            end;
            return true;
        end;

        local function SetOpen(Open)
            Open = Open == true;
            if Popup.IsOpen == Open then return end;
            if Open then
                local Active = Library.ActivePopup;
                if Active and Active ~= Popup and Active.Close then
                    Active:Close();
                end;
                Library.ActivePopup = Popup;
            elseif Library.ActivePopup == Popup then
                Library.ActivePopup = nil;
            end;
            Popup.IsOpen = Open;
            DotOpenAnim.Target = Open and 1 or 0;
            if Open then
                NormalizePopupZ();
                Popup:Resize();
                UpdatePopupPosition();
                OpenAnim.Speed = 14;
                OpenAnim.Target = 1;
                PopupFrame.Visible = true;
                Blocker.Visible = true;
            else
                OpenAnim.Speed = 16;
                OpenAnim.Target = 0;
            end;
        end;
        function Popup:Open() SetOpen(true) end;
        function Popup:Close() SetOpen(false) end;
        function Popup:Toggle() SetOpen(not Popup.IsOpen) end;
        function Popup:SetWidth(NewWidth)
            Width = tonumber(NewWidth) or Width;
            Popup.Width = Width;
            Popup:Resize();
        end;

        Blocker.InputBegan:Connect(function(Input)
    if not Popup.IsOpen then return end;
    if Input.UserInputType ~= Enum.UserInputType.MouseButton1
        and Input.UserInputType ~= Enum.UserInputType.Touch then
        return;
    end;

    if Library.ConsumedInput or Library.ActiveBindOverlay
        or Library.ListeningBind or Library.ActiveKeybind then
        return;
    end;

    local function Inside(X, Y)
        local P, S = PopupFrame.AbsolutePosition, PopupFrame.AbsoluteSize;
        if PointInRect(X, Y, P.X, P.Y, S.X, S.Y) then
            return true;
        end;
        if Library:IsPointerOverOpenedFrame(X, Y) then
            return true;
        end;
        if Library:IsPointerInBindOverlay(X, Y) then
            return true;
        end;
        return false;
    end;

    local MX, MY = Library:GetPointerPosition();
    local IX, IY = InputPosition(Input);
    if Inside(MX, MY) or Inside(IX, IY) then
        return;
    end;

    Library.ConsumedInput = true;
    Popup:Close();
end);

        DotsHost.MouseEnter:Connect(function()
            Hovered = true;
            HoverAnim.Target = 1;
        end);
        DotsHost.MouseLeave:Connect(function()
            Hovered = false;
            HoverAnim.Target = 0;
        end);
        DotsHost.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Library.ConsumedInput = true;
                Popup:Toggle();
            end;
        end);

        Library:CreateTicker(function()
            if Popup.IsOpen then
                if not AncestorsVisible(DotsHost) then
                    Popup:Close();
                else
                    NormalizePopupZ();
                    UpdatePopupPosition();
                end;
            end;
        end);

        table.insert(Library.Popups, Popup);
        setmetatable(Popup, BaseCard);
        Popup:Resize();
        return Popup;
    end;

    function Funcs:AddRow(Columns)
        local Card = self
        local Container = Card.Container

        local ColumnsCount = type(Columns) == 'number' and math.max(1, Columns) or 2

        local RowOuter = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            ZIndex = 1,
            Parent = Container
        })

        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = RowOuter
        })

        local Boxes = {}

        for i = 1, ColumnsCount do
            local Box = { Type = 'Card' }

            local BoxContainer = Library:Create('Frame', {
                BackgroundTransparency = 1,
                Size = UDim2.new(1 / ColumnsCount, -((ColumnsCount - 1) * 8) / ColumnsCount, 1, 0),
                ZIndex = 1,
                Parent = RowOuter
            })

            local BoxLayout = Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
                Parent = BoxContainer
            })

            Box.Container = BoxContainer
            setmetatable(Box, BaseCard)

            function Box:Resize()
                local maxHeight = 0
                for _, child in next, RowOuter:GetChildren() do
                    if child:IsA('Frame') then
                        local layout = child:FindFirstChildOfClass('UIListLayout')
                        if layout and layout.AbsoluteContentSize.Y > maxHeight then
                            maxHeight = layout.AbsoluteContentSize.Y
                        end
                    end
                end
                RowOuter.Size = UDim2.new(1, 0, 0, maxHeight)
                if Card.Resize then
                    Card:Resize()
                end
            end

            BoxLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                Box:Resize()
            end)

            table.insert(Boxes, Box)
        end

        Card:AddBlank(1)
        if Card.Resize then Card:Resize() end

        return unpack(Boxes)
    end;
    function Funcs:AddLabel(Text, DoesWrap)
        local Label = {};

        local Card = self;
        local Container = Card.Container;

        local TextLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 18);
            TextSize = Library.FontSize;
            Text = Text;
            TextWrapped = DoesWrap or false,
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Container;
        });
        if DoesWrap then
            local Y = select(2, Library:GetTextBounds(Text, Library.Font, Library.FontSize, Vector2.new(TextLabel.AbsoluteSize.X, math.huge)))
            TextLabel.Size = UDim2.new(1, 0, 0, Y)
        else
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 4);
                FillDirection = Enum.FillDirection.Horizontal;
                HorizontalAlignment = Enum.HorizontalAlignment.Right;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = TextLabel;
            });
        end

        Label.TextLabel = TextLabel;
        Label.Container = Container;
        Label.ParentCard = Card;
        function Label:SetText(Text)
            TextLabel.Text = Text

            if DoesWrap then
                local Y = select(2, Library:GetTextBounds(Text, Library.Font, Library.FontSize, Vector2.new(TextLabel.AbsoluteSize.X, math.huge)))
                TextLabel.Size = UDim2.new(1, 0, 0, Y)
            end

            Card:Resize();
        end

        if (not DoesWrap) then
            setmetatable(Label, BaseAddons);
        end

        Card:AddBlank(8);
        Card:Resize();

        return Label;
    end;
    function Funcs:AddButton(...)
        local Button = {};
        local function ProcessButtonParams(Class, Obj, ...)
            local Props = select(1, ...)
            if type(Props) == 'table' then
                Obj.Text = Props.Text
                Obj.Func = Props.Func
                Obj.DoubleClick = Props.DoubleClick
                Obj.Tooltip = Props.Tooltip
            else
                Obj.Text = select(1, ...)
                Obj.Func = select(2, ...)
            end

            assert(type(Obj.Func) == 'function', 'AddButton: `Func` callback is missing.');
        end

        ProcessButtonParams('Button', Button, ...)

        local Card = self;
        local Container = Card.Container;

        local function CreateBaseButton(Button)
            local Outer = Library:Create('Frame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 24);
                ZIndex = 5;
            });
            local Inner = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Button;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 6;
                Parent = Outer;
            });
            Library:AddCorner(Inner, Library.Rounding.Button);
            local Label = Library:CreateLabel({
                Size = UDim2.fromScale(1, 1);
                TextSize = Library.FontSize;
                Text = Button.Text;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 7;
                Parent = Inner;
            });
            Library:AddToRegistry(Inner, {
                BackgroundColor3 = 'MainColor';
            });
            Library:RemoveFromRegistry(Label);
            Library:AddToRegistry(Label, { TextColor3 = 'FontColor' });
            local Stroke = Library:AddStroke(Inner, 'OutlineColor', 1 - 45 / 255, 1);
            local function UpdateButtonVisual()
                local Hover = Button._HoverAnim.Value;
                local Active = Button._ActiveAnim.Value;
                Inner.BackgroundColor3 = Library.MainColor:Lerp(Library.AccentColor, Active);
                local T = Library.Transparency.Button + (Library.Transparency.ButtonHover - Library.Transparency.Button) * Hover;
                Inner.BackgroundTransparency = T + (0 - T) * Active;
                Stroke.Transparency = (1 - 45 / 255) + ((1 - 90 / 255) - (1 - 45 / 255)) * Hover;
                local LT = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover;
                if not Button.Locked then
                    Label.TextColor3 = Library.FontColor:Lerp(Library.MainColor, Active);
                    Label.TextTransparency = LT + (0 - LT) * Active;
                end;
            end;
            Button._HoverAnim = Library:CreateAnimation(12, 0, UpdateButtonVisual);
            Button._ActiveAnim = Library:CreateAnimation(15, 0, UpdateButtonVisual);
            UpdateButtonVisual();

            local function SetHovered(Hovered)
                Button._HoverAnim.Target = Hovered and 1 or 0;
            end
            local function SetPressed(Pressed)
                Button._Pressed = Pressed
                Button._ActiveAnim.Target = Pressed and 1 or 0;
            end
            Outer.MouseEnter:Connect(function() SetHovered(true) end);
            Outer.MouseLeave:Connect(function()
                SetHovered(false);
                SetPressed(false);
            end);
            Outer.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SetPressed(true);
                    local EndConn;
                    EndConn = InputService.InputEnded:Connect(function(EndInput)
                        if EndInput.UserInputType == Enum.UserInputType.MouseButton1 or EndInput.UserInputType == Enum.UserInputType.Touch then
                            EndConn:Disconnect();
                            SetPressed(false);
                        end
                    end);
                    task.delay(0.6, function()
                        if EndConn then EndConn:Disconnect() end
                        SetPressed(false);
                    end);
                end
            end);

            return Outer, Inner, Label
        end

        local function InitEvents(Button)
            local function WaitForEvent(event, timeout, validator)
                local bindable = Instance.new('BindableEvent')
                local connection = event:Once(function(...)

                    if type(validator) == 'function' and validator(...) then
                        bindable:Fire(true)
                    else
                        bindable:Fire(false)
                    end
                end)
                task.delay(timeout, function()
                    connection:disconnect()
                    bindable:Fire(false)
                end)
                return bindable.Event:Wait()
            end

            local function ValidateClick(Input)
                if Library:MouseIsOverOpenedFrame(Button.Outer) then
                    return false
                end

                if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                    return false
                end

                return true
            end

            Button.Outer.InputBegan:Connect(function(Input)
                if not ValidateClick(Input) then return end

                if Button.Locked then return end

                if Button.DoubleClick then
                    Library:RemoveFromRegistry(Button.Label)
                    Library:AddToRegistry(Button.Label, { TextColor3 = 'AccentColor' })

                    Button.Label.TextColor3 = Library.AccentColor
                    Button.Label.Text = 'Are you sure?'
                    Button.Locked = true

                    local clicked = WaitForEvent(Button.Outer.InputBegan, 0.5, ValidateClick)

                    Library:RemoveFromRegistry(Button.Label)
                    Library:AddToRegistry(Button.Label, { TextColor3 = 'FontColor' })

                    Button.Label.TextColor3 = Library.FontColor
                    Button.Label.Text = Button.Text
                    task.defer(rawset, Button, 'Locked', false)

                    if clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    return
                end

                Library:SafeCallback(Button.Func);
            end)
        end

        Button.Outer, Button.Inner, Button.Label = CreateBaseButton(Button)
        Button.Outer.Parent = Container

        InitEvents(Button)

        function Button:AddTooltip(tooltip)
            if type(tooltip) == 'string' then
                Library:AddToolTip(tooltip, self.Outer)
            end
            return self
        end

        function Button:AddButton(...)
            local SubButton = {}

            ProcessButtonParams('SubButton', SubButton, ...)

            self.Outer.Size = UDim2.new(0.5, -4, 0, 24)

            SubButton.Outer, SubButton.Inner, SubButton.Label = CreateBaseButton(SubButton)

            SubButton.Outer.Position = UDim2.new(1, 8, 0, 0)
            SubButton.Outer.Size = UDim2.new(0.5, -4, 0, 24)
            SubButton.Outer.Parent = self.Outer

            function SubButton:AddTooltip(tooltip)
                if type(tooltip) == 'string' then
                    Library:AddToolTip(tooltip, self.Outer)
                 end
                return SubButton
            end

            if type(SubButton.Tooltip) == 'string' then
                SubButton:AddTooltip(SubButton.Tooltip)
            end

            InitEvents(SubButton)
            return SubButton
        end

        if type(Button.Tooltip) == 'string' then
            Button:AddTooltip(Button.Tooltip)
        end

        Card:AddBlank(8);
        Card:Resize();

        return Button;
    end;

    function Funcs:AddDivider()
        local Card = self;
        local Container = self.Container

        local Divider = {
            Type = 'Divider',
        }

        Card:AddBlank(4);
        local DividerOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 9);
            ZIndex = 5;
            Parent = Container;
        });
        local DividerInner = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = Library.Transparency.Separator;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, 4);
            Size = UDim2.new(1, 0, 0, 1);
            ZIndex = 6;
            Parent = DividerOuter;
        });
        Library:AddToRegistry(DividerInner, {
            BackgroundColor3 = 'AccentColor';
        });
        Card:AddBlank(8);
        Card:Resize();
    end

    function Funcs:AddInput(Idx, Info)
        assert(Info.Text, 'AddInput: Missing `Text` string.')

        local Textbox = {
            Value = Info.Default or '';
            Default = Info.Default or '';
            Numeric = Info.Numeric or false;
            Finished = Info.Finished or false;
            Type = 'Input';
            Callback = Info.Callback or function(Value) end;
        };
        local Card = self;
        local Container = Card.Container;

        local InputLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 17);
            TextSize = Library.FontSize;
            Text = Info.Text;
            TextColor3 = Library.AccentColor;
            TextTransparency = Library.Transparency.Dim;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Container;
        });
        Library:RemoveFromRegistry(InputLabel);
        Library:AddToRegistry(InputLabel, { TextColor3 = 'AccentColor' });

        Card:AddBlank(2);

        local TextBoxOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 24);
            ZIndex = 5;
            Parent = Container;
        });
        TextBoxOuter:SetAttribute('PopupRow', 'Input');
        local TextBoxInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Button;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 6;
            Parent = TextBoxOuter;
        });
        Library:AddCorner(TextBoxInner, Library.Rounding.Control);
        Library:AddToRegistry(TextBoxInner, {
            BackgroundColor3 = 'MainColor';
        });
        local InputHovered, InputFocused = false, false;
        local InputHoverAnim, InputActiveAnim;
        local InputStroke = Library:AddStroke(TextBoxInner, 'OutlineColor', 1 - 45 / 255, 1);
        local function UpdateInputVisual()
            local Hover = InputHoverAnim.Value;
            local Active = InputActiveAnim.Value;
            TextBoxInner.BackgroundColor3 = Library:LightenColor(Library.MainColor, 1 + 0.05 * Hover + 0.03 * Active);
            InputStroke.Color = Library.OutlineColor:Lerp(Library.AccentColor, Active);
            InputStroke.Transparency = (1 - 45 / 255) + ((1 - 90 / 255) - (1 - 45 / 255)) * Hover;
            InputStroke.Transparency = InputStroke.Transparency + (0 - InputStroke.Transparency) * Active;
            InputLabel.TextColor3 = Library.AccentColor:Lerp(Library.FontColor, math.max(Hover, Active));
            InputLabel.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * math.max(Hover, Active);
        end;
        InputHoverAnim = Library:CreateAnimation(12, 0, UpdateInputVisual);
        InputActiveAnim = Library:CreateAnimation(12, 0, UpdateInputVisual);
        TextBoxOuter.MouseEnter:Connect(function()
            InputHovered = true;
            InputHoverAnim.Target = 1;
        end);
        TextBoxOuter.MouseLeave:Connect(function()
            InputHovered = false;
            InputHoverAnim.Target = InputHovered and 1 or 0;
        end);
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, TextBoxOuter)
        end

        local Container = Library:Create('Frame', {
            BackgroundTransparency = 1;
            ClipsDescendants = true;

            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -16, 1, 0);

            ZIndex = 7;
            Parent = TextBoxInner;
        })

        local Box = Library:Create('TextBox', {
            BackgroundTransparency = 1;

            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(5, 1),

            Font = Library.Font;
            PlaceholderColor3 = Color3.fromRGB(190, 190, 190);
            PlaceholderText = Info.Placeholder or '';

            Text = Info.Default or '';
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize;
            TextStrokeTransparency = 0;
            TextXAlignment = Enum.TextXAlignment.Left;

            ZIndex = 7;
            Parent = Container;
        });

        Library:ApplyTextStroke(Box);
        function Textbox:SetValue(Text)
            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength);
            end;

            if Textbox.Numeric then
                if (not tonumber(Text)) and Text:len() > 0 then
                    Text = Textbox.Value
                end
            end

            Textbox.Value = Text;
            Box.Text = Text;

            Library:SafeCallback(Textbox.Callback, Textbox.Value);
            Library:SafeCallback(Textbox.Changed, Textbox.Value);
        end;

        if Textbox.Finished then
            Box.FocusLost:Connect(function(enter)
                if not enter then return end

                Textbox:SetValue(Box.Text);
                Library:AttemptSave();
            end)
        else
            Box:GetPropertyChangedSignal('Text'):Connect(function()
                Textbox:SetValue(Box.Text);
                Library:AttemptSave();
            end);
        end

        local function Update()
            local PADDING = 2
            local reveal = Container.AbsoluteSize.X

            if not Box:IsFocused() or Box.TextBounds.X <= reveal - 2 * PADDING then
                Box.Position = UDim2.new(0, PADDING, 0, 0)
            else
                local cursor = Box.CursorPosition
                if cursor ~= -1 then
                    local subtext = string.sub(Box.Text, 1, cursor-1)
                    local width = Library:GetTextBounds(subtext, Box.Font, Box.TextSize, Vector2.new(math.huge, math.huge))

                    local currentCursorPos = Box.Position.X.Offset + width

                    if currentCursorPos < PADDING then
                        Box.Position = UDim2.fromOffset(PADDING-width, 0)
                    elseif currentCursorPos > reveal - PADDING - 1 then
                        Box.Position = UDim2.fromOffset(reveal-width-PADDING-1, 0)
                    end
                end
            end
        end

        task.spawn(Update)

        Box:GetPropertyChangedSignal('Text'):Connect(Update)
        Box:GetPropertyChangedSignal('CursorPosition'):Connect(Update)
        Box.FocusLost:Connect(function()
            InputFocused = false;
            InputActiveAnim.Target = 0;
        end)
        Box.Focused:Connect(function()
            InputFocused = true;
            InputActiveAnim.Target = 1;
        end)
        UpdateInputVisual();

        Library:AddToRegistry(Box, {
            TextColor3 = 'FontColor';
        });

        function Textbox:OnChanged(Func)
            Textbox.Changed = Func;
            Func(Textbox.Value);
        end;

        Card:AddBlank(8);
        Card:Resize();

        Textbox.TextBoxOuter = TextBoxOuter;
        Textbox.TextBoxInner = TextBoxInner;
        Textbox.InputLabel = InputLabel;
        Textbox.Box = Box;
        Options[Idx] = Textbox;

        return Textbox;
    end;

    function Funcs:AddToggle(Idx, Info)
        assert(Info.Text, 'AddInput: Missing `Text` string.')
        
        local HasKeyField = (Info.Key ~= nil) or (Info.BindKey ~= nil);

        local Toggle = {
            Value = Info.Default or false;
            Type = 'Toggle';

            Callback = Info.Callback or function(Value) end;
            Addons = {},
            Risky = Info.Risky,
            Hovered = false,
            HasKeyField = HasKeyField,
        };
        local Card = self;
        local Container = Card.Container;

        local ToggleOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.fromOffset(16, 16);
            ZIndex = 5;
            Parent = Container;
        });
        ToggleOuter:SetAttribute('PopupRow', 'Toggle');
        local ToggleInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Card;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 6;
            Parent = ToggleOuter;
        });
        Library:AddCorner(ToggleInner, Library.Rounding.Checkbox);
        Library:AddToRegistry(ToggleInner, {
            BackgroundColor3 = 'MainColor';
        });
        local ToggleMark = Library:Create('Frame', {
            Name = 'Mark';
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 7;
            Parent = ToggleInner;
        });
        Library:AddCorner(ToggleMark, Library.Rounding.Checkbox);
        Library:AddToRegistry(ToggleMark, { BackgroundColor3 = 'AccentColor' });
        local ToggleLabel = Library:CreateLabel({
            Position = UDim2.new(1, 8, 0, 0);
            Size = UDim2.new(0, 200, 1, 0);
            TextSize = Library.FontSize;
            Text = Info.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 6;
            Parent = ToggleInner;
        });
        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 8);
            FillDirection = Enum.FillDirection.Horizontal;
            HorizontalAlignment = Enum.HorizontalAlignment.Right;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = ToggleLabel;
        });

        local Badge = Library:Create('Frame', {
            Name = 'BindBadge';
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1 - 82 / 255;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(0, 20);
            Visible = false;
            Active = true;
            ZIndex = 10;
            Parent = ToggleInner;
        });
        Library:AddCorner(Badge, Library.Rounding.Keybind);
        local BadgeStroke = Library:Create('UIStroke', {
            Color = Library.Black;
            Thickness = 1;
            Transparency = 1;
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
            Parent = Badge;
        });
        local BadgeLabel = Library:CreateLabel({
            Position = UDim2.fromOffset(4, 1);
            Size = UDim2.fromOffset(0, 18);
            TextSize = Library.FontSize;
            Text = 'none';
            TextWrapped = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            ZIndex = 11;
            Parent = Badge;
        });
        Library:RemoveFromRegistry(BadgeLabel);

        local ToggleRegion = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(0, 160, 0, 16);
            Position = UDim2.fromOffset(0, 0);
            ZIndex = 9;
            Parent = ToggleOuter;
        });
local BindKey = Info.Key or Info.BindKey;
if BindKey == 'None' or BindKey == 'none' or BindKey == '' then
    BindKey = nil;
end;
        local Bind = Library:CreateBind(Toggle, 'toggle', {
            Key = Info.Key or Info.BindKey;
            Mode = Info.BindMode or Info.Mode;
            Excludes = Info.Excludes;
            Label = Info.Text;
            NoHUD = Info.NoHUD or Info.HideInKeybinds or false;
        });
        Toggle.Bind = Bind;
        if Bind.Mode == 'always' then
            Bind.Active = true;
            Bind.Value = true;
        elseif Bind.Mode == 'toggle' then
            Bind.Active = Toggle.Value and true or false;
            Bind.Value = Bind.Active;
        elseif Bind.Key == nil then
            Bind.Active = false;
            Bind.Value = false;
        end;

        local BadgeHovered = false;
        local CheckAnim, HoverAnim, BadgeHoverAnim, BadgeActiveAnim;
        local UpdateBadge, UpdateVisual;

        UpdateBadge = function()
            if not Badge then
                return;
            end;
            local Listening = Library.ListeningBind == Bind;
            local BadgeText = Listening and '...' or (BindKeyName(Bind.Key) or '');
            local KW, KH = Library:GetTextBounds(BadgeText, Library.Font, Library.FontSize);
            local LabelFull = Library:GetTextBounds(ToggleLabel.Text or Info.Text or '', Library.Font, Library.FontSize);
            local Width = Container.AbsoluteSize.X;
            if Width <= 0 then
                Width = 300;
            end;
            local LabelAvail = math.max(120, Width - 24);
            local DisplayedW = math.min(LabelFull, LabelAvail);
            local BadgeW = KW + 8;
            local BadgeH = KH + 2;
            local BadgeX = 24 + DisplayedW + 4;
            local BadgeY = (16 - BadgeH) / 2;
            local Show = (Bind.Key ~= nil or Listening or (Toggle.HasKeyField and Bind.Key == nil)) and (BadgeX + BadgeW < Width);
            Badge.Position = UDim2.fromOffset(BadgeX, BadgeY);
            Badge.Size = UDim2.fromOffset(BadgeW, BadgeH);
            Badge.Visible = Show;
            BadgeLabel.Text = BadgeText;
            BadgeLabel.Position = UDim2.fromOffset(4, 1);
            BadgeLabel.Size = UDim2.fromOffset(KW, KH);
            local BasePos = ToggleInner.AbsolutePosition;
            local Rect = { X = BasePos.X + BadgeX, Y = BasePos.Y + BadgeY, W = BadgeW, H = BadgeH };
            Bind.BadgeRect = Rect;
            if Listening then
                Library.ListeningBadgeRect = Rect;
            end;

            local OverlayBlocking = Library.ActiveBindOverlay ~= nil;
            BadgeHoverAnim.Target = ((BadgeHovered or Listening) and not OverlayBlocking) and 1 or 0;
            HoverAnim.Target = (Toggle.Hovered and not OverlayBlocking and Library.ActiveKeybind == nil and Library.ListeningBind == nil) and 1 or 0;
            BadgeActiveAnim.Target = Toggle.Value and 1 or 0;

            local Main = Library.MainColor;
            local Accent = Library.AccentColor;
            local Font = Library.FontColor;
            local BadgeHover = BadgeHoverAnim.Value;
            local Active = BadgeActiveAnim.Value;
            local BgBase = ByteColor(Main, 82);
            local Bg = LightenByteColor(BgBase, 1 + BadgeHover * 0.3);
            Badge.BackgroundColor3 = ByteToColor3(Bg);
            Badge.BackgroundTransparency = 1 - Bg.A / 255;
            local Border = MixByteColor({ R = 0, G = 0, B = 0, A = 0 }, ByteColor(Accent, 255), math.max(Active * 0.5, BadgeHover * 0.8));
            Border.A = math.max(Border.A, 30);
            if Listening then
                Border = MixByteColor(Border, ByteColor(Accent, 255), 0.6);
            end;
            BadgeStroke.Color = ByteToColor3(Border);
            BadgeStroke.Transparency = 1 - Border.A / 255;
            local KeyCol = MixByteColor(ByteColor(Accent, 82), ByteColor(Accent, 255), Active);
            KeyCol = MixByteColor(KeyCol, ByteColor(Font, 235), BadgeHover);
            if Listening then
                KeyCol = ByteColor(Accent, 255);
            end;
            BadgeLabel.TextColor3 = ByteToColor3(KeyCol);
            BadgeLabel.TextTransparency = 1 - KeyCol.A / 255;
        end;

        UpdateVisual = function()
            local Check = CheckAnim.Value;
            ToggleMark.BackgroundTransparency = 1 - Library.SmoothStep(0, 1, Check);
            ToggleLabel.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * math.max(Check, HoverAnim.Value);
            UpdateBadge();
        end;

        function Toggle:UpdateVisual()
            if UpdateVisual then
                UpdateVisual();
            end;
        end;

        function Toggle:UpdateBindVisual()
            UpdateBadge();
        end;

        CheckAnim = Library:CreateAnimation(8, Toggle.Value and 1 or 0, function()
            UpdateVisual();
        end);
        HoverAnim = Library:CreateAnimation(10, 0, function()
            UpdateVisual();
        end);
        BadgeHoverAnim = Library:CreateAnimation(12, 0, function()
            UpdateBadge();
        end);
        BadgeActiveAnim = Library:CreateAnimation(8, Toggle.Value and 1 or 0, function()
            UpdateBadge();
        end);

        local function UpdateToggleLabelWidth()
            local Width = Container.AbsoluteSize.X;
            if Width <= 0 then
                Width = 300;
            end;
            local LabelWidth = math.max(120, Width - 24);
            local AddonWidth = 0;
            for _, Child in next, ToggleLabel:GetChildren() do
                if not Child:IsA('UIListLayout') and Child:IsA('GuiObject') then
                    AddonWidth = AddonWidth + (Child.Size.X.Offset or 0) + 8;
                end;
            end;
            ToggleLabel.Size = UDim2.new(0, LabelWidth, 1, 0);
            local RegionWidth = math.max(16, 24 + LabelWidth - AddonWidth);
            ToggleRegion.Size = UDim2.new(0, math.min(Width, RegionWidth), 0, 16);
            UpdateBadge();
        end;
        Container:GetPropertyChangedSignal('AbsoluteSize'):Connect(UpdateToggleLabelWidth);
        task.defer(UpdateToggleLabelWidth);

        ToggleRegion.MouseEnter:Connect(function()
            Toggle.Hovered = true;
            UpdateBadge();
        end);
        ToggleRegion.MouseLeave:Connect(function()
            Toggle.Hovered = false;
            UpdateBadge();
        end);
        Badge.MouseEnter:Connect(function()
            BadgeHovered = true;
            UpdateBadge();
        end);
        Badge.MouseLeave:Connect(function()
            BadgeHovered = false;
            UpdateBadge();
        end);
        Badge.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Library.ConsumedInput or Library.ActiveKeybind or Library.ActiveBindOverlay then
                    return;
                end;
                if Library.ListeningBind == Bind then
                    return;
                end;
                if Library:IsBlockedByPopup(Badge) then
                    return;
                end;
                if Library.ListeningBind then
                    Library:CancelKeybindCapture();
                end;
                Library.ListeningBind = Bind;
                BadgeHovered = true;
                Library.ConsumedInput = true;
                UpdateBadge();
            end;
        end);

        function Toggle:UpdateColors()
            Toggle:UpdateVisual();
        end;

        function Toggle:Display()
            local On = Toggle.Value;
            CheckAnim.Target = On and 1 or 0;
            Toggle:UpdateVisual();
        end;

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func;
            Func(Toggle.Value);
        end;

        function Toggle:SetBind(Options)
            Options = Options or {};
            if Options.Key ~= nil or Options.BindKey ~= nil then
                Library:SetBindKey(Bind, Options.Key ~= nil and Options.Key or Options.BindKey);
            end;
            if Options.Mode ~= nil or Options.BindMode ~= nil then
                Library:SetBindMode(Bind, Options.Mode ~= nil and Options.Mode or Options.BindMode);
            end;
            if Options.Excludes ~= nil then
                Bind.Excludes = Options.Excludes;
            end;
            if Bind.Mode == 'toggle' or Bind.Mode == 'always' then
                Bind.Active = Toggle.Value and true or false;
                Bind.Value = Bind.Active;
            end;
            UpdateBadge();
            return Bind;
        end;

        function Toggle:SetValue(Bool)
            Bool = (not not Bool);
            Toggle.Value = Bool;
            Bind.Value = Bool;
            if Bind.Mode == 'toggle' then
                Bind.Active = Bool;
            end;
            if Bool then
                local Ex = Library:ResolveBind(Bind.Excludes);
                if Ex and (Ex.Value or Ex.Active or (Ex.Owner and Ex.Kind == 'toggle' and Ex.Owner.Value)) then
                    Ex.Active = false;
                    Library:ApplyBindValue(Ex, false);
                end;
            end;
            Toggle:Display();

            for _, Addon in next, Toggle.Addons do
                if Addon.Type == 'KeyPicker' and Addon.SyncToggleState then
                    if Addon.Mode == 'Toggle' then
                        Addon.Toggled = Bool;
                        if Addon.Bind then
                            Addon.Bind.Active = Bool;
                            Addon.Bind.Value = Bool;
                        end;
                    end;
                    if Addon.Update then
                        Addon:Update();
                    end;
                end;
            end;

            Library:SafeCallback(Toggle.Callback, Toggle.Value);
            Library:SafeCallback(Toggle.Changed, Toggle.Value);
            Library:UpdateDependencyBoxes();
        end;

        ToggleRegion.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Library.ConsumedInput or Library.ActiveKeybind or Library.ActiveBindOverlay or Library.ListeningBind then
                    return;
                end;
                if Library:MouseIsOverOpenedFrame(ToggleOuter) then
                    return;
                end;
                Toggle:SetValue(not Toggle.Value);
                Library:AttemptSave();
            elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
                if Library.ConsumedInput or Library.ActiveKeybind or Library.ActiveBindOverlay or Library.ListeningBind then
                    return;
                end;
                if Library:MouseIsOverOpenedFrame(ToggleOuter) then
                    return;
                end;
                local X, Y = InputPosition(Input);
                Library:OpenBindOverlay(Bind, X, Y, ToggleInner);
                Library.ConsumedInput = true;
            end;
        end);
        if Toggle.Risky then
            Library:RemoveFromRegistry(ToggleLabel);
            ToggleLabel.TextColor3 = Library.RiskColor;
            Library:AddToRegistry(ToggleLabel, { TextColor3 = 'RiskColor' });
        end;

        Toggle:Display();
        Card:AddBlank(Info.BlankSize or 8);
        Card:Resize();

        Toggle.TextLabel = ToggleLabel;
        Toggle.Container = Container;
        Toggle.ParentCard = Card;
        Toggle.ToggleInner = ToggleInner;
        Toggle.ToggleMark = ToggleMark;
        Toggle.ToggleOuter = ToggleOuter;
        Toggle.ToggleRegion = ToggleRegion;
        Toggle.Badge = Badge;
        Toggle.BadgeLabel = BadgeLabel;
        Toggle.Default = Info.Default or false;
        setmetatable(Toggle, BaseAddons);

        Toggles[Idx] = Toggle;

        Library:UpdateDependencyBoxes();

        return Toggle;
    end;

    function Funcs:AddSlider(Idx, Info)
        assert(Info.Default, 'AddSlider: Missing default value.');
        assert(Info.Text, 'AddSlider: Missing slider text.');
        assert(Info.Min, 'AddSlider: Missing minimum value.');
        assert(Info.Max, 'AddSlider: Missing maximum value.');
        assert(Info.Rounding, 'AddSlider: Missing rounding value.');
        local Slider = {
            Value = Info.Default;
            Default = Info.Default;
            Min = Info.Min;
            Max = Info.Max;
            Rounding = Info.Rounding;
            MaxSize = 232;
            Type = 'Slider';
            Callback = Info.Callback or function(Value) end;
        };

        local Card = self;
        local Container = Card.Container;

        local SliderOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 31);
            ZIndex = 5;
            Parent = Container;
        });
        local SliderLabel;
        if not Info.Compact then
            SliderLabel = Library:CreateLabel({
                Position = UDim2.new(0, 0, 0, 0);
                Size = UDim2.new(1, -64, 0, 17);
                TextSize = Library.FontSize;
                Text = Info.Text;
                TextColor3 = Library.AccentColor;
                TextTransparency = Library.Transparency.Dim;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 9;
                Parent = SliderOuter;
            });
            Library:RemoveFromRegistry(SliderLabel);
            Library:AddToRegistry(SliderLabel, { TextColor3 = 'AccentColor' });
        end;
        local DisplayLabel = Library:CreateLabel({
            Position = Info.Compact and UDim2.new(0, 0, 0, 0) or UDim2.new(1, -64, 0, 0);
            Size = Info.Compact and UDim2.new(1, 0, 0, 17) or UDim2.new(0, 64, 0, 17);
            TextSize = Library.FontSize;
            TextColor3 = Library.AccentColor;
            TextTransparency = Library.Transparency.Dim;
            Text = 'Infinite';
            TextXAlignment = Enum.TextXAlignment.Right;
            ZIndex = 9;
            Parent = SliderOuter;
        });
        Library:RemoveFromRegistry(DisplayLabel);
        Library:AddToRegistry(DisplayLabel, { TextColor3 = 'AccentColor' });
        local SliderInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Card;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, 21.5);
            Size = UDim2.new(1, 0, 0, 7);
            ClipsDescendants = true;
            ZIndex = 6;
            Parent = SliderOuter;
        });

        Library:AddCorner(SliderInner, 3.5);
        Library:AddToRegistry(SliderInner, {
            BackgroundColor3 = 'MainColor';
        });
        local function syncMaxSize()
            local w = SliderInner.AbsoluteSize.X
            if w > 0 and Slider.MaxSize ~= w then
                Slider.MaxSize = w
                Slider:Display()
            end
        end
        SliderInner:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncMaxSize)
        task.defer(syncMaxSize)
        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 0, 1, 0);
            ZIndex = 7;
            Parent = SliderInner;
        });
        Library:AddCorner(Fill, 3.5);
        Library:AddToRegistry(Fill, {
            BackgroundColor3 = 'AccentColor';
        });

        local SliderHit = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, 19);
            Size = UDim2.new(1, 0, 0, 12);
            ZIndex = 8;
            Parent = SliderOuter;
        });
        local IsSliderHovered = false;
        local IsSliderDragging = false;
        local SliderHoverAnim, SliderValueAnim;
        local function UpdateSliderVisual()
            local Hover = SliderHoverAnim and SliderHoverAnim.Value or 0;
            local Active = IsSliderDragging and 1 or 0;
            if SliderLabel then
                SliderLabel.TextColor3 = Library.AccentColor:Lerp(Library.FontColor, Hover);
                SliderLabel.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover;
            end;
            local ValueHighlight = math.max(Hover * 0.65, Active * 0.85);
            DisplayLabel.TextTransparency = Library.Transparency.Dim + (0 - Library.Transparency.Dim) * ValueHighlight;
            local CurrentValue = SliderValueAnim and SliderValueAnim.Value or Slider.Value;
            local X = math.ceil(Library:MapValue(CurrentValue, Slider.Min, Slider.Max, 0, Slider.MaxSize));
            Fill.Size = UDim2.new(0, math.max(4, X), 1, 0);
            Fill.Visible = true;
        end;
        SliderHoverAnim = Library:CreateAnimation(12, 0, UpdateSliderVisual);
        SliderValueAnim = Library:CreateAnimation(20, Slider.Value, UpdateSliderVisual);
        SliderHit.MouseEnter:Connect(function()
            IsSliderHovered = true;
            SliderHoverAnim.Target = 1;
        end);
        SliderHit.MouseLeave:Connect(function()
            IsSliderHovered = false;
            SliderHoverAnim.Target = (IsSliderHovered or IsSliderDragging) and 1 or 0;
        end);
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, SliderOuter)
        end

        function Slider:UpdateColors()
            UpdateSliderVisual();
        end;

        function Slider:Display()
            local Unit = Info.Unit or Info.Suffix or '';
            local ValueText = tostring(Slider.Value) .. tostring(Unit);
            local DisplayText;
            if type(Info.FormatDisplayValue) == 'function' then
                local Ok, Formatted = pcall(Info.FormatDisplayValue, Slider, Slider.Value);
                if Ok and Formatted ~= nil then
                    DisplayText = tostring(Formatted);
                end;
            end;
            if DisplayText == nil then
                if Info.Compact and Info.Text then
                    DisplayText = tostring(Info.Text) .. ': ' .. ValueText;
                else
                    DisplayText = ValueText;
                end;
            end;
            DisplayLabel.Text = DisplayText;

            if SliderValueAnim then
                SliderValueAnim.Target = Slider.Value;
            end;
            UpdateSliderVisual();
        end;
        function Slider:OnChanged(Func)
            Slider.Changed = Func;
            Func(Slider.Value);
        end;
        local function Round(Value)
            if Slider.Rounding == 0 then
                return math.floor(Value);
            end;

            return tonumber(string.format('%.' .. Slider.Rounding .. 'f', Value))
        end;
        function Slider:GetValueFromXOffset(X)
            return Round(Library:MapValue(X, 0, Slider.MaxSize, Slider.Min, Slider.Max));
        end;
        function Slider:SetValue(Str)
            local Num = tonumber(Str);
            if (not Num) then
                return;
            end;

            Num = math.clamp(Num, Slider.Min, Slider.Max);

            Slider.Value = Num;
            Slider:Display();

            Library:SafeCallback(Slider.Callback, Slider.Value);
            Library:SafeCallback(Slider.Changed, Slider.Value);
        end;
        SliderHit.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(SliderOuter) then
                IsSliderDragging = true;
                SliderHoverAnim.Target = 1;
                UpdateSliderVisual();
                local function UpdateSlider(PosX)
                    local gPos = SliderInner.AbsolutePosition.X

                    local Diff = PosX - gPos
                    local nX = math.clamp(Diff, 0, Slider.MaxSize)

                    local nValue = Slider:GetValueFromXOffset(nX);
                    local OldValue = Slider.Value;

                    Slider.Value = nValue;

                    Slider:Display();

                    if nValue ~= OldValue then
                        Library:SafeCallback(Slider.Callback, Slider.Value);
                        Library:SafeCallback(Slider.Changed, Slider.Value);
                    end;
                end

                UpdateSlider(Input.Position.X)

                local ChangedConn = InputService.InputChanged:Connect(function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        UpdateSlider(Change.Position.X)
                    end
                end)

                local EndedConn
                EndedConn = InputService.InputEnded:Connect(function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        IsSliderDragging = false;
                        SliderHoverAnim.Target = (IsSliderHovered or IsSliderDragging) and 1 or 0;
                        Library:AttemptSave()
                    end
                end)
            end;
        end);

        Slider:Display();
        Card:AddBlank(Info.BlankSize or 8);
        Card:Resize();

        Slider.SliderOuter = SliderOuter;
        Slider.SliderInner = SliderInner;
        Slider.SliderHit = SliderHit;
        Slider.Fill = Fill;
        Slider.DisplayLabel = DisplayLabel;
        Options[Idx] = Slider;

        return Slider;
    end;
    function Funcs:AddDropdown(Idx, Info)
        if Info.SpecialType == 'Player' then
            Info.Values = GetPlayersString();
            Info.AllowNull = true;
        elseif Info.SpecialType == 'Team' then
            Info.Values = GetTeamsString();
            Info.AllowNull = true;
        end;

        assert(Info.Values, 'AddDropdown: Missing dropdown value list.');
        assert(Info.AllowNull or Info.Default, 'AddDropdown: Missing default value. Pass `AllowNull` as true if this was intentional.')

        if (not Info.Text) then
            Info.Compact = true;
        end;

        local Dropdown = {
            Values = Info.Values;
            Value = Info.Multi and {};
            Default = Info.Default;
            Multi = Info.Multi;
            Type = 'Dropdown';
            SpecialType = Info.SpecialType;
            Callback = Info.Callback or function(Value) end;
        };

        local Card = self;
        local Container = Card.Container;

        local RelativeOffset = 0;
        if not Info.Compact then

            local DropdownLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 17);
                TextSize = Library.FontSize;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = Container;
            });
            Card:AddBlank(2);
        end

        for _, Element in next, Container:GetChildren() do
            if not Element:IsA('UIListLayout') then
                RelativeOffset = RelativeOffset + Element.Size.Y.Offset;
            end;
        end;

        local DropdownOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 20);
            ZIndex = 5;
            Parent = Container;
        });
        DropdownOuter:SetAttribute('PopupRow', Info.Compact and 'DropdownCompact' or 'Dropdown');
        local DropdownInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = Library.Transparency.Button;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 6;
            Parent = DropdownOuter;
        });
        Library:AddCorner(DropdownInner, Library.Rounding.Combo);
        Library:AddToRegistry(DropdownInner, {
            BackgroundColor3 = 'MainColor';
        });

        local DropdownArrow = Library:Create('ImageLabel', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundTransparency = 1;
            Position = UDim2.new(1, -21, 0.5, 0);
            Size = UDim2.new(0, 12, 0, 12);
            Image = 'http://www.roblox.com/asset/?id=6282522798';
            ImageColor3 = Library.AccentColor;
            ImageTransparency = Library.Transparency.Dim;
            ZIndex = 8;
            Parent = DropdownInner;
        });
        Library:AddToRegistry(DropdownArrow, { ImageColor3 = 'AccentColor' });
        local ItemList = Library:CreateLabel({
            Position = UDim2.new(0, 8, 0, 0);
            Size = UDim2.new(1, -34, 1, 0);
            TextSize = Library.FontSize;
            Text = '--';
            TextColor3 = Library.AccentColor;
            TextTransparency = Library.Transparency.Dim;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 7;
            Parent = DropdownInner;
        });
        Library:RemoveFromRegistry(ItemList);
        Library:AddToRegistry(ItemList, { TextColor3 = 'AccentColor' });
        local DropdownHovered = false;
        local DropdownHoverAnim;
        local function UpdateDropdownVisual()
            local Hover = DropdownHoverAnim and DropdownHoverAnim.Value or 0;
            DropdownInner.BackgroundTransparency = Library.Transparency.Button + (Library.Transparency.ButtonHover - Library.Transparency.Button) * Hover;
            ItemList.TextColor3 = Library.AccentColor:Lerp(Library.FontColor, Hover);
            ItemList.TextTransparency = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover;
        end;
        DropdownHoverAnim = Library:CreateAnimation(15, 0, UpdateDropdownVisual);
        DropdownOuter.MouseEnter:Connect(function()
            DropdownHovered = true;
            DropdownHoverAnim.Target = (DropdownHovered or Dropdown.IsOpen) and 1 or 0;
        end);
        DropdownOuter.MouseLeave:Connect(function()
            DropdownHovered = false;
            DropdownHoverAnim.Target = (DropdownHovered or Dropdown.IsOpen) and 1 or 0;
        end);
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, DropdownOuter)
        end

        local MAX_DROPDOWN_ITEMS = 11;
        local DROPDOWN_ITEM_H = 22;
        local DROPDOWN_ITEM_GAP = 0;
        local DROPDOWN_PAD = 4;
        local ListOuter = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            ZIndex = 20;
            Visible = false;
            Parent = ScreenGui;
        });
        local function RecalculateListPosition()
            ListOuter.Position = UDim2.fromOffset(DropdownOuter.AbsolutePosition.X, DropdownOuter.AbsolutePosition.Y + DropdownOuter.AbsoluteSize.Y + 4);
        end;

        local function RecalculateListSize(YSize)
            ListOuter.Size = UDim2.fromOffset(DropdownOuter.AbsoluteSize.X, YSize or (MAX_DROPDOWN_ITEMS * (DROPDOWN_ITEM_H + DROPDOWN_ITEM_GAP) - DROPDOWN_ITEM_GAP + DROPDOWN_PAD * 2))
        end;
        RecalculateListPosition();
        RecalculateListSize();

        DropdownOuter:GetPropertyChangedSignal('AbsolutePosition'):Connect(RecalculateListPosition);

        local ListInner = Library:Create('Frame', {
            Active = true;
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = Library.Transparency.Popup;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ClipsDescendants = true;
            ZIndex = 21;
            Parent = ListOuter;
        });
        Library:AddCorner(ListInner, Library.Rounding.Combo);
        Library:AddUIBlur(ListInner);
        Library:AddToRegistry(ListInner, {
            BackgroundColor3 = 'BackgroundColor';
        });
        local ListOpenAnim;
        local DropdownItems = {};
        local function UpdateListOpenAnim(Value)
            Value = Value or ListOpenAnim.Value;
            local Ease = Library:OutCubic(Value);
            local FullH = ListOuter.Size.Y.Offset;
            ListInner.Size = UDim2.new(1, 0, 0, math.max(1, FullH * Ease));
            ListInner.BackgroundTransparency = 1 - (170 / 255) * Ease;
            Library:SetBlurAlpha(ListBlur, Ease);
            if Value <= 0.001 and ListOpenAnim.Target == 0 then
                ListOuter.Visible = false;
            end;
        end;
        ListOpenAnim = Library:CreateAnimation(14, 0, UpdateListOpenAnim);
        Library:CreateTicker(function(_, Delta)
            if not ListOuter.Visible then return end;
            local Value = ListOpenAnim.Value;
            local Ease = Library:OutCubic(Value);
            local Count = #DropdownItems;
            for Index, Item in ipairs(DropdownItems) do
                local Delay = Count > 1 and (0.35 * (Index - 1) / (Count - 1)) or 0;
                local Progress = math.clamp((Value - Delay) / 0.65, 0, 1);
                Item.Progress = math.min(Item.Progress + 18 * Delta, Progress);
                local ItemEase = Library:OutCubic(Item.Progress);
                local ItemAlpha = ItemEase * Ease;
                local Slide = (1 - ItemEase) * 8;
                Item.Update(ItemAlpha, Slide);
            end;
        end);
        local Scrolling = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            CanvasSize = UDim2.new(0, 0, 0, 0);
            Position = UDim2.fromOffset(DROPDOWN_PAD, DROPDOWN_PAD);
            Size = UDim2.new(1, -DROPDOWN_PAD * 2, 1, -DROPDOWN_PAD * 2);
            ZIndex = 21;
            Parent = ListInner;

            TopImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',
            BottomImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',

            ScrollBarThickness = 6,
            ScrollBarImageColor3 = Library.AccentColor,
        });
        Library:AddToRegistry(Scrolling, {
            ScrollBarImageColor3 = 'AccentColor'
        })

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, DROPDOWN_ITEM_GAP);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Scrolling;
        });
        function Dropdown:Display()
            local Values = Dropdown.Values;
            local Str = '';

            if Info.Multi then
                for Idx, Value in next, Values do
                    if Dropdown.Value[Value] then
                        Str = Str .. Value .. ', ';
                    end;
                end;

                Str = Str:sub(1, #Str - 2);
            else
                Str = Dropdown.Value or '';
            end;

            ItemList.Text = (Str == '' and '--' or Str);
        end;
        function Dropdown:GetActiveValues()
            if Info.Multi then
                local T = {};
                for Value, Bool in next, Dropdown.Value do
                    table.insert(T, Value);
                end;

                return T;
            else
                return Dropdown.Value and 1 or 0;
            end;
        end;

        function Dropdown:BuildDropdownList()
            local Values = Dropdown.Values;
            local Buttons = {};

            for _, Element in next, Scrolling:GetChildren() do
                if not Element:IsA('UIListLayout') then
                    Element:Destroy();
                end;
            end;

            DropdownItems = {};
            local Count = 0;

            for Idx, Value in next, Values do
                local Table = {};
                Count = Count + 1;

                local Button = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Size = UDim2.new(1, 0, 0, DROPDOWN_ITEM_H);
                    ZIndex = 23;
                    Active = true,
                    Parent = Scrolling;
                });
                Library:AddCorner(Button, Library.Rounding.Combo);
                local HoverBg = Library:Create('Frame', {
                    BackgroundColor3 = Library.MainColor;
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Position = UDim2.fromOffset(0, 8);
                    Size = UDim2.fromScale(1, 1);
                    ZIndex = 23;
                    Parent = Button;
                });
                Library:AddCorner(HoverBg, Library.Rounding.Combo);
                Library:AddToRegistry(HoverBg, { BackgroundColor3 = 'MainColor' });
                local CheckBox = Library:Create('Frame', {
                    BackgroundColor3 = Library.MainColor;
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Position = UDim2.new(0, 4, 0.5, -6);
                    Size = UDim2.fromOffset(12, 12);
                    ZIndex = 24;
                    Parent = Button;
                });
                Library:AddCorner(CheckBox, Library.Rounding.Checkbox);
                Library:AddToRegistry(CheckBox, { BackgroundColor3 = 'MainColor' });
                local CheckMark = Library:Create('Frame', {
                    BackgroundColor3 = Library.AccentColor;
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Size = UDim2.fromScale(1, 1);
                    ZIndex = 25;
                    Parent = CheckBox;
                });
                Library:AddCorner(CheckMark, Library.Rounding.Checkbox);
                Library:AddToRegistry(CheckMark, { BackgroundColor3 = 'AccentColor' });
                local ButtonLabel = Library:CreateLabel({
                    Active = false;
                    Position = UDim2.new(0, 22, 0, 0);
                    Size = UDim2.new(1, -28, 1, 0);
                    TextSize = Library.FontSize;
                    Text = Value;
                    TextColor3 = Library.FontColor;
                    TextTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    TextTruncate = Enum.TextTruncate.AtEnd;
                    ZIndex = 25;
                    Parent = Button;
                });
                Library:RemoveFromRegistry(ButtonLabel);
                Library:AddToRegistry(ButtonLabel, { TextColor3 = 'FontColor' });

                local Selected;

                if Info.Multi then
                    Selected = Dropdown.Value[Value];
                else
                    Selected = Dropdown.Value == Value;
                end;

                local ItemHoverAnim, ItemSelectAnim;
                local ItemAlpha, ItemSlide = 0, 8;
                local ItemState = { Progress = 0 };
                local function UpdateItemVisual()
                    local Hover = ItemHoverAnim and ItemHoverAnim.Value or 0;
                    local SelectValue = ItemSelectAnim and ItemSelectAnim.Value or 0;
                    local HoverEase = 1 - (1 - Hover) ^ 2;
                    local CheckT = SmoothStep(0, 1, SelectValue);
                    HoverBg.BackgroundTransparency = 1 - (125 / 255) * HoverEase * ItemAlpha;
                    HoverBg.Position = UDim2.fromOffset(0, ItemSlide);
                    CheckBox.Position = UDim2.new(0, 4, 0.5, -6 + ItemSlide);
                    CheckBox.BackgroundTransparency = 1 - (82 / 255) * ItemAlpha;
                    CheckMark.BackgroundTransparency = 1 - CheckT * ItemAlpha;
                    ButtonLabel.Position = UDim2.new(0, 22, 0, ItemSlide);
                    ButtonLabel.TextTransparency = 1 - (235 / 255) * ItemAlpha;
                    local Color = Library.FontColor;
                    if CheckT > 0.5 then
                        Color = Color:Lerp(Library.AccentColor, (CheckT - 0.5) * 0.6);
                    end;
                    Color = Color:Lerp(Library:LightenColor(Library.FontColor, 1.2), HoverEase);
                    ButtonLabel.TextColor3 = Color;
                end;
                ItemState.Update = function(Alpha, Slide)
                    ItemAlpha = Alpha;
                    ItemSlide = Slide;
                    UpdateItemVisual();
                end;
                DropdownItems[Count] = ItemState;
                ItemHoverAnim = Library:CreateAnimation(18, 0, UpdateItemVisual);
                ItemSelectAnim = Library:CreateAnimation(12, 0, UpdateItemVisual);
                function Table:UpdateButton()
                    if Info.Multi then
                        Selected = Dropdown.Value[Value];
                    else
                        Selected = Dropdown.Value == Value;
                    end;
                    ItemHoverAnim.Target = Table.Hovered and 1 or 0;
                    ItemSelectAnim.Target = Selected and 1 or 0;
                    UpdateItemVisual();
                end;
                Button.MouseEnter:Connect(function()
                    Table.Hovered = true;
                    Table:UpdateButton();
                end);
                Button.MouseLeave:Connect(function()
                    Table.Hovered = false;
                    Table:UpdateButton();
                end);
                ButtonLabel.InputBegan:Connect(function(Input)
                    if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
                        local Try = not Selected;

                        if Dropdown:GetActiveValues() == 1 and (not Try) and (not Info.AllowNull) then
                        else
                            if Info.Multi then
                                Selected = Try;

                                if Selected then
                                    Dropdown.Value[Value] = true;
                                else
                                    Dropdown.Value[Value] = nil;
                                end;
                            else
                                Selected = Try;

                                if Selected then
                                    Dropdown.Value = Value;
                                else
                                    Dropdown.Value = nil;
                                end;

                                for _, OtherButton in next, Buttons do
                                    OtherButton:UpdateButton();
                                end;
                            end;

                            Table:UpdateButton();
                            Dropdown:Display();

                            Library:SafeCallback(Dropdown.Callback, Dropdown.Value);
                            Library:SafeCallback(Dropdown.Changed, Dropdown.Value);

                            Library:AttemptSave();
                        end;
                    end;
                end);

                Table:UpdateButton();
                Dropdown:Display();

                Buttons[Button] = Table;
            end;
            Scrolling.CanvasSize = UDim2.fromOffset(0, Count * (DROPDOWN_ITEM_H + DROPDOWN_ITEM_GAP));

            local ListHeight = Count > 0 and math.min(Count * (DROPDOWN_ITEM_H + DROPDOWN_ITEM_GAP) - DROPDOWN_ITEM_GAP + DROPDOWN_PAD * 2, 255) or 0;
            RecalculateListSize(ListHeight);
        end;

        function Dropdown:SetValues(NewValues)
            if NewValues then
                Dropdown.Values = NewValues;
            end;

            Dropdown:BuildDropdownList();
        end;

        function Dropdown:OpenDropdown()
            Dropdown.IsOpen = true;
            if Library:IsInsidePopup(DropdownOuter) then
                Library:RaiseZLayer(ListOuter, 800, 'OverlayZ');
            end;
            ListOuter.Visible = true;
            Library.OpenedFrames[ListOuter] = true;
            DropdownArrow.Rotation = 180;
            ListOpenAnim.Speed = 14;
            ListOpenAnim.Target = 1;
            DropdownHoverAnim.Target = 1;
            UpdateListOpenAnim();
        end;

        function Dropdown:CloseDropdown()
            Dropdown.IsOpen = false;
            Library.OpenedFrames[ListOuter] = nil;
            DropdownArrow.Rotation = 0;
            ListOpenAnim.Speed = 16;
            ListOpenAnim.Target = 0;
            DropdownHoverAnim.Target = DropdownHovered and 1 or 0;
        end;

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func;
            Func(Dropdown.Value);
        end;

        function Dropdown:SetValue(Val)
            if Dropdown.Multi then
                local nTable = {};
                for Value, Bool in next, Val do
                    if table.find(Dropdown.Values, Value) then
                        nTable[Value] = true
                    end;
                end;

                Dropdown.Value = nTable;
            else
                if (not Val) then
                    Dropdown.Value = nil;
                elseif table.find(Dropdown.Values, Val) then
                    Dropdown.Value = Val;
                end;
            end;

            Dropdown:BuildDropdownList();

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value);
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value);
        end;

        DropdownOuter.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(DropdownOuter) then
                if Dropdown.IsOpen then
                    Dropdown:CloseDropdown();
                else
                    Dropdown:OpenDropdown();
                end;
            end;
        end);
        InputService.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
                if not Dropdown.IsOpen then return end;
                local AbsPos, AbsSize = ListOuter.AbsolutePosition, ListOuter.AbsoluteSize;

                if Mouse.X < AbsPos.X or Mouse.X > AbsPos.X + AbsSize.X
                    or Mouse.Y < (AbsPos.Y - 20 - 1) or Mouse.Y > AbsPos.Y + AbsSize.Y then

                    Dropdown:CloseDropdown();
                end;
            end;
        end);
        Dropdown:BuildDropdownList();
        Dropdown:Display();

        local Defaults = {}

        if type(Info.Default) == 'string' then
            local Idx = table.find(Dropdown.Values, Info.Default)
            if Idx then
                table.insert(Defaults, Idx)
            end
        elseif type(Info.Default) == 'table' then
            for _, Value in next, Info.Default do
                local Idx = table.find(Dropdown.Values, Value)
                if Idx then
                    table.insert(Defaults, Idx)
                end
            end
        elseif type(Info.Default) == 'number' and Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default)
        end

        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index];
                end

                if (not Info.Multi) then break end
            end

            Dropdown:BuildDropdownList();
            Dropdown:Display();
        end

        Card:AddBlank(Info.BlankSize or 8);
        Card:Resize();

        Dropdown.DropdownOuter = DropdownOuter;
        Dropdown.DropdownInner = DropdownInner;
        Dropdown.DropdownArrow = DropdownArrow;
        Dropdown.ItemList = ItemList;
        Dropdown.ListOuter = ListOuter;
        Dropdown.ListInner = ListInner;
        Dropdown.Scrolling = Scrolling;
        Options[Idx] = Dropdown;

        return Dropdown;
    end;
    function Funcs:AddDependencyBox()
        local Depbox = {
            Dependencies = {};
        };

        local Card = self;
        local Container = Card.Container;

        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 0);
            Visible = false;
            Parent = Container;
        });
        local Frame = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 1, 0);
            Visible = true;
            Parent = Holder;
        });
        local Layout = Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Frame;
        });
        function Depbox:Resize()
            Holder.Size = UDim2.new(1, 0, 0, Layout.AbsoluteContentSize.Y);
            Card:Resize();
        end;

        Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            Depbox:Resize();
        end);
        Holder:GetPropertyChangedSignal('Visible'):Connect(function()
            Depbox:Resize();
        end);
        function Depbox:Update()
            for _, Dependency in next, Depbox.Dependencies do
                local Elem = Dependency[1];
                local Value = Dependency[2];

                if Elem.Type == 'Toggle' and Elem.Value ~= Value then
                    Holder.Visible = false;
                    Depbox:Resize();
                    return;
                end;
            end;

            Holder.Visible = true;
            Depbox:Resize();
        end;

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in next, Dependencies do
                assert(type(Dependency) == 'table', 'SetupDependencies: Dependency is not of type `table`.');
                assert(Dependency[1], 'SetupDependencies: Dependency is missing element argument.');
                assert(Dependency[2] ~= nil, 'SetupDependencies: Dependency is missing value argument.');
            end;

            Depbox.Dependencies = Dependencies;
            Depbox:Update();
        end;

        Depbox.Container = Frame;

        setmetatable(Depbox, BaseCard);

        table.insert(Library.DependencyBoxes, Depbox);

        return Depbox;
    end;

    BaseCard.__index = Funcs;
    BaseCard.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;
do
    Library.NotificationArea = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 10, 0, 10);
        Size = UDim2.new(1, -20, 1, -10);
        ClipsDescendants = false;
        ZIndex = 100;
        Parent = ScreenGui;
    });
    Library.NotifLayout = Library:Create('UIListLayout', {
        Padding = UDim.new(0, 4);
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = Library.NotificationArea;
    });
    local function Library_UpdateNotifAlignment()
        local cfg = Library.NotifyConfig
        local area = Library.NotificationArea
        local layout = Library.NotifLayout
        local align = cfg.Alignment or 'Left'
        local marginX = cfg.PositionX ~= nil and cfg.PositionX or 10
        local marginY = cfg.PositionY ~= nil and cfg.PositionY or 10

        if align == 'Right' then
            area.AnchorPoint = Vector2.new(1, 0)
            area.Position = UDim2.new(1, -marginX, 0, marginY)
            area.Size = UDim2.new(0, 320, 1, -marginY)
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        elseif align == 'Center' then
            area.AnchorPoint = Vector2.new(0.5, 0)
            area.Position = UDim2.new(0.5, marginX, 0, marginY)
            area.Size = UDim2.new(0, 320, 1, -marginY)
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        else
            area.AnchorPoint = Vector2.new(0, 0)
            area.Position = UDim2.new(0, marginX, 0, marginY)
            area.Size = UDim2.new(0, 320, 1, -marginY)
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
        end
    end
    Library.UpdateNotifAlignment = Library_UpdateNotifAlignment
    function Library:SetNotifyConfig(Options)
        if type(Options) ~= 'table' then return end
        for Key, Value in pairs(Options) do
            if Key == 'Alignment' or Key == 'BarSide' or Key == 'PositionX' or Key == 'PositionY'
                or Key == 'Transparency' or Key == 'HighlightText' or Key == 'HighlightColor' then
                Library.NotifyConfig[Key] = Value
            end
        end
        Library_UpdateNotifAlignment()
        if type(Library.SetNotifyTransparency) == 'function' then
            Library:SetNotifyTransparency(Library.NotifyConfig.Transparency or 0)
        end
    end
    Library_UpdateNotifAlignment()

    if not Library.LogoAsset and Library.ResolveLogo then
        pcall(function()
            Library:ResolveLogo();
        end);
    end;

    local WatermarkOuter = Library:Create('Frame', {
        Name = 'Watermark';
        AnchorPoint = Vector2.new(1, 0);
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = 1 - 175 / 255;
        BorderSizePixel = 0;
        Position = UDim2.new(1, -10, 0, 10);
        Size = UDim2.fromOffset(0, 24);
        Visible = false;
        ZIndex = 200;
        Parent = ScreenGui;
    });
    Library:AddCorner(WatermarkOuter, 8);

    local function NewWatermarkPill()
        local Pill = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1 - 82 / 255;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(2, 2);
            Size = UDim2.fromOffset(0, 20);
            ZIndex = 202;
            Parent = WatermarkOuter;
        });
        Library:AddCorner(Pill, 6);
        return Pill;
    end;

    local function NewWatermarkLabel(Parent, Text)
        local Label = Library:CreateLabel({
            Position = UDim2.fromOffset(8, 0);
            Size = UDim2.fromOffset(0, 20);
            TextSize = Library.FontSize;
            Text = Text or '';
            TextWrapped = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            ZIndex = 203;
            Parent = Parent;
        });
        Library:RemoveFromRegistry(Label);
        return Label;
    end;

    local LogoPill = NewWatermarkPill();
    LogoPill.ZIndex = 202;
    local LogoNameLabel = NewWatermarkLabel(LogoPill, 'velocity.cat');
    local WatermarkLogoImage, WatermarkLogoFallback;
    local function RebuildWatermarkLogo()
        if WatermarkLogoImage then
            WatermarkLogoImage:Destroy();
            WatermarkLogoImage = nil;
        end;
        if WatermarkLogoFallback then
            WatermarkLogoFallback:Destroy();
            WatermarkLogoFallback = nil;
        end;
        local LogoW, LogoH = Library:GetWatermarkLogoSize();
        local LogoY = math.floor((20 - LogoH) * 0.5 + 0.5);
        if Library.LogoAsset then
            local LogoProps = {
                Name = 'WatermarkLogo';
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = 1;
                Image = Library.LogoAsset;
                ImageColor3 = Library.MainColor;
                ImageTransparency = 0;
                ScaleType = Enum.ScaleType.Fit;
                Position = UDim2.fromOffset(7, LogoY);
                Size = UDim2.fromOffset(LogoW, LogoH);
                ZIndex = 204;
                Parent = LogoPill;
            };
            if Library.LogoAssetNeedsCrop then
                LogoProps.ImageRectOffset = Library.LogoCropOffset;
                LogoProps.ImageRectSize = Library.LogoCropSize;
            end;
            WatermarkLogoImage = Library:Create('ImageLabel', LogoProps);
        else
            WatermarkLogoFallback = Library:CreateLabel({
                Name = 'WatermarkLogoFallback';
                Position = UDim2.fromOffset(7, LogoY);
                Size = UDim2.fromOffset(LogoW, LogoH);
                Text = 'A';
                Font = Library.FontBold;
                TextSize = math.clamp(math.floor(LogoH + 1), 10, 13);
                TextColor3 = Library.MainColor;
                TextXAlignment = Enum.TextXAlignment.Center;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 204;
                Parent = LogoPill;
            });
            Library:RemoveFromRegistry(WatermarkLogoFallback);
        end;
    end;
    RebuildWatermarkLogo();
    Library.RefreshWatermarkLogo = RebuildWatermarkLogo;

    local UserPill = NewWatermarkPill();
    local UserLabel = NewWatermarkLabel(UserPill, 'developer');
    local MapPill = NewWatermarkPill();
    local MapLabel = NewWatermarkLabel(MapPill, '');
    local PingPill = NewWatermarkPill();
    local PingValueLabel = NewWatermarkLabel(PingPill, '0');
    local PingUnitLabel = NewWatermarkLabel(PingPill, ' ms');
    local VelocityPill = NewWatermarkPill();
    local VelocityValueLabel = NewWatermarkLabel(VelocityPill, '0');
    local VelocityUnitLabel = NewWatermarkLabel(VelocityPill, ' u/s');
    local FpsPill = NewWatermarkPill();
    local FpsValueLabel = NewWatermarkLabel(FpsPill, '60');
    local FpsUnitLabel = NewWatermarkLabel(FpsPill, ' fps');
    local TickPill = NewWatermarkPill();
    local TickValueLabel = NewWatermarkLabel(TickPill, '0');
    local TickUnitLabel = NewWatermarkLabel(TickPill, ' tick');
    local TimePill = NewWatermarkPill();
    local TimeLabel = NewWatermarkLabel(TimePill, '00:00');
    local CustomPill = NewWatermarkPill();
    local CustomLabel = NewWatermarkLabel(CustomPill, '');

    Library.Watermark = WatermarkOuter;
    Library.WatermarkText = CustomLabel;

    local StatsService = nil;
    pcall(function()
        StatsService = game:GetService('Stats');
    end);

    local SmoothedWatermarkW = 0;
    local SmoothedFps = 0;
    local SmoothedVelocity = 0;

    local function WatermarkHidePill(Pill)
        Pill.Visible = false;
    end;

    local function WatermarkStylePill(Pill, Width, OffsetX)
        Pill.Visible = true;
        Pill.Position = UDim2.fromOffset(OffsetX, 2);
        Pill.Size = UDim2.fromOffset(Width, 20);
        Pill.BackgroundColor3 = Library.MainColor;
        Pill.BackgroundTransparency = 1 - 82 / 255;
    end;

    Library:CreateTicker(function(_, Delta)
        Delta = Delta or 0;
        local Opts = Library.WatermarkOptions;
        if not Opts then
            return;
        end;
        if not Opts.Enabled then
            WatermarkOuter.Visible = false;
            return;
        end;
        local Main = Library.MainColor;
        local Back = Library.BackgroundColor;
        local Accent = Library.AccentColor;
        local Font = Library.FontColor;
        local FontSize = Library.FontSize;

        local function Measure(Text)
            return Library:MeasureHudText(Text, FontSize, false);
        end;

        local TimeText = os.date('%H:%M');
        local FrameRate = (Delta > 0) and (1 / Delta) or (SmoothedFps > 0 and SmoothedFps or 60);
        if SmoothedFps == 0 then
            SmoothedFps = FrameRate;
        end;
        SmoothedFps = SmoothedFps + (FrameRate - SmoothedFps) * math.min(2 * Delta, 1);
        local FpsText = string.format('%.0f', SmoothedFps);

        local PingValue = 0;
        if StatsService and StatsService.Network then
            local OkItem, Item = pcall(function()
                return StatsService.Network.ServerStatsItem['Data Ping'];
            end);
            if OkItem and Item then
                local OkVal, Val = pcall(function()
                    return Item:GetValue();
                end);
                if OkVal and type(Val) == 'number' then
                    PingValue = math.floor(Val + 0.5);
                end;
            end;
        end;
        local PingText = string.format('%d', math.clamp(PingValue, 0, 9999));

        local HasVelocity = false;
        local VelocityText = '0';
        if Opts.ShowVelocity then
            local Character = LocalPlayer and LocalPlayer.Character;
            local RootPart = Character and Character:FindFirstChild('HumanoidRootPart');
            local Humanoid = Character and Character:FindFirstChildOfClass('Humanoid');
            local Alive = RootPart ~= nil
                and (Humanoid == nil or (Humanoid.Health or 0) > 0);
            if Alive then
                local Vec = RootPart.AssemblyLinearVelocity or RootPart.Velocity;
                local Speed = 0;
                if Vec and type(Vec.X) == 'number' and type(Vec.Z) == 'number' then
                    Speed = math.sqrt(Vec.X * Vec.X + Vec.Z * Vec.Z);
                end;
                SmoothedVelocity = SmoothedVelocity + (Speed - SmoothedVelocity) * math.min(8 * Delta, 1);
                VelocityText = string.format('%.0f', SmoothedVelocity);
                HasVelocity = true;
            else
                SmoothedVelocity = 0;
            end;
        else
            SmoothedVelocity = 0;
        end;

        local MapText = Library.WatermarkMap;
        if MapText == nil then
            MapText = game.PlaceId ~= nil and tostring(game.PlaceId) or nil;
        elseif MapText == false or MapText == true then
            MapText = nil;
        else
            MapText = tostring(MapText);
        end;
        if MapText == '' then
            MapText = nil;
        end;
        local HasMap = Opts.ShowMap and MapText ~= nil;

        local BrandText = tostring(Library.WatermarkName or 'velocity.cat');
        local NameW = Measure(BrandText);
        local LogoW, LogoH = Library:GetWatermarkLogoSize();
        local LogoPillW = 7 + LogoW + 7 + NameW + 8;
        local UserText = tostring(Library.WatermarkUser or 'developer');
        local UserW = Measure(UserText);
        local MapW = HasMap and Measure(MapText) or 0;
        local PingVW, PingUW = Measure(PingText), Measure(' ms');
        local VelVW, VelUW = Measure(VelocityText), Measure(' u/s');
        local FpsVW, FpsUW = Measure(FpsText), Measure(' fps');
        local TickValText, TickText = '0', ' tick';
        local TickVW, TickUW = 0, 0;
        local HasTick = false;
        local TimeW = Measure(TimeText);
        local CustomText = tostring(Opts.CustomText or '');
        local CustomW = Measure(CustomText);

        local TargetW = 2 + LogoPillW + 2;
        if Opts.Custom then
            TargetW = TargetW + CustomW + 16 + 2;
        else
            if Opts.ShowUser then
                TargetW = TargetW + UserW + 16 + 2;
            end;
            if HasMap then
                TargetW = TargetW + MapW + 16 + 2;
            end;
            if Opts.ShowPing then
                TargetW = TargetW + PingVW + PingUW + 16 + 2;
            end;
            if HasVelocity then
                TargetW = TargetW + VelVW + VelUW + 16 + 2;
            end;
            if Opts.ShowFps then
                TargetW = TargetW + FpsVW + FpsUW + 16 + 2;
            end;
            if HasTick then
                TargetW = TargetW + TickVW + TickUW + 16 + 2;
            end;
            if Opts.ShowTime then
                TargetW = TargetW + TimeW + 16 + 2;
            end;
        end;
        if SmoothedWatermarkW == 0 then
            SmoothedWatermarkW = TargetW;
        end;
        SmoothedWatermarkW = SmoothedWatermarkW + (TargetW - SmoothedWatermarkW) * math.min(8 * Delta, 1);

        WatermarkOuter.Visible = true;
        WatermarkOuter.BackgroundColor3 = Back;
        WatermarkOuter.BackgroundTransparency = 1 - 175 / 255;
        WatermarkOuter.Size = UDim2.fromOffset(SmoothedWatermarkW, 24);

        local Cx = 2;
        LogoPill.Visible = true;
        LogoPill.Position = UDim2.fromOffset(Cx, 2);
        LogoPill.Size = UDim2.fromOffset(LogoPillW, 20);
        LogoPill.BackgroundColor3 = Accent;
        LogoPill.BackgroundTransparency = 0;
        local LogoY = math.floor((20 - LogoH) * 0.5 + 0.5);
        if WatermarkLogoImage then
            WatermarkLogoImage.Position = UDim2.fromOffset(7, LogoY);
            WatermarkLogoImage.Size = UDim2.fromOffset(LogoW, LogoH);
            WatermarkLogoImage.ImageColor3 = Main;
        end;
        if WatermarkLogoFallback then
            WatermarkLogoFallback.Position = UDim2.fromOffset(7, LogoY);
            WatermarkLogoFallback.Size = UDim2.fromOffset(LogoW, LogoH);
            WatermarkLogoFallback.TextSize = math.clamp(math.floor(LogoH + 1), 10, 13);
            WatermarkLogoFallback.TextColor3 = Main;
        end;
        LogoNameLabel.Text = BrandText;
        LogoNameLabel.Position = UDim2.fromOffset(14 + LogoW, 0);
        LogoNameLabel.Size = UDim2.fromOffset(NameW, 20);
        LogoNameLabel.TextColor3 = Main;
        LogoNameLabel.TextTransparency = 0;
        Cx = Cx + LogoPillW + 2;

        local function DrawTextPill(Pill, Label, Text, TextW)
            WatermarkStylePill(Pill, TextW + 16, Cx);
            Label.Text = Text;
            Label.Position = UDim2.fromOffset(8, 0);
            Label.Size = UDim2.fromOffset(TextW, 20);
            Label.TextColor3 = Accent;
            Label.TextTransparency = 0;
            Cx = Cx + TextW + 16 + 2;
        end;

        local function DrawSplitPill(Pill, ValueLabel, UnitLabel, ValueText, UnitText, VW, UW)
            WatermarkStylePill(Pill, VW + UW + 16, Cx);
            ValueLabel.Text = ValueText;
            ValueLabel.Position = UDim2.fromOffset(8, 0);
            ValueLabel.Size = UDim2.fromOffset(VW, 20);
            ValueLabel.TextColor3 = Accent;
            ValueLabel.TextTransparency = 0;
            UnitLabel.Text = UnitText;
            UnitLabel.Position = UDim2.fromOffset(8 + VW, 0);
            UnitLabel.Size = UDim2.fromOffset(UW, 20);
            UnitLabel.TextColor3 = Accent;
            UnitLabel.TextTransparency = 1 - 82 / 255;
            Cx = Cx + VW + UW + 16 + 2;
        end;

        UserPill.Visible = false;
        MapPill.Visible = false;
        PingPill.Visible = false;
        VelocityPill.Visible = false;
        FpsPill.Visible = false;
        TickPill.Visible = false;
        TimePill.Visible = false;
        CustomPill.Visible = false;

        if Opts.Custom then
            DrawTextPill(CustomPill, CustomLabel, CustomText, CustomW);
        else
            if Opts.ShowUser then
                DrawTextPill(UserPill, UserLabel, UserText, UserW);
            end;
            if HasMap then
                DrawTextPill(MapPill, MapLabel, MapText, MapW);
            end;
            if Opts.ShowPing then
                DrawSplitPill(PingPill, PingValueLabel, PingUnitLabel, PingText, ' ms', PingVW, PingUW);
            end;
            if HasVelocity then
                DrawSplitPill(VelocityPill, VelocityValueLabel, VelocityUnitLabel, VelocityText, ' u/s', VelVW, VelUW);
            end;
            if Opts.ShowFps then
                DrawSplitPill(FpsPill, FpsValueLabel, FpsUnitLabel, FpsText, ' fps', FpsVW, FpsUW);
            end;
            if HasTick then
                DrawSplitPill(TickPill, TickValueLabel, TickUnitLabel, TickValText, TickText, TickVW, TickUW);
            end;
            if Opts.ShowTime then
                DrawTextPill(TimePill, TimeLabel, TimeText, TimeW);
            end;
        end;
    end);

    local KeybindOuter = Library:Create('Frame', {
        Name = 'Keybinds';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(10, 0);
        Size = UDim2.fromOffset(0, 0);
        Visible = false;
        ZIndex = 100;
        Parent = ScreenGui;
    });
    Library.KeybindFrame = KeybindOuter;
    Library.KeybindContainer = KeybindOuter;

    local Header = Library:Create('Frame', {
        Name = 'Header';
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = 1 - 175 / 255;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, 0);
        Size = UDim2.fromOffset(0, 24);
        ZIndex = 101;
        Parent = KeybindOuter;
    });
    Library:AddCorner(Header, 8);
    local IconBox = Library:Create('Frame', {
        Name = 'Icon';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(2, 2);
        Size = UDim2.fromOffset(20, 20);
        ZIndex = 102;
        Parent = Header;
    });
    Library:AddCorner(IconBox, 6);
    local IconHost = Library:Create('Frame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(4, 5);
        Size = UDim2.fromOffset(12, 12);
        ZIndex = 103;
        Parent = IconBox;
    });
    local IconDots = {};
    local IconDotLayout = {
        { 0, 1 }, { 3.3, 1 }, { 6.6, 1 }, { 9.9, 1 };
        { 0, 4.3 }, { 3.3, 4.3 }, { 6.6, 4.3 }, { 9.9, 4.3 };
        { 0, 7.6 }, { 3.3, 7.6 }, { 6.6, 7.6, 5.4 };
    };
    for _, Layout in ipairs(IconDotLayout) do
        local Dot = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 0;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(Layout[1], Layout[2]);
            Size = UDim2.fromOffset(Layout[3] or 2.1, 2.1);
            ZIndex = 103;
            Parent = IconHost;
        });
        Library:AddCorner(Dot, 1);
        table.insert(IconDots, Dot);
    end;
    local HeaderPill = Library:Create('Frame', {
        Name = 'HeaderPill';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = 1 - 82 / 255;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(24, 2);
        Size = UDim2.fromOffset(0, 20);
        ZIndex = 102;
        Parent = Header;
    });
    Library:AddCorner(HeaderPill, 6);
    local HeaderLabel = Library:CreateLabel({
        Position = UDim2.fromOffset(32, 0);
        Size = UDim2.fromOffset(0, 24);
        TextSize = Library.FontSize;
        Text = 'keybinds';
        TextWrapped = false;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        ZIndex = 103;
        Parent = Header;
    });
    Library:RemoveFromRegistry(HeaderLabel);

    local KeybindRowStates = {};
    Library.KeybindRows = KeybindRowStates;

    local function GetKeybindRowState(Bind)
        local State = KeybindRowStates[Bind.Id];
        if State then
            return State;
        end;
        local Row = Library:Create('Frame', {
            Name = 'Row_' .. tostring(Bind.Id);
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(0, 21);
            Visible = false;
            ZIndex = 104;
            Parent = KeybindOuter;
        });
        Library:AddCorner(Row, 8);
        local NamePill = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(2, 2);
            Size = UDim2.fromOffset(0, 17);
            ZIndex = 105;
            Parent = Row;
        });
        Library:AddCorner(NamePill, 6);
        local ValuePill = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(0, 2);
            Size = UDim2.fromOffset(0, 17);
            Visible = false;
            ZIndex = 105;
            Parent = Row;
        });
        Library:AddCorner(ValuePill, 6);
        local NameLabel = Library:CreateLabel({
            Position = UDim2.fromOffset(10, 0);
            Size = UDim2.fromOffset(0, 22);
            TextSize = Library.FontSize;
            Text = '';
            TextWrapped = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            ZIndex = 106;
            Parent = Row;
        });
        Library:RemoveFromRegistry(NameLabel);
        local ValueLabel = Library:CreateLabel({
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.fromOffset(0, 22);
            TextSize = Library.FontSize;
            Text = '';
            TextWrapped = false;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            Visible = false;
            ZIndex = 106;
            Parent = Row;
        });
        Library:RemoveFromRegistry(ValueLabel);
        State = {
            Bind = Bind;
            Row = Row;
            NamePill = NamePill;
            NameLabel = NameLabel;
            ValuePill = ValuePill;
            ValueLabel = ValueLabel;
            Alpha = NewTween();
            Offset = NewSpring(0);
            Seen = false;
        };
        KeybindRowStates[Bind.Id] = State;
        return State;
    end;

    local KeybindContainerFade = NewTween();
    local KeybindBaseY = NewSpring(0);

    Library:CreateTicker(function(_, Delta)
        Delta = Delta or 0;
        local Registry = Library.BindRegistry;
        local Entries = {};
        if Library.ShowToggleFrameInKeybinds ~= false then
            local KeybindMode = Library.KeybindMode or 'Active';
            for Index = 1, #Registry do
    local Bind = Registry[Index];
            local Show = not Bind.NoHUD
            if Show then
                local HasKey = Bind.Key ~= nil and Bind.Key ~= 'None'
                Show = HasKey and (KeybindMode == 'All' or Bind.Active == true)
            end;
    if Show then
                    local Name = Bind.Label;
                    if Name == nil and Bind.Owner and Bind.Owner.TextLabel then
                        Name = Bind.Owner.TextLabel.Text;
                    end;
                    if Name ~= nil and tostring(Name) ~= '' then
                        table.insert(Entries, Bind);
                        if #Entries >= 32 then
                            break;
                        end;
                    end;
                end;
            end;
        end;

        local DesiredAlpha = #Entries > 0 and 1 or 0;
        if KeybindContainerFade.Target ~= DesiredAlpha then
            FadeStart(KeybindContainerFade, DesiredAlpha, 0.2);
        end;
        TweenStep(KeybindContainerFade, Delta);
        if not TweenVisible(KeybindContainerFade) then
            KeybindOuter.Visible = false;
            return;
        end;
        local MasterAlpha = math.clamp(KeybindContainerFade.Value, 0, 1) * (1 - math.clamp(Library.KeybindTransparency or 0, 0, 1));
        if MasterAlpha <= 0.001 then
            KeybindOuter.Visible = false;
            return;
        end;

        local ScreenH = 1080;
        local Camera = workspace.CurrentCamera;
        if Camera and Camera.ViewportSize and type(Camera.ViewportSize.Y) == 'number' and Camera.ViewportSize.Y > 0 then
            ScreenH = Camera.ViewportSize.Y;
        end;
        local TotalH = 24 + 3 + (#Entries * (21 + 3));
        local TargetBaseY = ScreenH * 0.5 - TotalH * 0.5;
        KeybindBaseY.Target = TargetBaseY;
        SpringStep(KeybindBaseY, Delta);

        local Main = Library.MainColor;
        local Back = Library.BackgroundColor;
        local Accent = Library.AccentColor;
        local FontSize = Library.FontSize;
        local function Measure(Text)
            return Library:MeasureHudText(Text, FontSize, false);
        end;

        KeybindOuter.Visible = true;
        KeybindOuter.Position = UDim2.fromOffset(10, KeybindBaseY.Value);

        local HeaderTW = Measure('keybinds');
        local HeaderW = 2 + 20 + 2 + HeaderTW + 16 + 2;
        Header.Position = UDim2.fromOffset(0, 0);
        Header.Size = UDim2.fromOffset(HeaderW, 24);
        Header.BackgroundColor3 = Back;
        Header.BackgroundTransparency = 1 - (175 / 255) * MasterAlpha;
        IconBox.BackgroundColor3 = Accent;
        IconBox.BackgroundTransparency = 1 - MasterAlpha;
        for _, Dot in ipairs(IconDots) do
            Dot.BackgroundColor3 = Main;
            Dot.BackgroundTransparency = 1 - MasterAlpha;
        end;
        HeaderPill.Position = UDim2.fromOffset(24, 2);
        HeaderPill.Size = UDim2.fromOffset(HeaderTW + 16, 20);
        HeaderPill.BackgroundColor3 = Main;
        HeaderPill.BackgroundTransparency = 1 - (82 / 255) * MasterAlpha;
        HeaderLabel.Position = UDim2.fromOffset(32, 0);
        HeaderLabel.Size = UDim2.fromOffset(HeaderTW, 24);
        HeaderLabel.TextColor3 = Accent;
        HeaderLabel.TextTransparency = 1 - MasterAlpha;

        for _, State in pairs(KeybindRowStates) do
            State.Seen = false;
        end;

        local CurrentOffsetY = 24 + 3;
        for Index = 1, #Entries do
            local Bind = Entries[Index];
            local State = GetKeybindRowState(Bind);
            State.Bind = Bind;
            if (not State.Seen) and State.Alpha.Value <= 0.01 then
                SpringSnap(State.Offset, CurrentOffsetY);
            end;
            State.Seen = true;
            if State.Alpha.Target ~= 1 then
                FadeStart(State.Alpha, 1, 0.2);
            end;
            State.Offset.Target = CurrentOffsetY;
            TweenStep(State.Alpha, Delta);
            SpringStep(State.Offset, Delta);
            local RowAlpha = math.clamp(State.Alpha.Value, 0, 1) * MasterAlpha;
            local Name = tostring(Bind.Label or '');
            local HasValue = Bind.ValueText ~= nil and tostring(Bind.ValueText) ~= '';
            local ValueText = HasValue and tostring(Bind.ValueText) or '';
            local NameW = Measure(Name);
            local ValueW = HasValue and Measure(ValueText) or 0;
            local NamePillW = NameW + 16;
            local ValuePillW = ValueW + 16;
            local RowW = 2 + NamePillW + 2;
            if HasValue then
                RowW = RowW + ValuePillW + 2;
            end;
            local Row = State.Row;
            Row.Visible = RowAlpha > 0.001;
            Row.Position = UDim2.fromOffset(0, State.Offset.Value);
            Row.Size = UDim2.fromOffset(RowW, 21);
            Row.BackgroundColor3 = Back;
            Row.BackgroundTransparency = 1 - (175 / 255) * RowAlpha;
            State.NamePill.Visible = true;
            State.NamePill.Position = UDim2.fromOffset(2, 2);
            State.NamePill.Size = UDim2.fromOffset(NamePillW, 17);
            State.NamePill.BackgroundColor3 = Main;
            State.NamePill.BackgroundTransparency = 1 - (82 / 255) * RowAlpha;
            State.NameLabel.Visible = true;
            State.NameLabel.Text = Name;
            State.NameLabel.Position = UDim2.fromOffset(10, 0);
            State.NameLabel.Size = UDim2.fromOffset(NameW, 22);
            State.NameLabel.TextColor3 = Accent;
            local NameAlpha = (HasValue or Bind.Mode ~= 'toggle') and 255 or 82;
            State.NameLabel.TextTransparency = 1 - (NameAlpha / 255) * RowAlpha;
            if HasValue then
                local ValueX = 2 + NamePillW + 2;
                State.ValuePill.Visible = true;
                State.ValuePill.Position = UDim2.fromOffset(ValueX, 2);
                State.ValuePill.Size = UDim2.fromOffset(ValuePillW, 17);
                State.ValuePill.BackgroundColor3 = Accent;
                State.ValuePill.BackgroundTransparency = 1 - RowAlpha;
                State.ValueLabel.Visible = true;
                State.ValueLabel.Text = ValueText;
                State.ValueLabel.Position = UDim2.fromOffset(ValueX + 8, 0);
                State.ValueLabel.Size = UDim2.fromOffset(ValueW, 22);
                State.ValueLabel.TextColor3 = Main;
                State.ValueLabel.TextTransparency = 1 - RowAlpha;
            else
                State.ValuePill.Visible = false;
                State.ValueLabel.Visible = false;
            end;
            CurrentOffsetY = CurrentOffsetY + 21 + 3;
        end;

        for Id, State in pairs(KeybindRowStates) do
            if not State.Seen then
                if State.Alpha.Target ~= 0 then
                    FadeStart(State.Alpha, 0, 0.15);
                end;
                TweenStep(State.Alpha, Delta);
                SpringStep(State.Offset, Delta);
                if State.Alpha.Value <= 0.001 then
                    State.Row:Destroy();
                    KeybindRowStates[Id] = nil;
                else
                    local RowAlpha = math.clamp(State.Alpha.Value, 0, 1) * MasterAlpha;
                    local Bind = State.Bind;
                    local Name = tostring(Bind and Bind.Label or '');
                    local NameW = Measure(Name);
                    local RowW = 2 + (NameW + 16) + 2;
                    local Row = State.Row;
                    Row.Visible = RowAlpha > 0.001;
                    Row.Position = UDim2.fromOffset(0, State.Offset.Value);
                    Row.Size = UDim2.fromOffset(RowW, 21);
                    Row.BackgroundColor3 = Back;
                    Row.BackgroundTransparency = 1 - (175 / 255) * RowAlpha;
                    State.NamePill.Visible = false;
                    State.NameLabel.Visible = false;
                    State.ValuePill.Visible = false;
                    State.ValueLabel.Visible = false;
                end;
            end;
        end;
    end);
end;

function Library:SetKeybindMode(Mode)
    assert(Mode == 'All' or Mode == 'Active' or Mode == 'Toggled',
        "SetKeybindMode: Mode must be 'All', 'Active', or 'Toggled'");
    Library.KeybindMode = Mode;
    Library:RefreshKeybinds();
end;

function Library:RefreshKeybinds()
    for _, KeyPicker in ipairs(Library.KeyPickerList) do
        if not KeyPicker.NoUI and KeyPicker.Update then
            pcall(KeyPicker.Update, KeyPicker);
        end;
    end;
end;

function Library:SetWatermarkVisibility(Bool)
    Library.WatermarkOptions.Enabled = not not Bool;
    if Library.Watermark then
        Library.Watermark.Visible = Bool and true or false;
    end;
end;

function Library:SetWatermarkOptions(Options)
    if type(Options) ~= 'table' then
        return;
    end;
    local Canonical = {
        Enabled = 'Enabled';
        ShowFps = 'ShowFps';
        ShowPing = 'ShowPing';
        ShowTime = 'ShowTime';
        ShowUser = 'ShowUser';
        ShowMap = 'ShowMap';
        ShowTick = 'ShowTick';
        ShowVelocity = 'ShowVelocity';
        Custom = 'Custom';
        CustomText = 'CustomText';
    };
    local Alias = {
        enabled = 'Enabled';
        showfps = 'ShowFps';
        showping = 'ShowPing';
        showtime = 'ShowTime';
        showuser = 'ShowUser';
        showmap = 'ShowMap';
        showtick = 'ShowTick';
        showvelocity = 'ShowVelocity';
        custom = 'Custom';
        customtext = 'CustomText';
    };
    for Key, Value in pairs(Options) do
        if Key == 'User' then
            Library.WatermarkUser = Value;
        elseif Key == 'Name' then
            Library.WatermarkName = Value;
        elseif Key == 'Map' then
            Library.WatermarkMap = Value;
        else
            local KeyName = tostring(Key);
            local Target = Canonical[KeyName] or Alias[KeyName:lower()];
            if Target then
                Library.WatermarkOptions[Target] = Value;
            end;
        end;
    end;
end;

function Library:SetWatermark(Text)
    if Text == nil or Text == '' then
        Library.WatermarkOptions.Custom = false;
        Library.WatermarkOptions.CustomText = '';
        return;
    end;
    local Value = tostring(Text);
    Library.WatermarkOptions.Custom = true;
    Library.WatermarkOptions.CustomText = Value;
    Library.WatermarkOptions.Enabled = true;
    if Library.WatermarkText then
        Library.WatermarkText.Text = Value;
    end;
end;

function Library:Notify(Text, Time)
    local cfg = Library.NotifyConfig or {}
    local align = cfg.Alignment or 'Left'
    local PlainText = tostring(Text or '')
    local HighlightTerms = cfg.HighlightText
    if type(HighlightTerms) == 'string' then HighlightTerms = { HighlightTerms } end

    local Main = Library.MainColor or Color3.fromRGB(17, 17, 17)
    local Back = Library.BackgroundColor or Color3.fromRGB(31, 31, 35)
    local Accent = Library.AccentColor or Color3.fromRGB(173, 192, 255)
    local HighlightColor = cfg.HighlightColor or Accent

    local function EscapeRichText(Value)
        return tostring(Value)
            :gsub('&', '&amp;')
            :gsub('<', '&lt;')
            :gsub('>', '&gt;')
            :gsub('"', '&quot;')
            :gsub("'", '&apos;')
    end

    local function ColorHex(Color)
        return string.format(
            '#%02X%02X%02X',
            math.clamp(math.floor(Color.R * 255 + 0.5), 0, 255),
            math.clamp(math.floor(Color.G * 255 + 0.5), 0, 255),
            math.clamp(math.floor(Color.B * 255 + 0.5), 0, 255)
        )
    end

    local function BuildHighlightedText(Value)
        local currentAccent = Library.AccentColor or Accent
        local baseDimColor = currentAccent:Lerp(Main, 0.35)
        local hiColor = cfg.HighlightColor or currentAccent
        local baseDimHex = ColorHex(baseDimColor)
        local hiHex = ColorHex(hiColor)

        if type(HighlightTerms) ~= 'table' then
            return '<font color="' .. hiHex .. '">' .. EscapeRichText(Value) .. '</font>'
        end
        local Terms = {}
        for _, Term in ipairs(HighlightTerms) do
            if type(Term) == 'string' and Term ~= '' then table.insert(Terms, Term) end
        end
        table.sort(Terms, function(A, B) return #A > #B end)
        if #Terms == 0 then
            return '<font color="' .. hiHex .. '">' .. EscapeRichText(Value) .. '</font>'
        end
        local Result, Cursor = {}, 1
        while Cursor <= #Value do
            local BestStart, BestTerm
            local LowerValue = string.lower(Value)
            for _, Term in ipairs(Terms) do
                local Found = string.find(LowerValue, string.lower(Term), Cursor, true)
                if Found and (not BestStart or Found < BestStart or (Found == BestStart and #Term > #BestTerm)) then
                    BestStart, BestTerm = Found, Term
                end
            end
            if not BestStart then
                Result[#Result + 1] = '<font color="' .. baseDimHex .. '">' .. EscapeRichText(Value:sub(Cursor)) .. '</font>'
                break
            end
            if BestStart > Cursor then
                Result[#Result + 1] = '<font color="' .. baseDimHex .. '">' .. EscapeRichText(Value:sub(Cursor, BestStart - 1)) .. '</font>'
            end
            Result[#Result + 1] = '<font color="' .. hiHex .. '">'
                .. EscapeRichText(Value:sub(BestStart, BestStart + #BestTerm - 1))
                .. '</font>'
            Cursor = BestStart + #BestTerm
        end
        return table.concat(Result)
    end

    local XSize, YSize = Library:GetTextBounds(PlainText, Library.FontMedium, Library.FontSize)
    local barHeight = math.max(24, YSize + 8)
    local pad = 2
    local badgeWidth = barHeight - pad * 2
    local textPadX = 8
    local textWidth = XSize + textPadX * 2
    local totalWidth = pad + badgeWidth + pad + textWidth + pad

    local anchorX = (align == 'Center') and 0.5 or ((align == 'Right') and 1 or 0)
    local offscreenOffset = (align == 'Right') and (totalWidth + 32) or -(totalWidth + 32)

    local userTransp = math.clamp(cfg.Transparency or 0, 0, 0.95)
    local outerBgTransp = math.clamp(math.max(userTransp, 1 - 175 / 255), 0, 0.95)
    local pillBgTransp = math.clamp(math.max(userTransp, 1 - 82 / 255), 0, 0.95)
    local badgeBgTransp = math.clamp(userTransp, 0, 0.95)

    Library.NotificationOrder = (Library.NotificationOrder or 0) - 1
    local NotifySlot = Library:Create('Frame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        LayoutOrder = Library.NotificationOrder;
        Size = UDim2.new(1, 0, 0, barHeight);
        ClipsDescendants = false;
        ZIndex = 100;
        Parent = Library.NotificationArea;
    })

    local NotifyOuter = Library:Create('Frame', {
        BackgroundColor3 = Back;
        BackgroundTransparency = 1;
        AnchorPoint = Vector2.new(anchorX, 0);
        BorderSizePixel = 0;
        Position = UDim2.new(anchorX, offscreenOffset, 0, 0);
        Size = UDim2.fromOffset(totalWidth, barHeight);
        ZIndex = 101;
        Parent = NotifySlot;
    })
    Library:AddCorner(NotifyOuter, 8)
    Library:AddToRegistry(NotifyOuter, { BackgroundColor3 = 'BackgroundColor' })

    local IconBadge = Library:Create('Frame', {
        BackgroundColor3 = Accent;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(pad, pad);
        Size = UDim2.fromOffset(badgeWidth, badgeWidth);
        ZIndex = 102;
        Parent = NotifyOuter;
    })
    Library:AddCorner(IconBadge, 6)
    Library:AddToRegistry(IconBadge, { BackgroundColor3 = 'AccentColor' })

    local circleDiameter = math.max(10, math.floor(badgeWidth * 0.58))
    local circleOffset = math.floor((badgeWidth - circleDiameter) * 0.5)
    local ProfileRing = Library:Create('Frame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        ClipsDescendants = true;
        Position = UDim2.fromOffset(circleOffset, circleOffset);
        Size = UDim2.fromOffset(circleDiameter, circleDiameter);
        ZIndex = 103;
        Parent = IconBadge;
    })
    Library:AddCorner(ProfileRing, circleDiameter)

    local ProfileRingStroke = Library:Create('UIStroke', {
        Color = Main;
        Transparency = 1;
        Thickness = 1.15;
        Parent = ProfileRing;
    })
    Library:AddToRegistry(ProfileRingStroke, { Color = 'MainColor' })

    local headSize = math.max(3, math.floor(circleDiameter * 0.34))
    local headX = math.floor((circleDiameter - headSize) * 0.5)
    local headY = math.max(1, math.floor(circleDiameter * 0.22))
    local ProfileHead = Library:Create('Frame', {
        BackgroundColor3 = Main;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(headX, headY);
        Size = UDim2.fromOffset(headSize, headSize);
        ZIndex = 104;
        Parent = ProfileRing;
    })
    Library:AddCorner(ProfileHead, headSize)
    Library:AddToRegistry(ProfileHead, { BackgroundColor3 = 'MainColor' })

    local shoulderW = math.max(5, math.floor(circleDiameter * 0.68))
    local shoulderH = math.max(4, math.floor(circleDiameter * 0.42))
    local shoulderX = math.floor((circleDiameter - shoulderW) * 0.5)
    local shoulderY = headY + headSize
    local ProfileShoulders = Library:Create('Frame', {
        BackgroundColor3 = Main;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(shoulderX, shoulderY);
        Size = UDim2.fromOffset(shoulderW, shoulderH);
        ZIndex = 104;
        Parent = ProfileRing;
    })
    Library:AddCorner(ProfileShoulders, math.floor(shoulderW * 0.5))
    Library:AddToRegistry(ProfileShoulders, { BackgroundColor3 = 'MainColor' })

    local TextPill = Library:Create('Frame', {
        BackgroundColor3 = Main;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(pad + badgeWidth + pad, pad);
        Size = UDim2.fromOffset(textWidth, badgeWidth);
        ZIndex = 102;
        Parent = NotifyOuter;
    })
    Library:AddCorner(TextPill, 6)
    Library:AddToRegistry(TextPill, { BackgroundColor3 = 'MainColor' })

    local NotifyLabel = Library:CreateLabel({
        Position = UDim2.fromOffset(textPadX, 0);
        Size = UDim2.new(1, -textPadX * 2, 1, 0);
        Text = BuildHighlightedText(PlainText);
        RichText = true;
        Font = Library.FontMedium;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextSize = Library.FontSize;
        TextColor3 = Accent;
        TextTransparency = 1;
        ZIndex = 103;
        Parent = TextPill;
    })
    Library:RemoveFromRegistry(NotifyLabel)

    TweenService:Create(
        NotifyOuter,
        TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        { Position = UDim2.new(anchorX, 0, 0, 0) }
    ):Play()
    TweenService:Create(NotifyOuter, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = outerBgTransp }):Play()
    TweenService:Create(IconBadge, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = badgeBgTransp }):Play()
    TweenService:Create(TextPill, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = pillBgTransp }):Play()
    TweenService:Create(ProfileRingStroke, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 0 }):Play()
    TweenService:Create(ProfileHead, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
    TweenService:Create(ProfileShoulders, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
    TweenService:Create(NotifyLabel, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()

    task.delay(Time or 5, function()
        if not NotifySlot or not NotifySlot.Parent then return end
        local fadeInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        TweenService:Create(NotifyOuter, fadeInfo, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(IconBadge, fadeInfo, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(TextPill, fadeInfo, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(ProfileRingStroke, fadeInfo, { Transparency = 1 }):Play()
        TweenService:Create(ProfileHead, fadeInfo, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(ProfileShoulders, fadeInfo, { BackgroundTransparency = 1 }):Play()
        local fadeLabel = TweenService:Create(NotifyLabel, fadeInfo, { TextTransparency = 1 })
        fadeLabel:Play()

        fadeLabel.Completed:Once(function()
            if NotifySlot and NotifySlot.Parent then
                NotifySlot:Destroy()
            end
        end)
    end)
end

function Library:CreateWindow(...)

    Library:ResolveLogo();
    if Library.ThemePresets[Library.ThemePresetIndex] then
        Library:ApplyThemePreset(Library.ThemePresetIndex, true);
    end;

    local Arguments = { ... }
    local Config = { AnchorPoint = Vector2.zero }

    if type(...) == 'table' then
        Config = ...;
    else
        Config.Title = Arguments[1]
        Config.AutoShow = Arguments[2] or false;
    end

    if type(Config.Title) ~= 'string' then Config.Title = 'No title' end
    if Config.NotifySide ~= nil then Library.NotifyConfig.BarSide = Config.NotifySide end
    if type(Config.NotifyConfig) == 'table' then
        Library:SetNotifyConfig(Config.NotifyConfig)
    elseif Config.NotifySide ~= nil then
        Library:SetNotifyConfig({ BarSide = Config.NotifySide })
    end
    if type(Config.TabPadding) ~= 'number' then Config.TabPadding = 0 end
    if type(Config.MenuFadeTime) ~= 'number' then Config.MenuFadeTime = 0.2 end
if Config.Subtitle ~= nil and type(Config.Subtitle) ~= 'string' then Config.Subtitle = nil end

    if typeof(Config.Size) ~= 'UDim2' then Config.Size = UDim2.fromOffset(700, 450) end
    if typeof(Config.Position) ~= 'UDim2' then Config.Position = UDim2.fromOffset(175, 50) end

    if InputService.TouchEnabled then
        local vp = workspace.CurrentCamera.ViewportSize
        local maxWidth = math.min(Config.Size.X.Offset, vp.X - 20)

        local maxHeight = math.min(Config.Size.Y.Offset, vp.Y - 60)
        Config.Size = UDim2.fromOffset(maxWidth, maxHeight)
    end

    if Config.Center then
        Config.AnchorPoint = Vector2.new(0.5, 0.5)
        Config.Position = UDim2.fromScale(0.5, 0.5)
    end

    if Config.WireframeDrag ~= nil then
        Library.WireframeDrag = Config.WireframeDrag
    end

    if type(Config.BlurFolder) == 'string' and Config.BlurFolder ~= '' then
        Library.BlurImageFolder = Config.BlurFolder;
    end;
    if type(Config.BlurTransparency) == 'number' then
        Library.BlurImageTransparency = Config.BlurTransparency;
    end;
    if Config.Blur == false then
        Library.BlurImageEnabled = false;
    end;

    local Window = {
        Title = Config.Title;
        Tabs = {};
        ActiveTab = nil;
        ActiveSection = nil;
    };

    local Outer = Library:Create('Frame', {
        AnchorPoint = Config.AnchorPoint,
        BackgroundTransparency = 1,
        BorderSizePixel = 0;
        Position = Config.Position,
        Size = Config.Size,
        Visible = false;
        ZIndex = 1;
        Parent = ScreenGui;
    });

    Library:MakeDraggable(Outer, function(Input)
        local Size = Outer.AbsoluteSize;
        local RelX = Input.Position.X - Outer.AbsolutePosition.X;
        local RelY = Input.Position.Y - Outer.AbsolutePosition.Y;
        if RelY <= 8 or RelX <= 8 or RelX >= Size.X - 8 or RelY >= Size.Y - 8 then
            return true;
        end;
        if RelX >= 50 and RelX <= 58 then
            return true;
        end;
        if RelY >= 43 and RelY <= 51 then
            return true;
        end;
        if RelY <= 43 and RelX > Size.X - 51 and RelX <= Size.X - 43 then
            return true;
        end;
        if RelX < 50 and RelY < 43 then
            return true;
        end;
        return false;
    end, true);

    if Config.Resizable then
        Library:MakeResizable(Outer, Config.MinSize, Config.MaxSize)
    end

    local Inner = Library:Create('Frame', {
        Name = "Inner",
        BackgroundColor3 = Library.BackgroundColor;
        BackgroundTransparency = Library.Transparency.Window;
        BorderColor3 = Library.OutlineColor;
        BorderMode = Enum.BorderMode.Inset;
        AnchorPoint = Vector2.new(0.5, 0.5);
        Position = UDim2.fromScale(0.5, 0.5);
        Size = UDim2.fromScale(1, 1);
        ClipsDescendants = true;
        ZIndex = 1;
        Parent = Outer;
    });
    Library:AddCorner(Inner, Library.Rounding.Window);
    Library:AddUIBlur(Inner);
    Library:AddToRegistry(Inner, {
        BackgroundColor3 = 'BackgroundColor';
        BorderColor3 = 'OutlineColor';
    });

    local WindowBlur = Library:AddBlurImage(Inner, Library.Rounding.Window, 1);

    local Body = Library:Create('Frame', {
        Name = 'Body';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, 0);
        Size = UDim2.fromOffset(Outer.AbsoluteSize.X, Outer.AbsoluteSize.Y);
        ZIndex = 1;
        Parent = Inner;
    });

    local RevealAnim;
    local function SyncWindowReveal()
        local Abs = Outer.AbsoluteSize;
        local W, H = Abs.X, Abs.Y;
        if W <= 0 or H <= 0 then
            W, H = Config.Size.X.Offset, Config.Size.Y.Offset;
            if W <= 0 or H <= 0 then W, H = 700, 450; end;
        end;
        local R = Library:OutCubic(RevealAnim and RevealAnim.Value or 0);
        local SizeX = math.max(1, W * R);
        local SizeY = math.max(1, H * R);
        Inner.Size = UDim2.fromOffset(SizeX, SizeY);
        Body.Size = UDim2.fromOffset(W, H);
        Body.Position = UDim2.fromOffset(math.floor((SizeX - W) * 0.5), math.floor((SizeY - H) * 0.5));
        Inner.BackgroundTransparency = 1 - (175 / 255) * R;
        Library:SetBlurAlpha(WindowBlur, R);
        Outer:SetAttribute('Reveal', R);
    end;
    RevealAnim = Library:CreateAnimation(14, 0, function()
        if RevealAnim.Value <= 0.001 and RevealAnim.Target == 0 then
            Outer.Visible = false;
        end;
        SyncWindowReveal();
    end);
    Outer:GetPropertyChangedSignal('Size'):Connect(SyncWindowReveal);
    SyncWindowReveal();

    local Sidebar = Library:Create('Frame', {
        Name = 'Sidebar';
        BackgroundTransparency = 1;
        Position = UDim2.fromOffset(8, 8);
        Size = UDim2.new(0, 42, 1, -16);
        ZIndex = 2;
        Parent = Body;
    });

    local LogoCard = Library:Create('Frame', {
        Name = 'Logo';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        Size = UDim2.fromOffset(42, 35);
        ZIndex = 2;
        Parent = Sidebar;
    });
    Library:AddCorner(LogoCard, Library.Rounding.Card);
    Library:AddToRegistry(LogoCard, { BackgroundColor3 = 'MainColor' });

    local LogoPill = Library:Create('Frame', {
        Name = 'LogoPill';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(4, 4);
        Size = UDim2.fromOffset(34, 27);
        ZIndex = 3;
        Parent = LogoCard;
    });
    Library:AddCorner(LogoPill, Library.Rounding.Button);
    Library:AddToRegistry(LogoPill, { BackgroundColor3 = 'AccentColor' });

    local LogoImage;
    local LogoSize = Library.CustomLogoSize;
    if not (LogoSize and type(LogoSize.X) == 'number' and type(LogoSize.Y) == 'number' and LogoSize.X > 0 and LogoSize.Y > 0) then
        LogoSize = Vector2.new(24, 18);
    end;
    local LogoAspect = Library:GetCustomLogoAspect() or (17 / 14);
    if Library.LogoAsset then

        local LogoProps = {
            Name = 'LogoImage';
            BackgroundColor3 = Library.MainColor;
            BackgroundTransparency = 1;
            Image = Library.LogoAsset;
            ImageColor3 = Library.MainColor;
            ImageTransparency = 0;
            ScaleType = Enum.ScaleType.Fit;
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(LogoSize.X, LogoSize.Y);
            ZIndex = 4;
            Parent = LogoPill;
        };
        if Library.LogoAssetNeedsCrop then
            LogoProps.ImageRectOffset = Library.LogoCropOffset;
            LogoProps.ImageRectSize = Library.LogoCropSize;
        end;
        LogoImage = Library:Create('ImageLabel', LogoProps);
        Library:AddToRegistry(LogoImage, { ImageColor3 = 'MainColor' });

        Library:Create('UIAspectRatioConstraint', {
        AspectRatio = LogoAspect,
        AspectType = Enum.AspectType.FitWithinMaxSize,
        DominantAxis = Enum.DominantAxis.Width,
        Parent = LogoImage,
    });
    else

        LogoImage = Library:CreateLabel({
            Name = 'LogoFallback';
            Size = UDim2.fromScale(1, 1);
            Text = 'A';
            Font = Library.FontBold;
            TextSize = Library.FontSize + 2;
            TextColor3 = Library.MainColor;
            TextXAlignment = Enum.TextXAlignment.Center;
            TextYAlignment = Enum.TextYAlignment.Center;
            ZIndex = 4;
            Parent = LogoPill;
        });
        Library:AddToRegistry(LogoImage, { TextColor3 = 'MainColor' });
    end;
    Window.LogoPill = LogoPill;
    if Library.LogoAsset then
        Window.LogoImage = LogoImage;
        Window.LogoFallback = nil;
    else
        Window.LogoImage = nil;
        Window.LogoFallback = LogoImage;
    end;

    local TabArea = Library:Create('ScrollingFrame', {
        Name = 'TabArea';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, 43);
        Size = UDim2.new(0, 42, 1, -43);
        CanvasSize = UDim2.new(0, 0, 0, 0);
        ScrollingDirection = Enum.ScrollingDirection.Y;
        ScrollBarThickness = 0;
        BottomImage = '';
        TopImage = '';
        ZIndex = 2;
        Parent = Sidebar;
    });
    Library:AddCorner(TabArea, Library.Rounding.Card);
    Library:AddToRegistry(TabArea, { BackgroundColor3 = 'MainColor' });
    Library:Create('UIPadding', {
        PaddingTop = UDim.new(0, 4);
        Parent = TabArea;
    });
    local TabListLayout = Library:Create('UIListLayout', {
        Padding = UDim.new(0, 4);
        FillDirection = Enum.FillDirection.Vertical;
        HorizontalAlignment = Enum.HorizontalAlignment.Center;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = TabArea;
    });
    TabListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        TabArea.CanvasSize = UDim2.fromOffset(0, TabListLayout.AbsoluteContentSize.Y + 8);
    end);

    local SwatchCount = 0;
    for _ in next, Library.ThemePresets do SwatchCount = SwatchCount + 1; end;
    local SwatchDotD = 6;
    local SwatchDotGap = 3;
    local SwatchBlockH = SwatchCount * SwatchDotD + (SwatchCount - 1) * SwatchDotGap;
    local SwatchArea = Library:Create('Frame', {
        Name = 'ThemeSwatches';
        BackgroundTransparency = 1;
        AnchorPoint = Vector2.new(0.5, 1);

        Position = UDim2.new(0.5, 0, 1, -49);
        Size = UDim2.fromOffset(12, SwatchBlockH);
        ZIndex = 5;
        Parent = Sidebar;
    });
    Library:Create('UIListLayout', {
        Padding = UDim.new(0, SwatchDotGap);
        FillDirection = Enum.FillDirection.Vertical;
        HorizontalAlignment = Enum.HorizontalAlignment.Center;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = SwatchArea;
    });

    for Idx, Preset in next, Library.ThemePresets do
        local SwatchButton = Library:Create('Frame', {
            Name = 'Swatch' .. Idx;
            BackgroundTransparency = 1;
            Size = UDim2.fromOffset(12, SwatchDotD);
            LayoutOrder = Idx;
            ZIndex = 5;
            Parent = SwatchArea;
        });

        local SwatchRing = Library:Create('Frame', {
            BackgroundColor3 = Preset.Accent;
            BackgroundTransparency = 1 - 200 / 255;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(0.5, 0.5);
            Position = UDim2.fromScale(0.5, 0.5);
            Size = UDim2.fromOffset(9, 9);
            ZIndex = 5;
            Parent = SwatchButton;
        });
        Library:AddCorner(SwatchRing, 999);
        local SwatchDot = Library:Create('Frame', {
            BackgroundColor3 = Preset.Accent;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(0.5, 0.5);
            Position = UDim2.fromScale(0.5, 0.5);
            Size = UDim2.fromOffset(SwatchDotD, SwatchDotD);
            ZIndex = 6;
            Parent = SwatchButton;
        });
        Library:AddCorner(SwatchDot, 999);
        local SwatchAnim = Library:CreateAnimation(14, 0, function(Value)

            local DotSize = SwatchDotD + 1.5 * Value;
            local RingSize = 9 + 1.5 * Value;
            SwatchDot.Size = UDim2.fromOffset(DotSize, DotSize);
            SwatchRing.Size = UDim2.fromOffset(RingSize, RingSize);
        end);
        Library.ThemeSwatches[Idx] = { Ring = SwatchRing, Dot = SwatchDot, Button = SwatchButton, Preset = Preset, Anim = SwatchAnim, Hovered = false };
        SwatchButton.MouseEnter:Connect(function()
            Library.ThemeSwatches[Idx].Hovered = true;
            Library:RefreshThemeSwatches();
        end);
        SwatchButton.MouseLeave:Connect(function()
            Library.ThemeSwatches[Idx].Hovered = false;
            Library:RefreshThemeSwatches();
        end);
        SwatchButton.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(SwatchButton) then
                Library:ApplyThemePreset(Idx);
            end
        end);
    end
    Library:RefreshThemeSwatches();

    local Avatar = Library:Create('Frame', {
        Name = 'Avatar';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0.5, 1);
        Position = UDim2.new(0.5, 0, 1, -4);
        Size = UDim2.fromOffset(35, 35);
        ClipsDescendants = true;
        ZIndex = 5;
        Parent = Sidebar;
    });
    Library:AddCorner(Avatar, 7);
    Library:AddToRegistry(Avatar, { BackgroundColor3 = 'MainColor' });
    local AvatarImage = Library:Create('ImageLabel', {
        Name = 'Portrait';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Size = UDim2.fromScale(1, 1);
        Position = UDim2.fromOffset(0, 0);
        Image = '';
        ImageTransparency = 0;
        ScaleType = Enum.ScaleType.Crop;
        Visible = false;
        ZIndex = 6;
        Parent = Avatar;
    });
    local AvatarLabel = Library:CreateLabel({
        Name = 'Initial';
        Size = UDim2.fromScale(1, 1);
        Text = (LocalPlayer and tostring(LocalPlayer.Name):sub(1, 1):upper()) or 'U';
        Font = Library.FontBold;
        TextSize = Library.FontSize;
        TextXAlignment = Enum.TextXAlignment.Center;
        TextYAlignment = Enum.TextYAlignment.Center;
        ZIndex = 7;
        Parent = Avatar;
    });
    local function SetAvatarImage(Image)
        if type(Image) == 'string' and #Image > 0 then
            AvatarImage.Image = Image;
            AvatarImage.Visible = true;
            AvatarLabel.Visible = false;
            return true;
        end;
        return false;
    end;
    local function LoadPortrait()
        if not (LocalPlayer and LocalPlayer.UserId) then
            return false;
        end;
        local Ok, Content = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150);
        end);
        if Ok and SetAvatarImage(Content) then
            return true;
        end;
        return false;
    end;
    task.spawn(function()
        local ok, DisplayName = pcall(function()
            return LocalPlayer.DisplayName
        end)
        if ok and type(DisplayName) == 'string' and #DisplayName > 0 then
            AvatarLabel.Text = DisplayName:sub(1, 1):upper()
        end
        LoadPortrait();
    end)

    local SectionBar = Library:Create('Frame', {
        Name = 'SectionTabsBar';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 58, 0, 8);
        Size = UDim2.new(1, -109, 0, 35);
        ZIndex = 2;
        Parent = Body;
    });
    Library:AddCorner(SectionBar, Library.Rounding.Card);
    Library:AddToRegistry(SectionBar, { BackgroundColor3 = 'MainColor' });
    Library:Create('UIPadding', {
        PaddingLeft = UDim.new(0, 4);
        PaddingRight = UDim.new(0, 4);
        PaddingTop = UDim.new(0, 4);
        PaddingBottom = UDim.new(0, 4);
        Parent = SectionBar;
    });
    local SectionPill = Library:Create('Frame', {
        Name = 'ActivePill';
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 1, 0);
        Visible = false;
        ZIndex = 3;
        Parent = SectionBar;
    });
    Library:AddCorner(SectionPill, Library.Rounding.Button);
    Library:AddToRegistry(SectionPill, { BackgroundColor3 = 'AccentColor' });

    local TopUtil = Library:Create('Frame', {
        Name = 'TopUtil';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = Library.Transparency.Card;
        BorderSizePixel = 0;
        Position = UDim2.new(1, -43, 0, 8);
        Size = UDim2.fromOffset(35, 35);
        ZIndex = 2;
        Parent = Body;
    });
    Library:AddCorner(TopUtil, Library.Rounding.Card);
    Library:AddToRegistry(TopUtil, { BackgroundColor3 = 'MainColor' });
    local SearchButton = Library:Create('Frame', {
        Name = 'SearchButton';
        BackgroundColor3 = Library.MainColor;
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(4, 4);
        Size = UDim2.fromOffset(27, 27);
        ZIndex = 3;
        Parent = TopUtil;
    });
    Library:AddCorner(SearchButton, Library.Rounding.Button);
    Library:AddToRegistry(SearchButton, { BackgroundColor3 = 'MainColor' });

    local SearchRing = Library:Create('Frame', {
        Name = 'SearchRing';
        BackgroundTransparency = 1;
        Position = UDim2.fromOffset(8, 8);
        Size = UDim2.fromOffset(8, 8);
        ZIndex = 4;
        Parent = SearchButton;
    });
    Library:AddCorner(SearchRing, 999);
    local SearchRingStroke = Library:AddStroke(SearchRing, 'FontColor', 1 - 82 / 255, 1.5);
    local SearchHandle = Library:Create('Frame', {
        Name = 'SearchHandle';
        BackgroundColor3 = Library.FontColor;
        BackgroundTransparency = 1 - 82 / 255;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0.5, 0.5);
        Position = UDim2.fromOffset(17, 17);
        Size = UDim2.fromOffset(1.5, 4.5);
        Rotation = -45;
        ZIndex = 4;
        Parent = SearchButton;
    });
    Library:AddCorner(SearchHandle, 999);
    Library:AddToRegistry(SearchHandle, { BackgroundColor3 = 'FontColor' });
    local SearchHoverAnim;
    local function UpdateSearchVisual()
        local Hover = SearchHoverAnim.Value;
        SearchButton.BackgroundTransparency = 1 - (120 / 255) * Hover;
        local IconAlpha = Library.Transparency.Dim + (Library.Transparency.Text - Library.Transparency.Dim) * Hover;
        SearchHandle.BackgroundTransparency = IconAlpha;
        if SearchRingStroke then SearchRingStroke.Transparency = IconAlpha; end;
    end;
    SearchHoverAnim = Library:CreateAnimation(14, 0, UpdateSearchVisual);
    SearchButton.MouseEnter:Connect(function()
        SearchHoverAnim.Target = 1;
    end);
    SearchButton.MouseLeave:Connect(function()
        SearchHoverAnim.Target = 0;
    end);
    UpdateSearchVisual();

    local MainSectionOuter = Library:Create('Frame', {
        Name = 'Content';
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 58, 0, 51);
        Size = UDim2.new(1, -66, 1, -59);
        ZIndex = 2;
        Parent = Body;
    });
    local TabContainer = Library:Create('Frame', {
        Name = 'TabContainer';
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 1, 0);
        ZIndex = 2;
        Parent = MainSectionOuter;
    });

    local ActiveSectionCount = 0;
    local SectionPillPlaced = false;
    local function UpdateSectionPillLayout(Value)
        local Count = ActiveSectionCount;
        if Count <= 0 then return end;
        local Index = math.clamp(Value - 1, 0, Count - 1);
        SectionPill.Position = UDim2.new(Index / Count, 0, 0, 0);
        SectionPill.Size = UDim2.new(1 / Count, 0, 1, 0);
    end;
    local SectionPillAnim = Library:CreateAnimation(18, 1, function(Value)
        UpdateSectionPillLayout(Value);
    end);
    local function SnapSectionPill(Index, Count)
        ActiveSectionCount = Count;
        SectionPillPlaced = true;
        SectionPill.Visible = Count > 0;
        SectionPillAnim.Value = Index;
        SectionPillAnim.Target = Index;
        UpdateSectionPillLayout(Index);
    end;
    local function SlideSectionPill(Index, Count)
        if SectionPillPlaced and ActiveSectionCount == Count then
            SectionPillAnim.Target = Index;
        else
            SnapSectionPill(Index, Count);
        end;
    end;

    function Window:SetWindowTitle(Title)
        Window.Title = Title;
    end;
    function Library:SetNotifyTransparency(v)
    v = math.clamp(v or 0, 0, 1)
    Library.NotifyConfig.Transparency = v
    for _, gui in next, Library.NotificationArea:GetChildren() do
        if gui:IsA('Frame') then
            local inner = gui:FindFirstChildOfClass('Frame')
            if inner then
                inner.BackgroundTransparency = math.max(v, 1 - (170 / 255))
                local innerFrame = inner:FindFirstChildOfClass('Frame')
                if innerFrame then
                    innerFrame.BackgroundTransparency = 1
                end
            end
        end
    end
end

function Library:SetKeybindTransparency(v)
    v = math.clamp(v or 0, 0, 1)
    Library.KeybindTransparency = v
end

    function Window:AddTab(Name, TabOptions)
        TabOptions = type(TabOptions) == 'table' and TabOptions or {};
        local Tab = {
            Name = tostring(Name);
            Cards = {};
            TabCards = {};
            Sections = {};
            DefaultSectionName = tostring(TabOptions.DefaultSection or Name);
        };
        local IconIndex = Library:GetIconIndex(TabOptions.Icon or Name);

        local TabButton = Library:Create('Frame', {
            Name = 'Tab_' .. tostring(Name);
            BackgroundColor3 = Library.BackgroundColor;
            BackgroundTransparency = 1;
            Size = UDim2.fromOffset(35, 35);
            ZIndex = 2;
            Parent = TabArea;
        });
        Library:AddCorner(TabButton, Library.Rounding.Button);
        Library:AddToRegistry(TabButton, {
            BackgroundColor3 = 'BackgroundColor';
        });
        local TabButtonBlocker = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 3;
            Parent = TabButton;
        });
        Library:AddCorner(TabButtonBlocker, Library.Rounding.Button);
        Library:AddToRegistry(TabButtonBlocker, { BackgroundColor3 = 'AccentColor' });

        local TabIcon, TabIconGlyph;
        if Library.IconSheetAsset then
            TabIcon = Library:Create('ImageLabel', {
                Name = 'TabIcon';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(6.5, 6.5);
                Size = UDim2.fromOffset(22, 22);
                Image = Library.IconSheetAsset;
                ImageRectOffset = Vector2.new(IconIndex * Library.IconSheetSize, 0);
                ImageRectSize = Vector2.new(Library.IconSheetSize, Library.IconSheetSize);
                ScaleType = Enum.ScaleType.Fit;
                ImageColor3 = Library.AccentColor;
                ImageTransparency = Library.Transparency.Dim;
                ZIndex = 4;
                Parent = TabButton;
            });
            Library:AddToRegistry(TabIcon, { ImageColor3 = 'AccentColor' });
        else
            TabIconGlyph = Library:CreateLabel({
                Name = 'TabIcon';
                Size = UDim2.fromScale(1, 1);
                Text = tostring(Name):sub(1, 1):upper();
                Font = Library.FontBold;
                TextSize = Library.FontSize + 2;
                TextColor3 = Library.AccentColor;
                TextTransparency = Library.Transparency.Dim;
                TextXAlignment = Enum.TextXAlignment.Center;
                TextYAlignment = Enum.TextYAlignment.Center;
                ZIndex = 4;
                Parent = TabButton;
            });
            Library:AddToRegistry(TabIconGlyph, { TextColor3 = 'AccentColor' });
        end;
        -- Left-side tab buttons do not show tooltips.

        local IsActive = false;
        local IsHovered = false;
        local HoverAnim, ActiveAnim;

        local function UpdateTabVisual()
            local Hover = HoverAnim.Value;
            local Active = ActiveAnim.Value;

            TabButton.BackgroundTransparency = 1;
            TabButtonBlocker.BackgroundTransparency = 1 - Active;

            local IconColor = Library.AccentColor:Lerp(Library.MainColor, Active);
            local IconAlpha = Library.Transparency.Dim * (1 - Hover);
            IconAlpha = IconAlpha + (0 - IconAlpha) * Active;
            if TabIcon then
                TabIcon.ImageColor3 = IconColor;
                TabIcon.ImageTransparency = IconAlpha;
            else
                TabIconGlyph.TextColor3 = IconColor;
                TabIconGlyph.TextTransparency = IconAlpha;
            end;
        end;

        local function UpdateTabRegistry()
            if TabIcon then
                Library.RegistryMap[TabIcon].Properties.ImageColor3 = IsActive and 'MainColor' or 'AccentColor';
            else
                Library.RegistryMap[TabIconGlyph].Properties.TextColor3 = IsActive and 'MainColor' or 'AccentColor';
            end;
        end;

        local function UpdateTabHover()
            HoverAnim.Target = (IsHovered and not IsActive) and 1 or 0;
        end;

        HoverAnim = Library:CreateAnimation(12, 0, function() UpdateTabVisual(); end);
        ActiveAnim = Library:CreateAnimation(10, 0, function() UpdateTabVisual(); end);

        TabButton.MouseEnter:Connect(function()
            IsHovered = true;
            UpdateTabHover();
        end);
        TabButton.MouseLeave:Connect(function()
            IsHovered = false;
            UpdateTabHover();
        end);

        local TabFrame = Library:Create('Frame', {
            Name = 'TabFrame',
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, 0, 1, 0);
            Visible = false;
            ZIndex = 2;
            Parent = TabContainer;
        });
        Tab.TabFrame = TabFrame;

        local SectionOrder = 0;
        local ActiveSection = nil;
        local SectionFuncs = {};

        local function SortSections()
            table.sort(Tab.Sections, function(A, B)
                if A.LayoutOrder == B.LayoutOrder then
                    return A.Order < B.Order;
                end;
                return A.LayoutOrder < B.LayoutOrder;
            end);
            local Count = #Tab.Sections;
            for Idx, Sec in ipairs(Tab.Sections) do
                Sec.Index = Idx;
                Sec.Button.LayoutOrder = Idx;
                Sec.Button.Position = UDim2.new((Idx - 1) / Count, 0, 0, 0);
                Sec.Button.Size = UDim2.new(1 / Count, 0, 1, 0);
            end;
            if Window.ActiveTab == Tab and ActiveSection then
                SnapSectionPill(ActiveSection.Index, Count);
            end;
        end;

        local function CreateSection(SectionName, IsImplicit)
            local Sec = {
                Name = tostring(SectionName);
                ParentTab = Tab;
                Cards = Tab.Cards;
                TabCards = Tab.TabCards;
                Order = SectionOrder + 1;
                LayoutOrder = SectionOrder + 1;
                Index = #Tab.Sections + 1;
                Implicit = IsImplicit == true;
                HasContent = false;
            };
            SectionOrder = SectionOrder + 1;

            local SectionButton = Library:Create('Frame', {
                Name = 'Section_' .. tostring(SectionName);
                BackgroundColor3 = Library.BackgroundColor;
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                Visible = false;
                ZIndex = 4;
                Parent = SectionBar;
            });
            Library:AddCorner(SectionButton, Library.Rounding.Button);
            Library:AddToRegistry(SectionButton, { BackgroundColor3 = 'BackgroundColor' });
            local SectionLabel = Library:CreateLabel({
                Size = UDim2.fromScale(1, 1);
                TextSize = Library.FontSize;
                Text = tostring(SectionName);
                TextColor3 = Library.AccentColor;
                TextTransparency = Library.Transparency.Dim;
                TextXAlignment = Enum.TextXAlignment.Center;
                TextYAlignment = Enum.TextYAlignment.Center;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 5;
                Parent = SectionButton;
            });
            Library:RemoveFromRegistry(SectionLabel);
            Library:AddToRegistry(SectionLabel, { TextColor3 = 'AccentColor' });

            local SectionFrame = Library:Create('Frame', {
                Name = 'SectionFrame',
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 0, 0, 0);
                Size = UDim2.new(1, 0, 1, 0);
                Visible = false;
                ZIndex = 2;
                Parent = TabFrame;
            });

            local LeftSide = Library:Create('ScrollingFrame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 0, 0, 0);
                Size = UDim2.new(0.5, -4, 1, 0);
                CanvasSize = UDim2.new(0, 0, 0, 0);
                BottomImage = '';
                TopImage = '';
                ScrollBarThickness = 0;
                ZIndex = 2;
                Parent = SectionFrame;
            });
            local RightSide = Library:Create('ScrollingFrame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(0.5, 4, 0, 0);
                Size = UDim2.new(0.5, -4, 1, 0);
                CanvasSize = UDim2.new(0, 0, 0, 0);
                BottomImage = '';
                TopImage = '';
                ScrollBarThickness = 0;
                ZIndex = 2;
                Parent = SectionFrame;
            });
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 8);
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                HorizontalAlignment = Enum.HorizontalAlignment.Center;
                Parent = LeftSide;
            });
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 8);
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                HorizontalAlignment = Enum.HorizontalAlignment.Center;
                Parent = RightSide;
            });
            for _, Side in next, { LeftSide, RightSide } do
                Side:WaitForChild('UIListLayout'):GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                    Side.CanvasSize = UDim2.fromOffset(0, Side.UIListLayout.AbsoluteContentSize.Y);
                end);
            end;

            local SecIsActive = false;
            local SecIsHovered = false;
            local SecHoverAnim, SecActiveAnim;

            local function UpdateSectionVisual()
                local Hover = SecHoverAnim.Value;
                local Active = SecActiveAnim.Value;

                SectionButton.BackgroundTransparency = 1 - (90 / 255) * Hover;

                local TextColor = Library.AccentColor:Lerp(Library.MainColor, Active);
                TextColor = TextColor:Lerp(Library.FontColor, Hover * 0.35);
                local TextAlpha = Library.Transparency.Dim;
                TextAlpha = TextAlpha + (0 - TextAlpha) * Active;
                TextAlpha = TextAlpha + (Library.Transparency.Text - TextAlpha) * (Hover * 0.35);
                SectionLabel.TextColor3 = TextColor;
                SectionLabel.TextTransparency = TextAlpha;
            end;

            local function UpdateSectionRegistry()
                Library.RegistryMap[SectionLabel].Properties.TextColor3 = SecIsActive and 'MainColor' or 'AccentColor';
            end;

            local function UpdateSectionHover()
                SecHoverAnim.Target = (SecIsHovered and not SecIsActive) and 1 or 0;
            end;

            SecHoverAnim = Library:CreateAnimation(14, 0, function() UpdateSectionVisual(); end);
            SecActiveAnim = Library:CreateAnimation(12, 0, function() UpdateSectionVisual(); end);

            SectionButton.MouseEnter:Connect(function()
                SecIsHovered = true;
                UpdateSectionHover();
            end);
            SectionButton.MouseLeave:Connect(function()
                SecIsHovered = false;
                UpdateSectionHover();
            end);

            function Sec:Show(Animate)
                for _, OtherSec in ipairs(Tab.Sections) do
                    if OtherSec ~= Sec then
                        OtherSec:Hide();
                    end;
                end;
                SecIsActive = true;
                UpdateSectionRegistry();
                UpdateSectionHover();
                SecActiveAnim.Target = 1;
                ActiveSection = Sec;
                Tab.ActiveSection = Sec;
                if Window.ActiveTab == Tab then
                    Window.ActiveSection = Sec;
                    SectionFrame.Visible = true;
                    local Count = #Tab.Sections;
                    if Animate then
                        SlideSectionPill(Sec.Index, Count);
                    else
                        SnapSectionPill(Sec.Index, Count);
                    end;
                else
                    SectionFrame.Visible = false;
                end;
            end;
            function Sec:Hide()
                SecIsActive = false;
                UpdateSectionRegistry();
                UpdateSectionHover();
                SecActiveAnim.Target = 0;
                SectionFrame.Visible = false;
            end;
            function Sec:SetLayoutOrder(Position)
                Sec.LayoutOrder = Position;
                SortSections();
            end;

            SectionButton.InputBegan:Connect(function(Input)
                if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(SectionButton) then
                    Sec:Show(true);
                end;
            end);

            Sec.Button = SectionButton;
            Sec.Label = SectionLabel;
            Sec.Frame = SectionFrame;
            Sec.LeftSide = LeftSide;
            Sec.RightSide = RightSide;
            for Key, Fn in next, SectionFuncs do
                Sec[Key] = Fn;
            end;
            setmetatable(Sec, BaseCard);
            table.insert(Tab.Sections, Sec);
            Sec.Button.Visible = (Window.ActiveTab == Tab);
            if Window.ActiveTab == Tab then
                SortSections();
                if ActiveSection == nil then
                    Sec:Show(false);
                end;
            end;
            return Sec;
        end;

        local function GetDefaultSection()
            local Existing = Tab.Sections[1];
            if not Existing then
                Existing = CreateSection(Tab.DefaultSectionName, true);
            end;
            return Existing;
        end;

        function Tab:AddSection(SectionName)
            if Tab.Panel then
                Tab.Panel.Frame.Visible = false;
            end;
            local First = Tab.Sections[1];
            if #Tab.Sections == 1 and First and First.Implicit and not First.HasContent then
                First.Implicit = false;
                First.Name = tostring(SectionName);
                First.Button.Name = 'Section_' .. tostring(SectionName);
                First.Label.Text = tostring(SectionName);
                return First;
            end;
            return CreateSection(SectionName, false);
        end;
        Tab.AddSubTab = Tab.AddSection;

        function Tab:AddCard(Info)
            return GetDefaultSection():AddCard(Info);
        end;
        function Tab:AddLeftCard(Name)
            return GetDefaultSection():AddLeftCard(Name);
        end;
        function Tab:AddRightCard(Name)
            return GetDefaultSection():AddRightCard(Name);
        end;
        function Tab:AddTabCard(Info)
            return GetDefaultSection():AddTabCard(Info);
        end;
        function Tab:AddLeftTabCard(Name)
            return GetDefaultSection():AddLeftTabCard(Name);
        end;
        function Tab:AddRightTabCard(Name)
            return GetDefaultSection():AddRightTabCard(Name);
        end;

        function Tab:AddPanel()
            if Tab.Panel then
                return Tab.Panel;
            end;
            local Panel = {};
            local Frame = Library:Create('Frame', {
                Name = 'Panel';
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Card;
                BorderSizePixel = 0;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 2;
                Parent = TabFrame;
            });
            Library:AddCorner(Frame, Library.Rounding.Card);
            Library:AddToRegistry(Frame, { BackgroundColor3 = 'MainColor' });
            local Container = Library:Create('Frame', {
                Name = 'Container';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(10, 10);
                Size = UDim2.new(1, -20, 1, -20);
                ZIndex = 3;
                Parent = Frame;
            });
            Panel.Frame = Frame;
            Panel.Container = Container;
            Tab.Panel = Panel;
            return Panel;
        end;

        function Tab:ShowTab()
            for _, OtherTab in next, Window.Tabs do
                if OtherTab ~= Tab then
                    OtherTab:HideTab();
                end;
            end;

            IsActive = true;
            UpdateTabRegistry();
            UpdateTabHover();
            ActiveAnim.Target = 1;
            TabFrame.Visible = true;

            Window.ActiveTab = Tab;
            Window.ActiveSection = nil;
            for _, OtherTab in next, Window.Tabs do
                if OtherTab ~= Tab then
                    for _, OtherSec in ipairs(OtherTab.Sections) do
                        OtherSec.Button.Visible = false;
                        OtherSec:Hide();
                    end;
                end;
            end;
            local Count = #Tab.Sections;
            for Idx, Sec in ipairs(Tab.Sections) do
                Sec.Index = Idx;
                Sec.Button.LayoutOrder = Idx;
                Sec.Button.Position = UDim2.new((Idx - 1) / Count, 0, 0, 0);
                Sec.Button.Size = UDim2.new(1 / Count, 0, 1, 0);
                Sec.Button.Visible = true;
                Sec:Hide();
            end;
            ActiveSection = nil;
            local First = Tab.Sections[1];
            if First then
                First:Show(false);
            else
                ActiveSectionCount = 0;
                SectionPill.Visible = false;
            end;
            if Tab.Panel then
                Tab.Panel.Frame.Visible = (#Tab.Sections == 0);
            end;
        end;
        function Tab:HideTab()
            IsActive = false;
            UpdateTabRegistry();
            UpdateTabHover();
            ActiveAnim.Target = 0;
            TabFrame.Visible = false;

            for _, Sec in ipairs(Tab.Sections) do
                Sec:Hide();
                Sec.Button.Visible = false;
            end;
            if Window.ActiveTab == Tab then
                Window.ActiveTab = nil;
                Window.ActiveSection = nil;
                ActiveSection = nil;
                ActiveSectionCount = 0;
                SectionPill.Visible = false;
            end;
        end;
        function Tab:SetLayoutOrder(Position)
            TabButton.LayoutOrder = Position;
            TabListLayout:ApplyLayout();
        end;

        function SectionFuncs.AddCard(self, Info)
            local Card = {};
            local BoxOuter = Library:Create('Frame', {
                Name = 'Card_' .. tostring(Info.Name or '');
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Card;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 507);
                ZIndex = 2;
                Parent = Info.Side == 1 and self.LeftSide or self.RightSide;
            });
            Library:AddCorner(BoxOuter, Library.Rounding.Card);
            Library:AddToRegistry(BoxOuter, {
                BackgroundColor3 = 'MainColor';
            });
            local BoxInner = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 4;
                Parent = BoxOuter;
            });
            local Container = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 10, 0, 10);
                Size = UDim2.new(1, -20, 0, 0);
                ZIndex = 1;
                Parent = BoxInner;
            });
            Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = Container;
            });
            function Card:Resize()
                local Size = 0;
                for _, Element in next, Card.Container:GetChildren() do
                    if (not Element:IsA('UIListLayout')) and Element.Visible then
                        Size = Size + Element.Size.Y.Offset;
                    end;
                end;

                Container.Size = UDim2.new(1, -20, 0, Size);

                BoxOuter.Size = UDim2.new(1, 0, 0, 10 + Size + 10);
            end;

            Card.Container = Container;
            setmetatable(Card, BaseCard);
            Card:Resize();

            self.ParentTab.Cards[Info.Name] = Card;
            self.HasContent = true;

            return Card;
        end;

        function SectionFuncs.AddLeftCard(self, Name)
            return self:AddCard({ Side = 1; Name = Name; });
        end;

        function SectionFuncs.AddRightCard(self, Name)
            return self:AddCard({ Side = 2; Name = Name; });
        end;

        function SectionFuncs.AddTabCard(self, Info)
            local TabCard = {
                Tabs = {};
            };

            local BoxOuter = Library:Create('Frame', {
                Name = 'TabCard_' .. tostring(Info.Name or '');
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Card;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 0);
                ZIndex = 2;
                Parent = Info.Side == 1 and self.LeftSide or self.RightSide;
            });
            Library:AddCorner(BoxOuter, Library.Rounding.Card);
            Library:AddToRegistry(BoxOuter, {
                BackgroundColor3 = 'MainColor';
            });
            local BoxInner = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 4;
                Parent = BoxOuter;
            });
            local TabCardButtons = Library:Create('Frame', {
                Name = 'Tabs';
                BackgroundColor3 = Library.MainColor;
                BackgroundTransparency = Library.Transparency.Card;
                BorderSizePixel = 0;

                Position = UDim2.new(0, 8, 0, 8);
                Size = UDim2.new(1, -16, 0, 35);
                ZIndex = 5;
                Parent = BoxInner;
            });
            Library:AddCorner(TabCardButtons, Library.Rounding.Card);
            Library:AddToRegistry(TabCardButtons, { BackgroundColor3 = 'MainColor' });
            Library:Create('UIPadding', {
                PaddingLeft = UDim.new(0, 4);
                PaddingRight = UDim.new(0, 4);
                PaddingTop = UDim.new(0, 4);
                PaddingBottom = UDim.new(0, 4);
                Parent = TabCardButtons;
            });

            local TabCardPill = Library:Create('Frame', {
                Name = 'ActivePill';
                BackgroundColor3 = Library.AccentColor;
                BackgroundTransparency = 0;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 0, 0, 0);
                Size = UDim2.new(1, 0, 1, 0);
                Visible = false;
                ZIndex = 6;
                Parent = TabCardButtons;
            });
            Library:AddCorner(TabCardPill, Library.Rounding.Button);
            Library:AddToRegistry(TabCardPill, { BackgroundColor3 = 'AccentColor' });
            local TabCardTabCount = 0;
            local TabCardTabs = {};
            local PillPlaced = false;

            local function UpdatePillLayout(Value)
                local Count = TabCardTabCount;
                if Count <= 0 then return end;

                local Index = Value - 1;
                TabCardPill.Position = UDim2.new(Index / Count, 0, 0, 0);
                TabCardPill.Size = UDim2.new(1 / Count, 0, 1, 0);
            end;

            local PillAnim = Library:CreateAnimation(18, 1, function(Value)
                UpdatePillLayout(Value);
            end);

            function TabCard:AddTab(Name)
                local Tab = {};
                local Button = Library:Create('Frame', {
                    Name = 'Tab_' .. tostring(Name);
                    BackgroundColor3 = Library.BackgroundColor;
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Size = UDim2.new(1, 0, 1, 0);
                    ZIndex = 7;
                    Parent = TabCardButtons;
                });
                Library:AddCorner(Button, Library.Rounding.Button);
                Library:AddToRegistry(Button, {
                    BackgroundColor3 = 'BackgroundColor';
                });
                local ButtonLabel = Library:CreateLabel({
                    Size = UDim2.new(1, 0, 1, 0);
                    TextSize = Library.FontSize;
                    Text = Name;
                    TextColor3 = Library.AccentColor;
                    TextTransparency = Library.Transparency.Dim;
                    TextXAlignment = Enum.TextXAlignment.Center;
                    ZIndex = 8;
                    Parent = Button;
                });
                Library:RemoveFromRegistry(ButtonLabel);
                Library:AddToRegistry(ButtonLabel, { TextColor3 = 'AccentColor' });
                local Container = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    Position = UDim2.new(0, 10, 0, 51);
                    Size = UDim2.new(1, -20, 0, 0);
                    ZIndex = 1;
                    Visible = false;
                    Parent = BoxInner;
                });
                Library:Create('UIListLayout', {
                    FillDirection = Enum.FillDirection.Vertical;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    Parent = Container;
                });

                local IsActive = false;
                local IsHovered = false;
                local HoverAnim, ActiveAnim;

                local function UpdateButtonVisual()
                    local Hover = HoverAnim.Value;
                    local Active = ActiveAnim.Value;

                    Button.BackgroundTransparency = 1 - (90 / 255) * Hover;

                    local TextColor = Library.AccentColor:Lerp(Library.MainColor, Active);
                    TextColor = TextColor:Lerp(Library.FontColor, Hover * 0.35);
                    local TextAlpha = Library.Transparency.Dim;
                    TextAlpha = TextAlpha + (0 - TextAlpha) * Active;
                    TextAlpha = TextAlpha + (Library.Transparency.Text - TextAlpha) * (Hover * 0.35);
                    ButtonLabel.TextColor3 = TextColor;
                    ButtonLabel.TextTransparency = TextAlpha;
                end;

                local function UpdateButtonRegistry()
                    Library.RegistryMap[ButtonLabel].Properties.TextColor3 = IsActive and 'MainColor' or 'AccentColor';
                end;

                local function UpdateButtonHover()
                    HoverAnim.Target = (IsHovered and not IsActive) and 1 or 0;
                end;

                HoverAnim = Library:CreateAnimation(14, 0, function() UpdateButtonVisual(); end);
                ActiveAnim = Library:CreateAnimation(12, 0, function() UpdateButtonVisual(); end);

                Button.MouseEnter:Connect(function()
                    IsHovered = true;
                    UpdateButtonHover();
                end);
                Button.MouseLeave:Connect(function()
                    IsHovered = false;
                    UpdateButtonHover();
                end);

                function Tab:Show()
                    for _, OtherTab in next, TabCard.Tabs do
                        if OtherTab ~= Tab then
                            OtherTab:Hide();
                        end;
                    end;

                    Container.Visible = true;
                    IsActive = true;
                    UpdateButtonRegistry();
                    UpdateButtonHover();
                    ActiveAnim.Target = 1;

                    TabCardPill.Visible = true;
                    local TargetIndex = Tab.Index;
                    if not PillPlaced then
                        PillPlaced = true;
                        PillAnim.Value = TargetIndex;
                        PillAnim.Target = TargetIndex;
                        UpdatePillLayout(TargetIndex);
                    else
                        PillAnim.Target = TargetIndex;
                    end;

                    Tab:Resize();
                end;
                function Tab:Hide()
                    Container.Visible = false;
                    IsActive = false;
                    UpdateButtonRegistry();
                    UpdateButtonHover();
                    ActiveAnim.Target = 0;
                end;
                function Tab:Resize()
                    local TabCount = TabCardTabCount;
                    if TabCount <= 0 then return end;

                    for Idx, OtherTab in ipairs(TabCardTabs) do
                        OtherTab.Button.Position = UDim2.new((Idx - 1) / TabCount, 0, 0, 0);
                        OtherTab.Button.Size = UDim2.new(1 / TabCount, 0, 1, 0);
                    end;

                    if PillPlaced then
                        UpdatePillLayout(PillAnim.Value);
                    end;

                    if (not Container.Visible) then
                        return;
                    end;

                    local Size = 0;

                    for _, Element in next, Tab.Container:GetChildren() do
                        if (not Element:IsA('UIListLayout')) and Element.Visible then
                            Size = Size + Element.Size.Y.Offset;
                        end;
                    end;

                    Container.Size = UDim2.new(1, -20, 0, Size);
                    BoxOuter.Size = UDim2.new(1, 0, 0, 51 + Size + 10);
                end;
                Button.InputBegan:Connect(function(Input)
                    if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(Button) then
                        Tab:Show();
                        Tab:Resize();
                    end;
                end);

                Tab.Container = Container;
                Tab.Button = Button;
                TabCard.Tabs[Name] = Tab;
                TabCardTabCount = TabCardTabCount + 1;
                Tab.Index = TabCardTabCount;
                TabCardTabs[TabCardTabCount] = Tab;

                setmetatable(Tab, BaseCard);

                Tab:Resize();

                if TabCardTabCount == 1 then
                    Tab:Show();
                end;

                return Tab;
            end;

            self.ParentTab.TabCards[Info.Name or ''] = TabCard;
            self.HasContent = true;

            return TabCard;
        end;

        function SectionFuncs.AddLeftTabCard(self, Name)
            return self:AddTabCard({ Name = Name, Side = 1; });
        end;

        function SectionFuncs.AddRightTabCard(self, Name)
            return self:AddTabCard({ Name = Name, Side = 2; });
        end;
        TabButton.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(TabButton) then
                Tab:ShowTab();
            end;
        end);
        if #TabContainer:GetChildren() == 1 then
            Tab:ShowTab();
        end;
        Window.Tabs[Name] = Tab;
        return Tab;
    end;

    function Window:SetOpen(Open)
        if Open then
            Outer.Visible = true;
            RevealAnim.Speed = 14;
            RevealAnim.Target = 1;
        else
            RevealAnim.Speed = 16;
            RevealAnim.Target = 0;
        end;
    end;
    Window.Body = Body;
    Window.Inner = Inner;
    table.insert(Library.Windows, Window);

    local ModalElement = Library:Create('TextButton', {
        BackgroundTransparency = 1;
        Size = UDim2.new(0, 0, 0, 0);
        Visible = true;
        Text = '';
        Modal = false;
        Parent = ScreenGui;
    });
    function Library:Toggle()
        Library.Toggled = not Library.Toggled;
        ModalElement.Modal = Library.Toggled;
        for _, W in next, Library.Windows do
            if W.SetOpen then
                W:SetOpen(Library.Toggled);
            end;
        end;
    end

    Library:GiveSignal(InputService.InputBegan:Connect(function(Input, Processed)
        if Library.ConsumedInput or Library.ActiveKeybind or Library.ListeningBind or Library.ActiveBindOverlay then
            return;
        end;
        if Input.UserInputType ~= Enum.UserInputType.Keyboard then
            return;
        end;
        local Pressed = Input.KeyCode and NormalizeBindKey(Input.KeyCode.Name);
        if type(Library.ToggleKeybind) == 'table' and Library.ToggleKeybind.Type == 'KeyPicker' then
            local Bind = Library.ToggleKeybind.Bind;
            if (Bind and Bind.Key ~= nil and Pressed == Bind.Key) or (type(Library.ToggleKeybind.Value) == 'string' and NormalizeBindKey(Library.ToggleKeybind.Value) == Pressed) then
                task.spawn(Library.Toggle);
            end;
        elseif type(Library.ToggleKeybind) == 'string' then
            if Pressed ~= nil and NormalizeBindKey(Library.ToggleKeybind) == Pressed then
                task.spawn(Library.Toggle);
            end;
        elseif Input.KeyCode == Enum.KeyCode.RightControl or (Input.KeyCode == Enum.KeyCode.RightShift and (not Processed)) then
            task.spawn(Library.Toggle);
        end;
    end))

    if Config.AutoShow then task.spawn(Library.Toggle) end

    Window.Holder = Outer;
    return Window;
end;

Library:StartIntro();

local function OnPlayerChange()
    local PlayerList = GetPlayersString();
    for _, Value in next, Options do
        if Value.Type == 'Dropdown' and Value.SpecialType == 'Player' then
            Value:SetValues(PlayerList);
        end;
    end;
end;

Players.PlayerAdded:Connect(OnPlayerChange);
Players.PlayerRemoving:Connect(OnPlayerChange);

if InputService.TouchEnabled then
    local MobileGui = Instance.new("ScreenGui")
    MobileGui.Name = "VelocityMobileUI"
    MobileGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    ProtectGui(MobileGui)
    MobileGui.Parent = CoreGui

    local BTN_W, BTN_H = 88, 30
    local BTN_GAP      = 40

    local function CreateMobileButton(name, text, startPos)
        local Outer = Library:Create('Frame', {
            Name             = name .. "Outer",
            BackgroundColor3 = Library.BackgroundColor,
            BackgroundTransparency = Library.Transparency.Popup,
            BorderSizePixel  = 0,
            Position         = startPos,
            Size             = UDim2.new(0, BTN_W, 0, BTN_H),
            ZIndex           = 300,
            Parent           = MobileGui,
            Active           = true,
        })
        Library:AddCorner(Outer, Library.Rounding.Button)
        Library:AddToRegistry(Outer, { BackgroundColor3 = 'BackgroundColor' })

        local Inner = Library:Create('Frame', {
            Name             = name .. "Inner",
            BackgroundTransparency = 1,
            BorderSizePixel  = 0,
            Position         = UDim2.new(0, 1, 0, 1),
            Size             = UDim2.new(1, -2, 1, -2),
            ZIndex           = 302,
            Parent           = Outer,
        })

        local Btn = Library:Create('TextButton', {
            Name                = name .. "Btn",
            BackgroundTransparency = 1,
            Size                = UDim2.new(1, 0, 1, 0),
            Font                = Library.FontMedium,
            Text                = text,
            TextColor3          = Library.FontColor,
            TextSize            = Library.FontSize,
            ZIndex              = 304,
            Parent              = Inner,
            Active              = true,
        })
        Library:AddToRegistry(Btn, { TextColor3 = 'FontColor' })

        return Outer, Btn
    end

    local ToggleOuter, ToggleBtn = CreateMobileButton("Toggle", "Toggle UI",  UDim2.new(0, 10, 0, 10))
    local LockOuter,   LockBtn  = CreateMobileButton("Lock",   "Unlock UI",  UDim2.new(0, 10, 0, 10 + BTN_H + (BTN_GAP - BTN_H)))

    local IsUnlocked = false

    local function BindMobileButtonAction(Btn, Outer, ClickAction)
        local dragging  = false
        local dragInput = nil
        local dragStart = nil
        local startPos  = nil
        local hasMoved  = false

        Btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                dragging  = true
                hasMoved  = false
                dragStart = input.Position
                startPos  = Outer.Position
                dragInput = input

                local connection
                connection = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        connection:Disconnect()
                        if not hasMoved then
                            ClickAction()
                        end
                    end
                end)
            end
        end)

        InputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                if delta.Magnitude > 3 then
                    hasMoved = true
                end
                if IsUnlocked and hasMoved then
                    Outer.Position = UDim2.new(
                        startPos.X.Scale, startPos.X.Offset + delta.X,
                        startPos.Y.Scale, startPos.Y.Offset + delta.Y
                    )
                end
            end
        end)
    end

    BindMobileButtonAction(ToggleBtn, ToggleOuter, function()
        Library:Toggle()
    end)

    BindMobileButtonAction(LockBtn, LockOuter, function()
        IsUnlocked = not IsUnlocked
        LockBtn.Text = IsUnlocked and "Lock UI" or "Unlock UI"
        LockBtn.TextColor3 = IsUnlocked
            and Library.AccentColor
            or  Color3.fromRGB(255, 255, 255)
    end)

    local _origUpdate = Library.UpdateColorsUsingRegistry
    Library.UpdateColorsUsingRegistry = function(self)
        _origUpdate(self)
    end
end

getgenv().Library = Library
return Library
