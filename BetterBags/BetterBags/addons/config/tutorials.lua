--[[
Based on the BetterBags addon by João Cardoso
Modified for BetterBags integration
--]]

local Tutorials = BetterBags:NewModule('Tutorials', 'CustomTutorials-2.1')
local L = LibStub('AceLocale-3.0'):GetLocale('Scrap')

function Tutorials:OnLoad()
	self:Register()
	self:TriggerTutorial(1)
end

function Tutorials:Register()
	self:RegisterTutorials {
		savedvariable = BetterBags.sets,
		key = 'tutorial',
		title = 'BetterBags',

		{
			text = L.Tutorial_Welcome,
			image = 'Interface/Addons/BetterBags/art/BetterBags-big',
			imageW = 128, imageH = 128,
			point = 'CENTER',
		},
		{
			text = L.Tutorial_Button,
			image = 'Interface/Addons/BetterBags/art/tutorial-button',
			point = 'TOPLEFT', relPoint = 'TOPRIGHT',
			shineTop = 5, shineBottom = -5,
			shineRight = 5, shineLeft = -5,
			shine = BetterBags.Merchant,
			anchor = MerchantFrame,
			y = -16,
		},
		{
			text = L.Tutorial_Drag,
			image = 'Interface/Addons/BetterBags/art/tutorial-drag',
			point = 'BOTTOMRIGHT', relPoint = 'BOTTOMRIGHT',
			anchor = MainMenuBarBackpackButton,
			shine = MainMenuBarBackpackButton,
			shineTop = 6, shineBottom = -6,
			shineRight = 6, shineLeft = -6,
			x = -150, y = 45,
		},
		{
			text = L.Tutorial_Visualizer,
			image = 'Interface/Addons/BetterBags/art/tutorial-visualizer',
			shineRight = -2, shineLeft = 2, shineTop = 6,
			point = 'TOPLEFT', relPoint = 'TOPRIGHT',
			shine = BetterBags.Visualizer and BetterBags.Visualizer.ParentTab,
			anchor = MerchantFrame,
			y = -16,
		},
		{
			text = L.Tutorial_Bye,
			image = 'Interface/Addons/BetterBags/art/BetterBags-big',
			imageW = 128, imageH = 128,
			point = 'CENTER',
		}
	}
end

function Tutorials:Start()
	self:Register()
	self:TriggerTutorial(5)
end

function Tutorials:Restart()
	self:Register()
	self:ResetTutorials()
	self:TriggerTutorial(1)
end