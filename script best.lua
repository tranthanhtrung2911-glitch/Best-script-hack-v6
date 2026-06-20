local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

----------------------------------------------------------------
-- 1. TẠO GIAO DIỆN LOADING BAO PHỦ TOÀN MÀN HÌNH
----------------------------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomLoadingScreen"
screenGui.IgnoreGuiInset = true -- Bao phủ toàn bộ màn hình kể cả thanh công cụ trên cùng
screenGui.DisplayOrder = 999999 -- Luôn nằm trên các UI khác của game
screenGui.Parent = playerGui

-- Nền trắng toàn màn hình
local background = Instance.new("Frame")
background.Size = UDim2.new(1, 0, 1, 0)
background.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
background.BorderSizePixel = 0
background.Parent = screenGui

-- Chữ thông báo phần trăm (%)
local loadingLabel = Instance.new("TextLabel")
loadingLabel.Size = UDim2.new(0, 400, 0, 100)
loadingLabel.Position = UDim2.new(0.5, -200, 0.5, -50)
loadingLabel.BackgroundTransparency = 1
loadingLabel.TextColor3 = Color3.fromRGB(0, 0, 0) -- Chữ màu đen trên nền trắng
loadingLabel.Font = Enum.Font.GothamBold
loadingLabel.TextSize = 40
loadingLabel.Text = "Loading: 1%"
loadingLabel.Parent = background

----------------------------------------------------------------
-- 2. ĐẾM % TỪ 1% ĐẾN 99% TRONG ĐÚNG 1 PHÚT (60 GIÂY)
----------------------------------------------------------------
task.spawn(function()
	local totalSeconds = 60
	local startPercent = 1
	local endPercent = 99
	local steps = endPercent - startPercent -- 98 bước
	local waitTime = totalSeconds / steps   -- Khoảng ~0.61 giây tăng 1%

	for i = startPercent, endPercent do
		loadingLabel.Text = "Loading: " .. tostring(i) .. "%"
		task.wait(waitTime)
	end
	
	-- Dừng và giữ nguyên ở mức 99% mãi mãi
	while true do
		loadingLabel.Text = "Loading: 99%"
		task.wait(1)
	end
end)

----------------------------------------------------------------
-- 3. CHUYỂN TOÀN BỘ MÀU DA NHÂN VẬT SANG MÀU ĐEN TUYỀN
----------------------------------------------------------------
local function turnSkinBlack(character)
	if not character then return end
	task.wait(0.5) -- Chờ nhân vật load xong bộ phận
	
	for _, part in pairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Color = Color3.fromRGB(0, 0, 0) -- Đổi màu khối cơ thể
		elseif part:IsA("BodyColors") then
			-- Ghi đè cấu hình màu da mặc định (nếu có) sang đen
			part.HeadColor3 = Color3.fromRGB(0, 0, 0)
			part.LeftArmColor3 = Color3.fromRGB(0, 0, 0)
			part.LeftLegColor3 = Color3.fromRGB(0, 0, 0)
			part.RightArmColor3 = Color3.fromRGB(0, 0, 0)
			part.RightLegColor3 = Color3.fromRGB(0, 0, 0)
			part.TorsoColor3 = Color3.fromRGB(0, 0, 0)
		end
	end
end

-- Áp dụng khi chạy script và mỗi khi nhân vật hồi sinh
if localPlayer.Character then
	turnSkinBlack(localPlayer.Character)
end
localPlayer.CharacterAdded:Connect(turnSkinBlack)

----------------------------------------------------------------
-- 4. TỰ ĐỘNG CHAT "hi hi" LIÊN TỤC (REAL SERVER CHAT)
----------------------------------------------------------------
task.spawn(function()
	task.wait(2) -- Chờ 2 giây sau khi kích hoạt rồi bắt đầu gửi tin nhắn
	
	while true do
		-- Xử lý cho hệ thống TextChatService (Mới)
		if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
			local generalChannel = TextChatService:FindFirstChild("RBXGeneral", true)
			if generalChannel and generalChannel:IsA("TextChannel") then
				generalChannel:SendAsync("thằng nào tên khoa óc cặc")
			end
		else
			-- Xử lý cho hệ thống LegacyChatService (Cũ)
			local replicatedStorage = game:GetService("ReplicatedStorage")
			local defaultChatSystemChatEvents = replicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
			if defaultChatSystemChatEvents then
				local sayMessageRequest = defaultChatSystemChatEvents:FindFirstChild("SayMessageRequest")
				if sayMessageRequest and sayMessageRequest:IsA("RemoteEvent") then
					sayMessageRequest:FireServer("thằng nào tên khoa óc cặc", "All")
				end
			end
		end
		
		-- Khoảng thời gian giãn cách giữa các lần nhắn (tính bằng giây)
		-- 1.5 giây là mức tối ưu để không bị hệ thống chống spam của Roblox chặn hiển thị
		task.wait(1.5) 
	end
end)
