--!strict
--[[
	ImpactFrame — impact frames dos momentos de destaque (D-066, doc 05):
	flash de alto contraste, silhueta, pausa curta (2–4 frames) e câmera tremendo.

		ImpactFrame.play(target: Instance?, strength: "light" | "strong", color: Color3?)
		-- color: cor do flash da tela (padrão branco), ex.: cor da raridade

	light  — silhueta branca no alvo por ~2 frames e tremida pequena (golpe final dos Rifters).
	strong — tela pisca, silhueta preta com contorno branco por ~4 frames e tremida maior
	         (golpe final do próprio jogador; depois: troca de raridade no ovo, Perfect).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ImpactFrame = {}

local FRAME = 1 / 60
local flashFrame: Frame? = nil
local shakeUntil = 0
local shakeAmount = 0
local shakeBound = false

local function getFlash(): Frame
	if flashFrame and flashFrame.Parent then
		return flashFrame
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "ImpactFlash"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = gui
	flashFrame = frame
	return frame
end

local function shake(amount: number, duration: number)
	shakeAmount = math.max(shakeAmount, amount)
	shakeUntil = math.max(shakeUntil, os.clock() + duration)
	if shakeBound then
		return
	end
	shakeBound = true
	RunService:BindToRenderStep("ImpactShake", Enum.RenderPriority.Camera.Value + 1, function()
		local remaining = shakeUntil - os.clock()
		local camera = Workspace.CurrentCamera
		if remaining <= 0 or camera == nil then
			RunService:UnbindFromRenderStep("ImpactShake")
			shakeBound = false
			shakeAmount = 0
			return
		end
		local power = shakeAmount * math.clamp(remaining / 0.2, 0, 1)
		camera.CFrame *= CFrame.new((math.random() - 0.5) * power, (math.random() - 0.5) * power, 0)
	end)
end

local function silhouette(target: Instance, fill: Color3, outline: Color3, frames: number)
	local highlight = Instance.new("Highlight")
	highlight.FillColor = fill
	highlight.FillTransparency = 0
	highlight.OutlineColor = outline
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Adornee = target
	highlight.Parent = target
	task.delay(frames * FRAME, function()
		highlight:Destroy()
	end)
end

function ImpactFrame.play(target: Instance?, strength: "light" | "strong", color: Color3?)
	if strength == "strong" then
		local flash = getFlash()
		flash.BackgroundColor3 = color or Color3.new(1, 1, 1)
		flash.BackgroundTransparency = 0.35
		TweenService:Create(flash, TweenInfo.new(0.15), { BackgroundTransparency = 1 }):Play()
		if target and target.Parent then
			silhouette(target, Color3.new(0, 0, 0), Color3.new(1, 1, 1), 4)
		end
		shake(0.6, 0.22)
	else
		if target and target.Parent then
			silhouette(target, Color3.new(1, 1, 1), Color3.new(1, 1, 1), 2)
		end
		shake(0.2, 0.1)
	end
end

return ImpactFrame
