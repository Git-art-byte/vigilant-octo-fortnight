-- // Config
local DEFAULT_POWER = 30
local DEFAULT_DELAY = 0.5
local DEFAULT_RADIUS = 6

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- // Find player(s) by name, "all", or "random"
local function findPlayers(name)
    if not name then return {} end
    name = name:lower()

    if name == "all" then
        local everyone = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                table.insert(everyone, p)
            end
        end
        return everyone
    elseif name == "random" then
        local everyone = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                table.insert(everyone, p)
            end
        end
        return {everyone[math.random(#everyone)]}
    else
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():find(name) or p.DisplayName:lower():find(name) then
                return {p}
            end
        end
    end
    return {}
end

-- // Equip Slapper
local function equipSlapper()
    local slapper = LocalPlayer.Backpack:FindFirstChild("Slapper") or LocalPlayer.Character:FindFirstChild("Slapper")
    if slapper and slapper.Parent == LocalPlayer.Backpack then
        slapper.Parent = LocalPlayer.Character
    end
    return LocalPlayer.Character:FindFirstChild("Slapper")
end

-- // Do slap
local function slap(player, power)
    local slapper = equipSlapper()
    if not slapper then return end
    local args = {
        "slash",
        player.Character,
        Vector3.new(1.7779, -0.00004, 6.7704)
    }
    slapper:WaitForChild("Event"):FireServer(unpack(args))
end

-- // Loop slap handler
local loopSlaps = {}
local function startLoopSlap(players, delay, power)
    for _, plr in ipairs(players) do
        if loopSlaps[plr] then
            loopSlaps[plr] = false
        end
        loopSlaps[plr] = true
        task.spawn(function()
            while loopSlaps[plr] do
                slap(plr, power)
                task.wait(delay)
            end
        end)
    end
end

-- // Slap aura handler (slaps only on entering radius)
local slapAuraActive = false
local playersInsideAura = {}

local function startSlapAura(radius, power)
    slapAuraActive = true
    playersInsideAura = {}
    task.spawn(function()
        while slapAuraActive do
            local myChar = LocalPlayer.Character
            if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                local myPos = myChar.HumanoidRootPart.Position
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                        local distance = (myPos - plr.Character.HumanoidRootPart.Position).Magnitude
                        
                        if distance <= radius then
                            if not playersInsideAura[plr] then
                                slap(plr, power)
                                playersInsideAura[plr] = true
                            end
                        else
                            playersInsideAura[plr] = false
                        end
                    end
                end
            end
            task.wait(0.2)
        end
    end)
end

-- // Chat listener
LocalPlayer.Chatted:Connect(function(msg)
    local split = msg:split(" ")
    local command = split[1]:lower()

    if command == ";slap" then
        local targetName = split[2]
        local power = tonumber(split[3]) or DEFAULT_POWER
        local targets = findPlayers(targetName)
        for _, plr in ipairs(targets) do
            slap(plr, power)
        end

    elseif command == ";loopslap" then
        local targetName = split[2]
        local delay = tonumber(split[3]) or DEFAULT_DELAY
        local power = tonumber(split[4]) or DEFAULT_POWER
        local targets = findPlayers(targetName)
        startLoopSlap(targets, delay, power)

    elseif command == ";unloopslap" then
        for k in pairs(loopSlaps) do
            loopSlaps[k] = false
        end

    elseif command == ";slapaura" then
        local radius = tonumber(split[2]) or DEFAULT_RADIUS
        local power = tonumber(split[3]) or DEFAULT_POWER
        startSlapAura(radius, power)

    elseif command == ";unslapaura" then
        slapAuraActive = false
    end
end)


print("Commands Loaded Succesfully ✅")
