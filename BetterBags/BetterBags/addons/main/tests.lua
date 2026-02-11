local Tests = WoWUnit and WoWUnit('BetterBags')
if not Tests then return end
local Replace, IsFalse = WoWUnit.Replace, WoWUnit.IsFalse

local function NotJunk(id)
	Replace(BetterBags, 'junk', BetterBags.BaseList.__index)
	Replace(BetterBags, 'charsets', {consumable = true, equip = true, auto={}})

	return IsFalse(BetterBags:IsJunk(id))
end

function Tests:GrayShoulders()
	NotJunk(1769)
end

function Tests:ChefHat()
	NotJunk(46349)
end

function Tests:Fishing()
	NotJunk(33820)
	NotJunk(19969)
end

function Tests:VanityUsable()
	NotJunk(50471)
end
