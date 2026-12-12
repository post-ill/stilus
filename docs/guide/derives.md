---
icon: lucide/layers
---

# Derives

**stilus.derive** layers one sheet over another. It returns a `StyleDerive` instance, and the base must already be a `StyleSheet`. Derives must come before **stilus.tokens** and rules; an optional priority decides which derive wins, with higher values taking precedence and derives applied from least to most specific.

## Layering a base sheet

The base sheet owns tokens and its default rules. The deriving sheet only adds what changes.

```luau
local base = require(path.to.base)

return sheet "component" {
	derive(base),

	rule ".Highlighted" {
		BackgroundColor3 = Color3.fromRGB(80, 80, 80),
	},
}
```

A derive can also come from another module's exported sheet, which is how a theme is usually shared.

## Multiple derives and priority

A sheet can derive any number of others. Lower priority is applied first, so higher-priority derives win conflicts.

```luau
local base = require(path.to.base)
local panels = require(path.to.panels)
local buttons = require(path.to.buttons)
local compact = require(path.to.compact)
local spacious = require(path.to.spacious)

return sheet "app" {
	derive(base),
	derive(panels),
	derive(buttons),
	derive(compact, 5),
	derive(spacious, 10),
}
```

In this example, both `compact` and `spacious` set `.Panel` size. `spacious` has the higher priority, so it wins.

## Switching themes at runtime

Because derives are plain instances, switching themes is just assigning another sheet to the derive:

```luau
local light = sheet "Light" {
	tokens {
		Background = Color3.fromRGB(245, 245, 245),
		Text = Color3.fromRGB(20, 20, 20),
	},
}

local dark = sheet "Dark" {
	tokens {
		Background = Color3.fromRGB(20, 20, 20),
		Text = Color3.fromRGB(240, 240, 240),
	},
}

local theme = derive(light)

sheet "App" {
	theme,

	rule "Frame" {
		BackgroundColor3 = "$Background",
	},

	rule "TextLabel" {
		TextColor3 = "$Text",
	},
}

theme.StyleSheet = dark
```

The `App` sheet keeps its rules; only the tokens resolved through `theme` change.
