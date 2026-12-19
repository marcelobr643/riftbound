--!strict
--[[
	RateLimiter
	Token bucket por chave (normalmente um Player). Usado no servidor para limitar
	quantas vezes cada jogador pode disparar um RemoteEvent.

	Cada chave começa com `capacity` fichas. Cada ação gasta 1 ficha (ou `cost`).
	As fichas voltam a `refillPerSecond` por segundo, até `capacity`.

	Uso:
		local clickLimiter = RateLimiter.new(10, 10) -- rajada de 10, 10 por segundo
		if not clickLimiter:allow(player) then return end

	Limpeza: chame `limiter:remove(player)` quando o jogador sair, ou use
	`RateLimiter.bindPlayerCleanup(limiter)` no servidor.
]]

local RateLimiter = {}
RateLimiter.__index = RateLimiter

type Bucket = {
	tokens: number,
	updatedAt: number,
}

export type RateLimiter = typeof(setmetatable(
	{} :: {
		capacity: number,
		refillPerSecond: number,
		buckets: { [any]: Bucket },
		clock: () -> number,
	},
	RateLimiter
))

function RateLimiter.new(capacity: number, refillPerSecond: number, clock: (() -> number)?): RateLimiter
	assert(capacity > 0, "RateLimiter: capacity deve ser > 0")
	assert(refillPerSecond >= 0, "RateLimiter: refillPerSecond deve ser >= 0")
	local self = setmetatable({
		capacity = capacity,
		refillPerSecond = refillPerSecond,
		buckets = {},
		clock = clock or os.clock,
	}, RateLimiter)
	return self
end

function RateLimiter._refill(self: RateLimiter, key: any): Bucket
	local now = self.clock()
	local bucket = self.buckets[key]
	if bucket == nil then
		bucket = { tokens = self.capacity, updatedAt = now }
		self.buckets[key] = bucket
		return bucket
	end
	local elapsed = math.max(0, now - bucket.updatedAt)
	bucket.tokens = math.min(self.capacity, bucket.tokens + elapsed * self.refillPerSecond)
	bucket.updatedAt = now
	return bucket
end

-- Retorna true e gasta as fichas se houver saldo; senão retorna false.
function RateLimiter.allow(self: RateLimiter, key: any, cost: number?): boolean
	local price = cost or 1
	local bucket = self:_refill(key)
	if bucket.tokens >= price then
		bucket.tokens -= price
		return true
	end
	return false
end

function RateLimiter.remove(self: RateLimiter, key: any)
	self.buckets[key] = nil
end

-- Remove o balde do jogador quando ele sai do servidor (evita vazamento de memória).
function RateLimiter.bindPlayerCleanup(limiter: RateLimiter): RBXScriptConnection
	local Players = game:GetService("Players")
	return Players.PlayerRemoving:Connect(function(player: Player)
		limiter:remove(player)
	end)
end

return RateLimiter
