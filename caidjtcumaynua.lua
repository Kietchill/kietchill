-- Blox Fruits Ultimate Farmer Pro Ultra (Cập nhật 2026)
repeat task.wait() until game:IsLoaded()

-- CẤU HÌNH WEBHOOK DISCORD (Dán link Webhook của bạn vào giữa hai dấu ngoặc kép)
local DISCORD_WEBHOOK_URL = "ĐIỀN_WEBHOOK_DISCORD_CỦA_BẠN_VÀO_ĐÂY"

-- DANH SÁCH TRÁI HIẾM ĐƯỢC PHÉP NHẶT (Bỏ qua trái thường như Bomb, Spike, Chop...)
local AllowedFruits = {
    "Magma", "Light", "Rubber", "Barrier", "Ghost", "Quake", "Buddha", 
    "Love", "Spider", "Sound", "Phoenix", "Portal", "Rumble", "Pain", 
    "Blizzard", "Gravity", "Mammoth", "T-Rex", "Dough", "Shadow", 
    "Venom", "Control", "Spirit", "Leopard", "Kitsune", "Dragon", "Gas", "Yeti"
}

-- Hàm kiểm tra xem trái ác quỷ có nằm trong danh sách được nhặt hay không
local function IsRareFruit(fruitName)
    local cleanName = string.gsub(fruitName, " Fruit", "")
    for _, name in pairs(AllowedFruits) do
        if string.find(cleanName, name) then
            return true
        end
    end
    return false
end

-- Hàm gửi thông báo về Discord khi nhặt thành công trái xịn
local function SendDiscordNotification(fruitName)
    if DISCORD_WEBHOOK_URL == "ĐIỀN_WEBHOOK_DISCORD_CỦA_BẠN_VÀO_ĐÂY" or DISCORD_WEBHOOK_URL == "" then return end
    
    local data = {
        ["embeds"] = {{
            ["title"] = "🎉 NHẶT ĐƯỢC TRÁI ÁC QUỶ XỊN!",
            ["description"] = "Tài khoản của bạn vừa thu thập thành công một trái ác quỷ mới.",
            ["color"] = 65280, -- Màu xanh lá
            ["fields"] = {
                {["name"] = "Tên trái:", ["value"] = fruitName, ["inline"] = true},
                {["name"] = "Tên tài khoản:", ["value"] = game:GetService("Players").LocalPlayer.Name, ["inline"] = true},
                {["name"] = "Server Job ID:", ["value"] = game.JobId, ["inline"] = false}
            },
            ["footer"] = {["text"] = "Blox Fruits Auto Collector 2026"}
        }}
    }
    
    local headers = {["content-type"] = "application/json"}
    local request = syn and syn.request or http_request or request or HttpPost
    if request then
        request({Url = DISCORD_WEBHOOK_URL, Method = "POST", Headers = headers, Body = game:GetService("HttpService"):JSONEncode(data)})
    end
end

-- TỰ ĐỘNG CHỐNG KICK TREO MÁY (ANTI-AFK)
local VirtualUser = game:GetService("VirtualUser")
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)

-- TỐI ƯU HÓA ĐỒ HỌA GIẢM LAG MÁY
pcall(function()
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    for _, v in pairs(game:GetService("Lighting"):GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("BloomEffect") or v:IsA("BlurEffect") then v.Enabled = false end
    end
end)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

-- TỰ ĐỘNG CHỌN PHE HẢI TẶC
pcall(function()
    if game.PlaceId == 2753915549 or game.PlaceId == 4442272125 or game.PlaceId == 7449423635 then
        ReplicatedStorage.Remotes.CommF_:InvokeServer("SetTeam", "Pirates")
    end
end)

-- NÉ SERVER CÓ ADMIN HOẶC BOUNTY HUNTER TRÊN 10M
local function CheckDangerServer()
    for _, player in pairs(Players:GetPlayers()) do
        if player:IsInGroup(1200769) then return true end
        local leaderstats = player:FindFirstChild("leaderstats")
        if leaderstats then
            local bounty = leaderstats:FindFirstChild("Bounty/Honor")
            if bounty and bounty.Value >= 10000000 then return true end
        end
    end
    return false
end

-- HÀM NHẢY SERVER
local function ServerHop()
    local sfUrl = "roblox.com" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
    local success, result = pcall(function() return HttpService:JSONDecode(game:HttpGet(sfUrl)) end)
    if success and result and result.data then
        for _, server in pairs(result.data) do
            if server.playing < server.maxPlayers and server.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
                task.wait(5)
                break
            end
        end
    end
end

-- HIỂN THỊ VỊ TRÍ TRÁI ÁC QUỶ (ESP)
local function CreateESP(obj)
    if obj:IsA("Tool") and string.find(obj.Name, "Fruit") and not obj:FindFirstChild("FruitESP") then
        local billboard = Instance.new("BillboardGui", obj)
        billboard.Name = "FruitESP"
        billboard.AlwaysOnTop = true
        billboard.Size = UDim2.new(0, 100, 0, 30)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        local textLabel = Instance.new("TextLabel", billboard)
        textLabel.Size = UDim2.new(1, 0, 1, 0)
        textLabel.Text = obj.Name
        textLabel.TextColor3 = Color3.fromRGB(255, 105, 180) -- Màu hồng neon nổi bật
        textLabel.BackgroundTransparency = 1
        textLabel.TextSize = 14
        textLabel.Font = Enum.Font.SourceSansBold
    end
end

-- TỰ ĐỘNG CẤT VÀO KHO
local function StoreFruit(fruitName)
    local targetFruit = LocalPlayer.Character:FindFirstChild(fruitName) or LocalPlayer.Backpack:FindFirstChild(fruitName)
    if targetFruit then 
        ReplicatedStorage:FindFirstChild("Remotes")["CommF_"]:InvokeServer("StoreFruit", fruitName, targetFruit) 
    end
end

-- QUÉT MAP, LỌC ĐỘ HIẾM VÀ NHẶT TRÁI
local function ProcessFruits()
    local fruitFound = false
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:IsA("Tool") and string.find(obj.Name, "Fruit") then
            -- Chỉ xử lý nếu trái đó thuộc danh sách AllowedFruits (Từ Rare trở lên)
            if IsRareFruit(obj.Name) then
                fruitFound = true
                CreateESP(obj)
                local handle = obj:FindFirstChild("Handle")
                if handle and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = handle.CFrame
                    task.wait(0.5)
                    firetouchinterest(LocalPlayer.Character.HumanoidRootPart, handle, 0)
                    firetouchinterest(LocalPlayer.Character.HumanoidRootPart, handle, 1)
                    task.wait(1)
                    StoreFruit(obj.Name)
                    pcall(function() SendDiscordNotification(obj.Name) end) -- Gửi thông báo Discord
                    task.wait(0.5)
                end
            end
        end
    end
    return fruitFound
end

-- VÒNG LẶP ĐIỀU KHIỂN CHÍNH
task.spawn(function()
    while true do
        if CheckDangerServer() then 
            ServerHop() 
        else
            local hasFruit = ProcessFruits()
            if not hasFruit then ServerHop() end
        end
        task.wait(3)
    end
end)
