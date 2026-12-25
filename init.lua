-- init.lua (v5) | Delta | safe hook, skip protected remotes
local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local hooked = {}

local function dumpArgs(...)
    local out = {}
    for i = 1, select("#", ...) do
        out[#out+1] = tostring(select(i, ...))
    end
    return table.concat(out, ", ")
end

local function spoofArgs(args)
    for i, v in ipairs(args) do
        if type(v) == "number" and v >= 60 then
            args[i] = 0
            print("  -> spoofed arg", i, "from", v, "to 0")
        end
        if type(v) == "string" and (v:lower():find("timer") or v:lower():find("tier") or v:lower():find("skip")) then
            print("  -> string arg", i, "=", v)
        end
    end
    return args
end

local function hookRemote(d)
    if hooked[d] then return end
    hooked[d] = true
    local path = d:GetFullName()

    -- пропускаем ReplicatedFirst и защищённые
    if path:find("ReplicatedFirst") then return end

    local ok = pcall(function()
        if d:IsA("RemoteEvent") then
            local old = d.FireServer
            d.FireServer = newcclosure(function(self, ...)
                local args = {...}
                print("[evade] RE", path, "FireServer:", dumpArgs(...))
                spoofArgs(args)
                return old(self, unpack(args))
            end)
        elseif d:IsA("RemoteFunction") then
            local old = d.InvokeServer
            d.InvokeServer = newcclosure(function(self, ...)
                local args = {...}
                print("[evade] RF", path, "InvokeServer:", dumpArgs(...))
                spoofArgs(args)
                return old(self, unpack(args))
            end)
        elseif d.ClassName == "UnreliableRemoteEvent" then
            local old = d.FireServer
            d.FireServer = newcclosure(function(self, ...)
                local args = {...}
                print("[evade] URE", path, "FireServer:", dumpArgs(...))
                spoofArgs(args)
                return old(self, unpack(args))
            end)
        end
    end)

    if not ok then
        hooked[d] = nil -- дать шанс позже, если появится
        print("[evade] skip protected:", path)
    end
end

for _, d in ipairs(game:GetDescendants()) do
    if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then
        hookRemote(d)
    end
end

game.DescendantAdded:Connect(function(d)
    task.wait(0.05)
    if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then
        hookRemote(d)
    end
end)

local pu
pcall(function()
    pu = game.ReplicatedStorage.Shared.UserData.Remotes:FindFirstChild("PurchaseUpgrade")
end)

function skip(arg1, arg2)
    if not pu then print("[evade] PurchaseUpgrade not found") return end
    print("[evade] manual PurchaseUpgrade", arg1, arg2)
    pu:FireServer(arg1, arg2)
end

print("[evade] v5 ready — protected remotes skipped")
