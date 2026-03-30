--// LOAD
if not game:IsLoaded() then game.Loaded:Wait() end

--// SERVIÇOS
local player = game.Players.LocalPlayer
local workspace = game:GetService("Workspace")
local virtualInput = game:GetService("VirtualInputManager")
local StarterGui = game:GetService("StarterGui")

--// ESTADO
local enabled = false

--// PLAYER
local function getRoot()
    local c = player.Character or player.CharacterAdded:Wait()
    return c:WaitForChild("HumanoidRootPart")
end

--// NOTIFY
local function notify(t,txt)
    StarterGui:SetCore("SendNotification",{
        Title = t,
        Text = txt,
        Duration = 3
    })
end

--// INTERAÇÃO
local function interact()
    pcall(function()
        virtualInput:SendKeyEvent(true,"E",false,game)
        task.wait(0.1)
        virtualInput:SendKeyEvent(false,"E",false,game)
    end)
end

--// PEGAR FÓSSEIS (SÓ MÉDIO E GRANDE)
local function getFossils()
    local list = {}

    for _,v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            local name = v.Name:lower()

            if name:find("medium") or name:find("large") then
                table.insert(list,v)
            end
        end
    end

    return list
end

--// PEGAR OVOS + TIER
local function getEggs()
    local eggs = {}

    for _,v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            local name = v.Name:lower()

            if name:find("egg") then
                local tier = "Comum"

                if name:find("rare") then
                    tier = "Raro"
                elseif name:find("epic") then
                    tier = "Épico"
                elseif name:find("legend") then
                    tier = "Lendário"
                end

                table.insert(eggs,{
                    part = v,
                    tier = tier
                })
            end
        end
    end

    return eggs
end

--// FARM
local function farm()
    while enabled do
        local root = getRoot()

        -- FÓSSEIS
        for _,f in pairs(getFossils()) do
            if not enabled then break end

            if f and f.Parent then
                root.CFrame = f.CFrame + Vector3.new(0,3,0)
                task.wait(0.3)
                interact()
                task.wait(1)
            end
        end

        -- OVOS (COM TELEPORTE + NOTIFY)
        for _,e in pairs(getEggs()) do
            if not enabled then break end

            if e.part and e.part.Parent then
                notify("🥚 Ovo Encontrado!", "Tier: "..e.tier)

                root.CFrame = e.part.CFrame + Vector3.new(0,3,0)
                task.wait(0.3)
                interact()
                task.wait(1)
            end
        end

        task.wait(2)
    end
end

--// UI
local gui = Instance.new("ScreenGui", player.PlayerGui)

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0,220,0,50)
btn.Position = UDim2.new(0.5,-110,0.8,0)
btn.Text = "AUTO FARM: OFF"
btn.BackgroundColor3 = Color3.fromRGB(120,0,0)
btn.TextColor3 = Color3.new(1,1,1)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 16

btn.MouseButton1Click:Connect(function()
    enabled = not enabled

    if enabled then
        btn.Text = "AUTO FARM: ON"
        btn.BackgroundColor3 = Color3.fromRGB(0,120,0)

        task.spawn(farm)
    else
        btn.Text = "AUTO FARM: OFF"
        btn.BackgroundColor3 = Color3.fromRGB(120,0,0)
    end
end)

notify("Script","Ativado com sucesso 🦖")
