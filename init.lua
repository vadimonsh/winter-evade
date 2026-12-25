-- init.lua (evade v3) | Delta | hook remotes + spoof time + unlock tier flags
local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local pg = lp:WaitForChild("PlayerGui")

local hooked = {}

local function spoofArgs(args)
    for i, v in ipairs(args) do
        if type(v) == "number" and v >= 60 then
            args[i] = 0
        end
    end
    return args
end

local function hookRemote(d)
    if hooked[d] then return end
    hooked[d] = true
    local path = d:GetFullName()
    if d:IsA("RemoteEvent") then
        local old = d.FireServer
        d.FireServer = newcclosure(function(self, ...)
            local args = {...}
            print("[evade] FireServer", path, unpack(args))
            spoofArgs(args)
            return old(self, unpack(args))
        end)
    elseif d:IsA("RemoteFunction") then
        local old = d.InvokeServer
        d.InvokeServer = newcclosure(function(self, ...)
            local args = {...}
            print("[evade] InvokeServer", path, unpack(args))
            spoofArgs(args)
            return old(self, unpack(args))
        end)
    end
end

local function unlockFlags(root)
    for _, d in ipairs(root:GetDescendants()) do
        local ok = pcall(function()
            if d:IsA("BoolValue") and d.Name:lower():find("lock") then
                d.Value = false
            end
            if d:IsA("NumberValue") and (d.Name:lower():find("time") or d.Name:lower():find("remain")) then
                d.Value = 0
            end
            for k, v in pairs(d:GetAttributes()) do
                if type(v) == "number" and (k:lower():find("time") or k:lower():find("remain")) then
                    d:SetAttribute(k, 0)
                elseif type(v) == "boolean" and k:lower():find("lock") then
                    d:SetAttribute(k, false)
                end
            end
        end)
    end
end

for _, d in ipairs(game:GetDescendants()) do
    if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then hookRemote(d) end
end
game.DescendantAdded:Connect(function(d)
    task.wait(0.05)
    if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then hookRemote(d) end
end)

unlockFlags(pg)
task.spawn(function()
    while task.wait(0.5) do unlockFlags(pg) end
end)
