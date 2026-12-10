-- HXA OWNER FINDER V5
-- RP NAME + BIO + AUTO CHAT INTEGRATED

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

-- 1. HXA RP NAME + BIO
task.spawn(function()
    task.wait(1)

    pcall(function()
        local RE = ReplicatedStorage:FindFirstChild("RE")
        if not RE then return end

        local NameRemote = RE:FindFirstChild("1RPNam1eTex1t")
        local ColorRemote = RE:FindFirstChild("1RPNam1eColo1r")

        local red = Color3.new(1, 0, 0)

        if ColorRemote then
            ColorRemote:FireServer("PickingRPBioColor", red)
            task.wait(0.1)
            ColorRemote:FireServer("PickingRPNameColor", red)
        end

        task.wait(0.1)

        if NameRemote then
            NameRemote:FireServer("RolePlayName", "HXA PANEL")
            task.wait(0.1)
            NameRemote:FireServer(
                "RolePlayBio",
                "_ " .. player.DisplayName .. " _"
            )
        end
    end)
end)

-- 2. HXA AUTO CHAT MESSAGE
task.spawn(function()
    task.wait(3)

    pcall(function()
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            local channels = TextChatService:WaitForChild("TextChannels", 10)
            if not channels then return end

            local channel = channels:FindFirstChild("RBXGeneral")

            if not channel then
                for _, item in ipairs(channels:GetChildren()) do
                    if item:IsA("TextChannel") then
                        channel = item
                        break
                    end
                end
            end

            if channel then
                channel:SendAsync("HXA OWNER FINDER V5 LOADED")
            end
        end
    end)
end)

-- 3. CLEAN OLD GUI
local old = CoreGui:FindFirstChild("HXA_SIDE_ICON")
if old then old:Destroy() end

local gold = Color3.fromRGB(220,180,100)
local dark = Color3.fromRGB(13,13,17)

local gui = Instance.new("ScreenGui")
gui.Name = "HXA_SIDE_ICON"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = CoreGui

-- 4. SIDE ICON
local icon = Instance.new("TextButton")
icon.Size = UDim2.fromOffset(43,43)
icon.Position = UDim2.new(1,-55,0.5,-20)
icon.BackgroundColor3 = dark
icon.Text = "H"
icon.TextColor3 = gold
icon.TextSize = 20
icon.Font = Enum.Font.GothamBold
icon.Active = true
icon.Draggable = true
icon.Parent = gui

Instance.new("UICorner",icon).CornerRadius = UDim.new(1,0)

local outline = Instance.new("UIStroke",icon)
outline.Color = gold
outline.Thickness = 1.5

-- 5. MAIN PANEL
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(245,145)
panel.Position = UDim2.new(1,-260,0.5,-72)
panel.BackgroundColor3 = dark
panel.Visible = false
panel.Active = true
panel.Draggable = true
panel.Parent = gui

Instance.new("UICorner",panel).CornerRadius = UDim.new(0,11)

local border = Instance.new("UIStroke",panel)
border.Color = gold

local function makeLabel(text,y,height,color,size)
    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(12,y)
    label.Size = UDim2.new(1,-24,0,height)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.Font = Enum.Font.GothamBold
    label.TextSize = size
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.Parent = panel
    return label
end

makeLabel("OWNER - Hunar4648947",10,25,gold,14)
makeLabel("SELECTED PROP OWNER",42,18,
    Color3.fromRGB(150,150,150),10)

local ownerLabel = makeLabel("TAP A PROP FIRST",65,35,
    Color3.new(1,1,1),16)

local propLabel = makeLabel("PROP: NONE",105,25,
    Color3.fromRGB(170,170,170),10)

-- 6. CLOSE BUTTON
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(25,25)
close.Position = UDim2.new(1,-32,0,7)
close.BackgroundColor3 = Color3.fromRGB(40,35,27)
close.Text = "×"
close.TextColor3 = gold
close.TextSize = 19
close.Parent = panel

Instance.new("UICorner",close).CornerRadius = UDim.new(0,6)

-- 7. OWNER FINDER
local function findOwner(part)
    local current = part

    for depth = 1,12 do
        if not current or current == Workspace then break end

        local ok,attributes = pcall(function()
            return current:GetAttributes()
        end)

        if ok then
            for key,value in pairs(attributes) do
                local k = string.lower(key)

                if k:find("owner") or k == "player" then
                    if typeof(value) == "number" then
                        local found = Players:GetPlayerByUserId(value)
                        if found then return "@"..found.Name end
                        return "USER ID: "..tostring(value)

                    elseif typeof(value) == "string" then
                        for _,plr in ipairs(Players:GetPlayers()) do
                            if string.lower(plr.Name) == string.lower(value) then
                                return "@"..plr.Name
                            end
                        end
                    end
                end
            end
        end

        for _,obj in ipairs(current:GetChildren()) do
            local k = string.lower(obj.Name)

            if k:find("owner") or k == "player" then
                if obj:IsA("StringValue")
                or obj:IsA("IntValue")
                or obj:IsA("NumberValue") then

                    local value = tostring(obj.Value)

                    for _,plr in ipairs(Players:GetPlayers()) do
                        if string.lower(plr.Name) == string.lower(value)
                        or tostring(plr.UserId) == value then
                            return "@"..plr.Name
                        end
                    end

                    if tonumber(value) then
                        return "USER ID: "..value
                    end
                end
            end
        end

        current = current.Parent
    end

    return nil
end

-- 8. PROP INSPECTION
local function inspect(x,y)
    local camera = Workspace.CurrentCamera
    if not camera then return end

    local ray = camera:ViewportPointToRay(x,y)

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances =
        player.Character and {player.Character} or {}

    local hit = Workspace:Raycast(
        ray.Origin,
        ray.Direction*1000,
        params
    )

    if not hit then return end

    local part = hit.Instance

    propLabel.Text = "PROP: "..part.Name
    ownerLabel.Text = findOwner(part) or "OWNER DATA NOT AVAILABLE"
end

-- 9. GUI CONTROLS
icon.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
end)

close.MouseButton1Click:Connect(function()
    panel.Visible = false
end)

UIS.InputBegan:Connect(function(input,processed)
    if processed then return end

    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then

        inspect(input.Position.X,input.Position.Y)
    end
end)

print("HXA OWNER FINDER V5 LOADED")
