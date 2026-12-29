-- Menampilkan UI dialog saat ProximityPrompt Partyindo ditekan
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local data = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PartyindoDialogData"))
local player = Players.LocalPlayer

local KECEPATAN_KETIK = 0.03 -- detik per huruf
local JARAK_TUTUP = 18 -- dialog tertutup jika pemain menjauh

local gui = Instance.new("ScreenGui")
gui.Name = "PartyindoDialogGui"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local function buat(className, props, parent)
	local obj = Instance.new(className)
	for key, value in props do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local frame = buat("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -100),
	Size = UDim2.new(0.9, 0, 0, 180),
	BackgroundColor3 = Color3.fromRGB(25, 30, 25),
	BackgroundTransparency = 0.1,
}, gui)
buat("UISizeConstraint", { MaxSize = Vector2.new(650, 180) }, frame)
buat("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
buat("UIStroke", { Color = Color3.fromRGB(240, 180, 40), Thickness = 2 }, frame)

buat("TextLabel", {
	Position = UDim2.fromOffset(16, 8),
	Size = UDim2.new(1, -70, 0, 28),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = data.NamaNPC,
	TextSize = 22,
	TextColor3 = Color3.fromRGB(240, 180, 40),
	TextXAlignment = Enum.TextXAlignment.Left,
}, frame)

local isi = buat("TextLabel", {
	Position = UDim2.fromOffset(16, 40),
	Size = UDim2.new(1, -32, 1, -90),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	TextColor3 = Color3.new(1, 1, 1),
	TextWrapped = true,
	TextScaled = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, frame)
buat("UITextSizeConstraint", { MaxTextSize = 20, MinTextSize = 12 }, isi)

local function buatTombol(props)
	props.Font = Enum.Font.GothamBold
	props.TextSize = 18
	props.TextColor3 = Color3.new(1, 1, 1)
	local tombol = buat("TextButton", props, frame)
	buat("UICorner", { CornerRadius = UDim.new(0, 8) }, tombol)
	return tombol
end

local tombolLanjut = buatTombol({
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -12, 1, -10),
	Size = UDim2.fromOffset(120, 34),
	BackgroundColor3 = Color3.fromRGB(60, 140, 60),
})

local tombolTutup = buatTombol({
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 8),
	Size = UDim2.fromOffset(30, 30),
	BackgroundColor3 = Color3.fromRGB(170, 60, 60),
	Text = "X",
})

-- Suara "blub" saat NPC berbicara (bisa diganti "rbxassetid://ID_AUDIOMU")
local suara = buat("Sound", {
	SoundId = "rbxasset://sounds/clickfast.wav",
	Volume = 0.6,
}, gui)

local function blub()
	-- nada diacak supaya terdengar seperti orang berbicara
	suara.PlaybackSpeed = 0.45 + math.random() * 0.3
	suara:Play()
end

local halaman = 0
local sedangMengetik = false
local sesi = 0 -- membatalkan animasi ketik yang lama
local promptAktif = nil

local function tutup()
	sesi += 1
	gui.Enabled = false
	if promptAktif then
		promptAktif.Enabled = true
		promptAktif = nil
	end
end

local function tampilkan(nomor)
	halaman = nomor
	sesi += 1
	local sesiIni = sesi
	local teks = data.Dialog[nomor]

	isi.Text = teks
	isi.MaxVisibleGraphemes = 0
	tombolLanjut.Text = if nomor == #data.Dialog then "Selesai" else "Lanjut >"
	sedangMengetik = true

	task.spawn(function()
		for i = 1, utf8.len(teks) do
			if sesi ~= sesiIni then
				return
			end
			isi.MaxVisibleGraphemes = i
			if i % 3 == 1 then -- satu "blub" tiap 3 huruf
				blub()
			end
			task.wait(KECEPATAN_KETIK)
		end
		sedangMengetik = false
	end)
end

tombolLanjut.Activated:Connect(function()
	if sedangMengetik then
		-- klik saat masih mengetik: langsung tampilkan seluruh teks
		sesi += 1
		sedangMengetik = false
		isi.MaxVisibleGraphemes = -1
	elseif halaman < #data.Dialog then
		tampilkan(halaman + 1)
	else
		tutup()
	end
end)

tombolTutup.Activated:Connect(tutup)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name ~= "PartyindoPrompt" or gui.Enabled then
		return
	end

	promptAktif = prompt
	prompt.Enabled = false -- hanya di layar pemain ini
	gui.Enabled = true
	tampilkan(1)

	local sesiDialog = prompt
	task.spawn(function()
		while gui.Enabled and promptAktif == sesiDialog do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local part = prompt.Parent
			if not root or not part or not humanoid or humanoid.Health <= 0
				or (root.Position - part.Position).Magnitude > JARAK_TUTUP then
				tutup()
				break
			end
			task.wait(0.25)
		end
	end)
end)
