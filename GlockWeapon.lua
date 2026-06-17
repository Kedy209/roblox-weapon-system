-- Roblox Glock 19 Silah Sistemi
-- Türk Asker Kamp Oyunu İçin

local Glock19 = {}
Glock19.__index = Glock19

-- Silah Ayarları
local WEAPON_CONFIG = {
	Name = "Glock 19",
	Damage = 25,
	MagazineCapacity = 15,
	CurrentAmmo = 15,
	TotalAmmo = 100,
	FireRate = 0.1, -- Saniye cinsinden
	ReloadTime = 2,
	Range = 100,
	Accuracy = 0.95
}

-- Yeni Glock 19 silahı oluştur
function Glock19.new(player)
	local self = setmetatable({}, Glock19)
	self.Player = player
	self.Character = player.Character
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.RootPart = self.Character:WaitForChild("HumanoidRootPart")
	
	self.CurrentAmmo = WEAPON_CONFIG.CurrentAmmo
	self.TotalAmmo = WEAPON_CONFIG.TotalAmmo
	self.IsReloading = false
	self.CanFire = true
	self.LastFireTime = 0
	
	return self
end

-- Ateş et
function Glock19:Fire(targetPosition)
	local currentTime = tick()
	
	-- Fire rate kontrolü
	if currentTime - self.LastFireTime < WEAPON_CONFIG.FireRate then
		return false
	end
	
	-- Mermi kontrolü
	if self.CurrentAmmo <= 0 then
		print("Mermi bitti! Reload yap!")
		return false
	end
	
	-- Reload kontrolü
	if self.IsReloading then
		print("Yeniden yükleniyor...")
		return false
	end
	
	-- Ateş et
	self.CurrentAmmo = self.CurrentAmmo - 1
	self.LastFireTime = currentTime
	
	print("BANG! Mermi: " .. self.CurrentAmmo .. "/" .. WEAPON_CONFIG.MagazineCapacity)
	
	-- Raycast ile ateş yönünü belirle
	self:CreateProjectile(targetPosition)
	
	-- Reload gerekiyorsa otomatik olarak yap
	if self.CurrentAmmo == 0 and self.TotalAmmo > 0 then
		self:Reload()
	end
	
	return true
end

-- Mermi oluştur (Raycast)
function Glock19:CreateProjectile(targetPosition)
	local shootOrigin = self.RootPart.Position + Vector3.new(0, 1.5, 0)
	local shootDirection = (targetPosition - shootOrigin).Unit
	
	-- Raycast parametreleri
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
	raycastParams.FilterDescendantsInstances = {self.Character}
	
	-- Raycast yap
	local rayResult = workspace:Raycast(shootOrigin, shootDirection * WEAPON_CONFIG.Range, raycastParams)
	
	if rayResult then
		local hitPart = rayResult.Instance
		local hitHumanoid = hitPart.Parent:FindFirstChild("Humanoid")
		
		if hitHumanoid and hitHumanoid.Parent ~= self.Character then
			-- Hasar ver
			hitHumanoid:TakeDamage(WEAPON_CONFIG.Damage)
			print("Vuruldu! Hasar: " .. WEAPON_CONFIG.Damage)
		else
			print("Duvar vuruldu!")
		end
	end
end

-- Reload (Yeniden Yükle)
function Glock19:Reload()
	if self.IsReloading then
		return false
	end
	
	if self.TotalAmmo <= 0 then
		print("Toplam mermi yok!")
		return false
	end
	
	self.IsReloading = true
	print("Reloading... (" .. WEAPON_CONFIG.ReloadTime .. " saniye)")
	
	wait(WEAPON_CONFIG.ReloadTime)
	
	-- Reloadden sonra mermi hesapla
	local ammoToReload = math.min(WEAPON_CONFIG.MagazineCapacity - self.CurrentAmmo, self.TotalAmmo)
	self.CurrentAmmo = self.CurrentAmmo + ammoToReload
	self.TotalAmmo = self.TotalAmmo - ammoToReload
	
	self.IsReloading = false
	print("Reload tamamlandı! Mermi: " .. self.CurrentAmmo .. "/" .. WEAPON_CONFIG.MagazineCapacity .. " (Kalan: " .. self.TotalAmmo .. ")")
	
	return true
end

-- Silah bilgisini göster
function Glock19:GetInfo()
	return {
		Name = WEAPON_CONFIG.Name,
		CurrentAmmo = self.CurrentAmmo,
		MagazineCapacity = WEAPON_CONFIG.MagazineCapacity,
		TotalAmmo = self.TotalAmmo,
		Damage = WEAPON_CONFIG.Damage,
		FireRate = WEAPON_CONFIG.FireRate,
		IsReloading = self.IsReloading
	}
end

-- Silah kullanma örneği (Test)
local function TestWeapon()
	local players = game:GetService("Players"):GetPlayers()
	if #players > 0 then
		local player = players[1]
		if player.Character then
			local glock = Glock19.new(player)
			
			-- Test ateşi
			for i = 1, 5 do
				glock:Fire(player.Character.HumanoidRootPart.Position + Vector3.new(10, 0, 0))
				wait(0.2)
			end
			
			-- Silah bilgisini yazdır
			local info = glock:GetInfo()
			print("Silah Bilgisi:", info)
		end
	end
end

-- Modülü return et
return Glock19