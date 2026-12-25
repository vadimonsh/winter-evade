-- init.lua | Winter 2026 evade — kill unlock timers
-- Delta: loadstring(game:HttpGet("https://raw.githubusercontent.com/vadimonsh/winter-evade/main/init.lua?t="..os.time()))()

local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local pg = lp:WaitForChild("PlayerGui")

local function isTimerText(s)
    if not s then return false end
    s = s:gsub("%s+", "")
    return s:match("^ENDSIN%d+d%d+h$")
        or s:match("^Unlocksin%d+d%d+h$")
        or s:match("^%d+d%d+h$")
        or s:match("^%d+d%d+h%d+m$")
        or s:match("^%d+h%d+m$")
end

local killed = {}

local function nukeTimerValue(obj)
    for _, c in ipairs(obj:GetChildren()) do
        if c:IsA("NumberValue") or c:IsA("IntValue") then
            pcall(function() c.Value = 0 end)
        end
    end
    for k, v in pairs(obj:GetAttributes()) do
        if type(v) == "number" and (k:lower():find("time") or k:lower():find("remain")) then
            pcall(function() obj:SetAttribute(k, 0) end)
        end
    end
end

local function process(obj)
    if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return end
    if killed[obj] then return end
    if isTimerText(obj.Text) then
        killed[obj] = true
        nukeTimerValue(obj)
        obj.Text = ""
        obj.Visible = false
        for _, c in pairs(getconnections(obj.TextChanged)) do
            pcall(function() c:Disable() end)
        end
        local p = obj.Parent
        if p and (p.Name:lower():find("timer") or p.Name:lower():find("lock")) then
            for _, c in pairs(getconnections(p.AncestryChanged)) do
                pcall(function() c:Disable() end)
            end
        end
        print("[evade] killed:", obj:GetFullName())
    end
end

local function scan(root)
    for _, d in ipairs(root:GetDescendants()) do process(d) end
end

scan(pg)
pg.DescendantAdded:Connect(function(d)
    task.wait(0.05)
    process(d)
end)
task.spawn(function()
    while task.wait(0.5) do scan(pg) end
end)
