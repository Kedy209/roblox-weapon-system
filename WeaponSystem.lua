-- Roblox Silah Sistemi - Tüm Silahlar
-- Türk Asker Kamp Oyunu İçin
-- Glock 19, M16, Sniper, Shotgun, SMG, Grenade Launcher

local WeaponSystem = {}

-- ==================== GLOCK 19 ====================
local Glock19 = {}
Glock19.__index = Glock19

local GLOCK_CONFIG = {
	Name = "Glock 19",
	Damage = 25,
	MagazineCapacity = 15,
	CurrentAmmo = 15,
	TotalAmmo = 100,
	FireRate = 0.1,
	ReloadTime = 2,
	Range = 100,
	Accuracy = 0.95
}

function Glock19.new(player)
	local self = setmetatable({}, Glock19)
	self.Player = player
	self.Character = player.Character
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.RootPart = self.Character:WaitForChild("HumanoidRootPart")
	self.CurrentAmmo = GLOCK_CONFIG.CurrentAmmo
	self.TotalAmmo = GLOCK_CONFIG.TotalAmmo
	self.IsReloading = false
	self.LastFireTime = 0
	return self
end

function Glock19:Fire(targetPosition)
	local currentTime = tick()
	if currentTime - self.LastFireTime < GLOCK_CONFIG.FireRate then return false end
	if self.CurrentAmmo <= 0 then print("Mermi bitti!") return false end
	if self.IsReloading then return false end
	
	self.CurrentAmmo = self.CurrentAmmo - 1
	self.LastFireTime = currentTime
	print("🔫 GLOCK 19: BANG! Mermi: " .. self.CurrentAmmo .. "/" .. GLOCK_CONFIG.MagazineCapacity)
	self:CreateProjectile(targetPosition, GLOCK_CONFIG)
	
	if self.CurrentAmmo == 0 and self.TotalAmmo > 0 then
		self:Reload()
	end
	return true
end

function Glock19:CreateProjectile(targetPosition, config)
	local shootOrigin = self.RootPart.Position + Vector3.new(0, 1.5, 0)
	local shootDirection = (targetPosition - shootOrigin).Unit
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
	raycastParams.FilterDescendantsInstances = {self.Character}
	local rayResult = workspace:Raycast(shootOrigin, shootDirection * config.Range, raycastParams)
	
	if rayResult then
		local hitHumanoid = rayResult.Instance.Parent:FindFirstChild("Humanoid")
		if hitHumanoid and hitHumanoid.Parent ~= self.Character then
			hitHumanoid:TakeDamage(config.Damage)
			print("✓ Vuruldu! Hasar: " .. config.Damage)
		end
	end
end

function Glock19:Reload()
	if self.IsReloading or self.TotalAmmo <= 0 then return false end
	self.IsReloading = true
	print("🔄 GLOCK 19: Reloading...")
	wait(GLOCK_CONFIG.ReloadTime)
	local ammoToReload = math.min(GLOCK_CONFIG.MagazineCapacity - self.CurrentAmmo, self.TotalAmmo)
	self.CurrentAmmo = self.CurrentAmmo + ammoToReload
	self.TotalAmmo = self.TotalAmmo - ammoToReload
	self.IsReloading = false
	print("✓ Reload bitti! Mermi: " .. self.CurrentAmmo .. "/" .. GLOCK_CONFIG.MagazineCapacity)
	return true
end

-- ==================== M16 ASSAULT RIFLE ====================
local M16 = {}
M16.__index = M16

local M16_CONFIG = {
	Name = "M16 Assault Rifle",
	Damage = 30,
	MagazineCapacity = 30,
	CurrentAmmo = 30,
	TotalAmmo = 300,
	FireRate = 0.08,
	ReloadTime = 2.5,
	Range = 150,
	Accuracy = 0.90,
	FireMode = "Auto"
}

function M16.new(player)
	local self = setmetatable({}, M16)
	self.Player = player
	self.Character = player.Character
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.RootPart = self.Character:WaitForChild("HumanoidRootPart")
	self.CurrentAmmo = M16_CONFIG.CurrentAmmo
	self.TotalAmmo = M16_CONFIG.TotalAmmo
	self.IsReloading = false
	self.LastFireTime = 0
	self.IsFiring = false
	return self
end

function M16:Fire(targetPosition, duration)
	local startTime = tick()
	duration = duration or 0.5
	self.IsFiring = true
	
	while tick() - startTime < duration and self.IsFiring do
		local currentTime = tick()
		if currentTime - self.LastFireTime < M16_CONFIG.FireRate then
			wait(M16_CONFIG.FireRate / 2)
			continue
		end
		if self.CurrentAmmo <= 0 then break end
		if self.IsReloading then break end
		
		self.CurrentAmmo = self.CurrentAmmo - 1
		self.LastFireTime = currentTime
		print("🔫 M16: RAT-TAT-TAT! Mermi: " .. self.CurrentAmmo .. "/" .. M16_CONFIG.MagazineCapacity)
		self:CreateProjectile(targetPosition, M16_CONFIG)
		
		if self.CurrentAmmo == 0 and self.TotalAmmo > 0 then
			self:Reload()
			break
		end
		wait(M16_CONFIG.FireRate)
	end
	self.IsFiring = false
end

function M16:CreateProjectile(targetPosition, config)
	local shootOrigin = self.RootPart.Position + Vector3.new(0, 1.5, 0)
	local shootDirection = (targetPosition - shootOrigin).Unit
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
	raycastParams.FilterDescendantsInstances = {self.Character}
	local rayResult = workspace:Raycast(shootOrigin, shootDirection * config.Range, raycastParams)
	
	if rayResult then
		local hitHumanoid = rayResult.Instance.Parent:FindFirstChild("Humanoid")
		if hitHumanoid and hitHumanoid.Parent ~= self.Character then
			hitHumanoid:TakeDamage(config.Damage)
		end
	end
end

function M16:Reload()
	if self.IsReloading or self.TotalAmmo <= 0 then return false end
	self.IsReloading = true
	print("🔄 M16: Reloading...")
	wait(M16_CONFIG.ReloadTime)
	local ammoToReload = math.min(M16_CONFIG.MagazineCapacity - self.CurrentAmmo, self.TotalAmmo)
	self.CurrentAmmo = self.CurrentAmmo + ammoToReload
	self.TotalAmmo = self.TotalAmmo - ammoToReload
	self.IsReloading = false
	print("✓ M16 Reload bitti!")
	return true
end

function M16:StopFire()
	self.IsFiring = false
end

-- ==================== SNIPER RIFLE ====================
local Sniper = {}
Sniper.__index = Sniper

local SNIPER_CONFIG = {
	Name = "Sniper Rifle",
	Damage = 100,
	MagazineCapacity = 10,
	CurrentAmmo = 10,
	TotalAmmo = 50,
	FireRate = 0.5,
	ReloadTime = 3,
	Range = 300,
	Accuracy = 0.99
}

function Sniper.new(player)
	local self = setmetatable({}, Sniper)
	self.Player = player
	self.Character = player.Character
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.RootPart = self.Character:WaitForChild("HumanoidRootPart")
	self.CurrentAmmo = SNIPER_CONFIG.CurrentAmmo
	self.TotalAmmo = SNIPER_CONFIG.TotalAmmo
	self.IsReloading = false
	self.LastFireTime = 0
	return self
end

function Sniper:Fire(targetPosition)
	local currentTime = tick()
	if currentTime - self.LastFireTime < SNIPER_CONFIG.FireRate then return false end
	if self.CurrentAmmo <= 0 then print("Mermi bitti!") return false end
	if self.IsReloading then return false end
	
	self.CurrentAmmo = self.CurrentAmmo - 1
	self.LastFireTime = currentTime
	print("🎯 SNIPER: BOOM! Mermi: " .. self.CurrentAmmo .. "/" .. SNIPER_CONFIG.MagazineCapacity)
	self:CreateProjectile(targetPosition, SNIPER_CONFIG)
	
	if self.CurrentAmmo == 0 and self.TotalAmmo > 0 then
		self:Reload()
	end
	return true
end

function Sniper:CreateProjectile(targetPosition, config)
	local shootOrigin = self.RootPart.Position + Vector3.new(0, 1.5, 0)
	local shootDirection = (targetPosition - shootOrigin).Unit
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
	raycastParams.FilterDescendantsInstances = {self.Character}
	local rayResult = workspace:Raycast(shootOrigin, shootDirection * config.Range, raycastParams)
	
	if rayResult then
		local hitHumanoid = rayResult.Instance.Parent:FindFirstChild("Humanoid")
		if hitHumanoid and hitHumanoid.Parent ~= self.Character then
			hitHumanoid:TakeDamage(config.Damage)
			print("💥 Ölümcül vuruntu! Hasar: " .. config.Damage)
		end
	end
end

function Sniper:Reload()
	if self.IsReloading or self.TotalAmmo <= 0 then return false end
	self.IsReloading = true
	print("🔄 SNIPER: Reloading...")
	wait(SNIPER_CONFIG.ReloadTime)
	local ammoToReload = math.min(SNIPER_CONFIG.MagazineCapacity - self.CurrentAmmo, self.TotalAmmo)
	self.CurrentAmmo = self.CurrentAmmo + ammoToReload
	self.TotalAmmo = self.TotalAmmo - ammoToReload
	self.IsReloading = false
	print("✓ Sniper Reload bitti!")
	return true
end

-- ==================== SHOTGUN ====================
local Shotgun = {}
Shotgun.__index = Shotgun

local SHOTGUN_CONFIG = {
	Name = "Shotgun",
	Damage = 60,
	MagazineCapacity = 8,
	CurrentAmmo = 8,
	TotalAmmo = 80,
	FireRate = 0.6,
	ReloadTime = 3,
	Range = 50,
	Pellets = 8
}

function Shotgun.new(player)
	local self = setmetatable({}, Shotgun)
	self.Player = player
	self.Character = player.Character
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.RootPart = self.Character:WaitForChild("HumanoidRootPart")
	self.CurrentAmmo = SHOTGUN_CONFIG.CurrentAmmo
	self.TotalAmmo = SHOTGUN_CONFIG.TotalAmmo
	self.IsReloading = false
	self.LastFireTime = 0
	return self
end

function Shotgun:Fire(targetPosition)
	local currentTime = tick()
	if currentTime - self.LastFireTime < SHOTGUN_CONFIG.FireRate then return false end
	if self.CurrentAmmo <= 0 then print("Mermi bitti!") return false end
	if self.IsReloading then return false end
	
	self.CurrentAmmo = self.CurrentAmmo - 1
	self.LastFireTime = currentTime
	print("🔫 SHOTGUN: BOOM-BOOM! Mermi: " .. self.CurrentAmmo .. "/" .. SHOTGUN_CONFIG.MagazineCapacity)
	
	-- Pelletler
	for i = 1, SHOTGUN_CONFIG.Pellets do
		self:CreateProjectile(targetPosition, SHOTGUN_CONFIG)
	end
	
	if self.CurrentAmmo == 0 and self.TotalAmmo > 0 then
		self:Reload()
	end
	return true
end

function Shotgun:CreateProjectile(targetPosition, config)
	local shootOrigin = self.RootPart.Position + Vector3.new(0, 1.5, 0)
	local spreadAngle = math.rad(15)
	local randomX = math.sin(math.random() * math.pi * 2) * spreadAngle
	local randomY = math.cos(math.random() * math.pi * 2) * spreadAngle
	local shootDirection = CFrame.fromAxisAngle(Vector3.xAxis, randomX) * CFrame.fromAxisAngle(Vector3.yAxis, randomY) * (targetPosition - shootOrigin).Unit
	
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
	raycastParams.FilterDescendantsInstances = {self.Character}
	local rayResult = workspace:Raycast(shootOrigin, shootDirection * config.Range, raycastParams)
	
	if rayResult then
		local hitHumanoid = rayResult.Instance.Parent:FindFirstChild("Humanoid")
		if hitHumanoid and hitHumanoid.Parent ~= self.Character then
			hitHumanoid:TakeDamage(config.Damage / config.Pellets)
		end
	end
end

function Shotgun:Reload()
	if self.IsReloading or self.TotalAmmo <= 0 then return false end
	self.IsReloading = true
	print("🔄 SHOTGUN: Reloading...")
	wait(SHOTGUN_CONFIG.ReloadTime)
	local ammoToReload = math.min(SHOTGUN_CONFIG.MagazineCapacity - self.CurrentAmmo, self.TotalAmmo)
	self.CurrentAmmo = self.CurrentAmmo + ammoToReload
	self.TotalAmmo = self.TotalAmmo - ammoToReload
	self.IsReloading = false
	print("✓ Shotgun Reload bitti!")
	return true
end

-- ==================== SMG (UZI) ====================
local SMG = {}
SMG.__index = SMG

local SMG_CONFIG = {
	Name = "SMG (Uzi)",
	Damage = 18,
	MagazineCapacity = 25,
	CurrentAmmo = 25,
	TotalAmmo = 250,
	FireRate = 0.05,
	ReloadTime = 1.8,
	Range = 80,
	FireMode = "RapidFire"
}

function SMG.new(player)
	local self = setmetatable({}, SMG)
	self.Player = player
	self.Character = player.Character
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.RootPart = self.Character:WaitForChild("HumanoidRootPart")
	self.CurrentAmmo = SMG_CONFIG.CurrentAmmo
	self.TotalAmmo = SMG_CONFIG.TotalAmmo
	self.IsReloading = false
	self.LastFireTime = 0
	self.IsFiring = false
	return self
end

function SMG:Fire(targetPosition, duration)
	local startTime = tick()
	duration = duration or 0.3
	self.IsFiring = true
	
	while tick() - startTime < duration and self.IsFiring do
		local currentTime = tick()
		if currentTime - self.LastFireTime < SMG_CONFIG.FireRate then
			wait(SMG_CONFIG.FireRate / 2)
			continue
		end
		if self.CurrentAmmo <= 0 then break end
		if self.IsReloading then break end
		
		self.CurrentAmmo = self.CurrentAmmo - 1
		self.LastFireTime = currentTime
		print("🔫 SMG: PEW-PEW-PEW! Mermi: " .. self.CurrentAmmo .. "/" .. SMG_CONFIG.MagazineCapacity)
		self:CreateProjectile(targetPosition, SMG_CONFIG)
		
		if self.CurrentAmmo == 0 and self.TotalAmmo > 0 then
			self:Reload()
			break
		end
		wait(SMG_CONFIG.FireRate)
	end
	self.IsFiring = false
end

function SMG:CreateProjectile(targetPosition, config)
	local shootOrigin = self.RootPart.Position + Vector3.new(0, 1.5, 0)
	local shootDirection = (targetPosition - shootOrigin).Unit
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
	raycastParams.FilterDescendantsInstances = {self.Character}
	local rayResult = workspace:Raycast(shootOrigin, shootDirection * config.Range, raycastParams)
	
	if rayResult then
		local hitHumanoid = rayResult.Instance.Parent:FindFirstChild("Humanoid")
		if hitHumanoid and hitHumanoid.Parent ~= self.Character then
			hitHumanoid:TakeDamage(config.Damage)
		end
	end
end

function SMG:Reload()
	if self.IsReloading or self.TotalAmmo <= 0 then return false end
	self.IsReloading = true
	print("🔄 SMG: Reloading...")
	wait(SMG_CONFIG.ReloadTime)
	local ammoToReload = math.min(SMG_CONFIG.MagazineCapacity - self.CurrentAmmo, self.TotalAmmo)
	self.CurrentAmmo = self.CurrentAmmo + ammoToReload
	self.TotalAmmo = self.TotalAmmo - ammoToReload
	self.IsReloading = false
	print("✓ SMG Reload bitti!")
	return true
end

function SMG:StopFire()
	self.IsFiring = false
end

-- ==================== GRENADE LAUNCHER ====================
local GrenadeLauncher = {}
GrenadeLauncher.__index = GrenadeLauncher

local GL_CONFIG = {
	Name = "Grenade Launcher",
	Damage = 80,
	ExplosionRadius = 40,
	MagazineCapacity = 6,
	CurrentAmmo = 6,
	TotalAmmo = 30,
	FireRate = 1.2,
	ReloadTime = 3.5,
	Range = 200
}

function GrenadeLauncher.new(player)
	local self = setmetatable({}, GrenadeLauncher)
	self.Player = player
	self.Character = player.Character
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.RootPart = self.Character:WaitForChild("HumanoidRootPart")
	self.CurrentAmmo = GL_CONFIG.CurrentAmmo
	self.TotalAmmo = GL_CONFIG.TotalAmmo
	self.IsReloading = false
	self.LastFireTime = 0
	return self
end

function GrenadeLauncher:Fire(targetPosition)
	local currentTime = tick()
	if currentTime - self.LastFireTime < GL_CONFIG.FireRate then return false end
	if self.CurrentAmmo <= 0 then print("Grenade bitti!") return false end
	if self.IsReloading then return false end
	
	self.CurrentAmmo = self.CurrentAmmo - 1
	self.LastFireTime = currentTime
	print("💣 GRENADE LAUNCHER: BOOOM! Mermi: " .. self.CurrentAmmo .. "/" .. GL_CONFIG.MagazineCapacity)
	
	self:CreateGrenade(targetPosition)
	
	if self.CurrentAmmo == 0 and self.TotalAmmo > 0 then
		self:Reload()
	end
	return true
end

function GrenadeLauncher:CreateGrenade(targetPosition)
	local shootOrigin = self.RootPart.Position + Vector3.new(0, 1.5, 0)
	local shootDirection = (targetPosition - shootOrigin).Unit
	
	-- Grenadeı hedefle ulaştır (simüle)
	wait(1.5) -- Uçuş süresi
	
	-- Patlama
	print("💥 EXPLOSION! Yarıçap: " .. GL_CONFIG.ExplosionRadius)
	
	local charactersNearby = workspace:FindPartBoundsInRadius(targetPosition, GL_CONFIG.ExplosionRadius)
	for _, part in pairs(charactersNearby) do
		local hitHumanoid = part.Parent:FindFirstChild("Humanoid")
		if hitHumanoid and hitHumanoid.Parent ~= self.Character then
			hitHumanoid:TakeDamage(GL_CONFIG.Damage)
			print("✓ Patlama hasarı: " .. GL_CONFIG.Damage)
		end
	end
end

function GrenadeLauncher:Reload()
	if self.IsReloading or self.TotalAmmo <= 0 then return false end
	self.IsReloading = true
	print("🔄 GRENADE LAUNCHER: Reloading...")
	wait(GL_CONFIG.ReloadTime)
	local ammoToReload = math.min(GL_CONFIG.MagazineCapacity - self.CurrentAmmo, self.TotalAmmo)
	self.CurrentAmmo = self.CurrentAmmo + ammoToReload
	self.TotalAmmo = self.TotalAmmo - ammoToReload
	self.IsReloading = false
	print("✓ GL Reload bitti!")
	return true
end

-- ==================== WEAPON SYSTEM ====================
WeaponSystem.Glock19 = Glock19
WeaponSystem.M16 = M16
WeaponSystem.Sniper = Sniper
WeaponSystem.Shotgun = Shotgun
WeaponSystem.SMG = SMG
WeaponSystem.GrenadeLauncher = GrenadeLauncher

-- Kullanım Örneği
function WeaponSystem.TestAllWeapons(player)
	print("🎮 === TÜM SİLAHLAR TEST EDİLİYOR === 🎮")
	
	local glock = Glock19.new(player)
	glock:Fire(player.Character.HumanoidRootPart.Position + Vector3.new(10, 0, 0))
	
	local m16 = M16.new(player)
	m16:Fire(player.Character.HumanoidRootPart.Position + Vector3.new(10, 0, 0), 0.3)
	
	local sniper = Sniper.new(player)
	sniper:Fire(player.Character.HumanoidRootPart.Position + Vector3.new(50, 0, 0))
	
	local shotgun = Shotgun.new(player)
	shotgun:Fire(player.Character.HumanoidRootPart.Position + Vector3.new(10, 0, 0))
	
	local smg = SMG.new(player)
	smg:Fire(player.Character.HumanoidRootPart.Position + Vector3.new(10, 0, 0), 0.2)
	
	print("✓ Test tamamlandı!")
end

return WeaponSystem