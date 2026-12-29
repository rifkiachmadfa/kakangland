-- Memasang ProximityPrompt pada NPC "partyindo" di Workspace
local npc = workspace:WaitForChild("partyindo", 15)
if not npc then
	warn("[Partyindo] Objek 'partyindo' tidak ditemukan di Workspace")
	return
end

local part
if npc:IsA("BasePart") then
	part = npc
else
	part = npc:WaitForChild("HumanoidRootPart", 5) or npc:FindFirstChildWhichIsA("BasePart", true)
end

if not part then
	warn("[Partyindo] 'partyindo' tidak punya Part")
	return
end

local prompt = Instance.new("ProximityPrompt")
prompt.Name = "PartyindoPrompt"
prompt.ActionText = "Bicara"
prompt.ObjectText = "Partyindo"
prompt.KeyboardKeyCode = Enum.KeyCode.E
prompt.HoldDuration = 0
prompt.MaxActivationDistance = 10
prompt.RequiresLineOfSight = false
prompt.Parent = part
