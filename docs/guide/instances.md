---
icon: lucide/box
---

# Instances

**stilus.sheet** produces a plain Roblox instance tree: one `StyleSheet`, tokens stored as its attributes, one `StyleRule` per rule, and one `StyleDerive` per derive. Nested rules become children of their parent rule, and transitions are stored on the rule itself rather than as child instances.

```luau
local stilus = require(path.to.stilus)
local base = require(path.to.base)
local sheet, tokens, rule, transition, derive = stilus.sheet, stilus.tokens, stilus.rule, stilus.transition, stilus.derive

return sheet "component" {
	derive(base),

	tokens {
		FrameColor = Color3.fromRGB(20, 20, 20),
		FrameHoverColor = Color3.fromRGB(36, 36, 36),
		QuickTransition = TweenInfo.new(0.2, Enum.EasingStyle.Quad),
	},

	rule "Frame" {
		BackgroundColor3 = "$FrameColor",

		rule ":Hover" {
			BackgroundColor3 = "$FrameHoverColor",
		},

		transition {
			BackgroundColor3 = "$QuickTransition",
		},

		rule "::StyleQuery #Wide" {
			MinSize = Vector2.new(480, 0),
		},

		rule "@Wide" {
			Padding = UDim.new(0, 16),
		},

		rule "> TextLabel" {
			TextColor3 = Color3.fromRGB(240, 240, 240),
		},
	},

	rule ".Highlighted" {
		BackgroundTransparency = 0.5,
	},
}
```

That is the whole sheet. Here is the same tree written directly with Roblox's styling instances:

```luau
local base = require(path.to.base)

local componentSheet = Instance.new("StyleSheet")
componentSheet:SetAttribute("FrameColor", Color3.fromRGB(20, 20, 20))
componentSheet:SetAttribute("FrameHoverColor", Color3.fromRGB(36, 36, 36))
componentSheet:SetAttribute("QuickTransition", TweenInfo.new(0.2, Enum.EasingStyle.Quad))

local themeDerive = Instance.new("StyleDerive")
themeDerive.StyleSheet = base
themeDerive.Priority = 0
themeDerive.Parent = componentSheet

do
	local frameRule = Instance.new("StyleRule")
	frameRule.Selector = "Frame"
	frameRule:SetProperties({
		BackgroundColor3 = "$FrameColor",
	})
	frameRule:SetPropertyTransitions({
		BackgroundColor3 = "$QuickTransition",
	})
	frameRule.Parent = componentSheet

	do
		local hoverRule = Instance.new("StyleRule")
		hoverRule.Selector = ":Hover"
		hoverRule:SetProperties({
			BackgroundColor3 = "$FrameHoverColor",
		})
		hoverRule.Parent = frameRule
	end

	do
		local wideQuery = Instance.new("StyleRule")
		wideQuery.Selector = "::StyleQuery #Wide"
		wideQuery:SetProperties({
			MinSize = Vector2.new(480, 0),
		})
		wideQuery.Parent = frameRule
	end

	do
		local wideRule = Instance.new("StyleRule")
		wideRule.Selector = "@Wide"
		wideRule:SetProperties({
			Padding = UDim.new(0, 16),
		})
		wideRule.Parent = frameRule
	end

	do
		local textRule = Instance.new("StyleRule")
		textRule.Selector = "> TextLabel"
		textRule:SetProperties({
			TextColor3 = Color3.fromRGB(240, 240, 240),
		})
		textRule.Parent = frameRule
	end
end

do
	local highlightedRule = Instance.new("StyleRule")
	highlightedRule.Selector = ".Highlighted"
	highlightedRule:SetProperties({
		BackgroundTransparency = 0.5,
	})
	highlightedRule.Parent = componentSheet
end
```

The sheet instance is named `{callerFullName}:{name}`, so every module can use the same name without collisions. Creating a sheet with an existing name replaces the previous instance, so re-running a module does not duplicate sheets.
