-- init.lua (v6) | Delta | namecall hook, safe, no ReplicatedFirst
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

-- Перехват через __namecall (работает на всех RemoteEvent/RemoteFunction)
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    if method == "FireServer" or method == "InvokeServer" then
        local path = tostring(self:GetFullName())
        if not path:find("ReplicatedFirst") then
            print("[evade]", method, path, ":", dumpArgs(...))
            local args = {...}
            spoofArgs(args)
            return oldNamecall(self, unpack(args))
        end
    end
    return oldNamecall(self, ...)
end)

setreadonly(mt, true)

print("[evade] v6 ready — namecall hooked, ReplicatedFirst skipped")
