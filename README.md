# stilus

[![CI](https://github.com/post-ill/stilus/actions/workflows/ci.yml/badge.svg)](https://github.com/post-ill/stilus/actions/workflows/ci.yml)
[![Wally](https://img.shields.io/badge/wally-post--ill%2Fstilus-blue)](https://wally.run/package/post-ill/stilus)

**stilus** is a small declarative library for styling Roblox UI components.

_Visit the [full documentation](https://post-ill.github.io/stilus) for guides, examples, and the complete API._

## Features

- **CSS-like rules** — nested rules, combinators, state selectors, grouping, and `@` query conditions.
- **Native Roblox styling** — declarations map directly to `StyleSheet`, `StyleRule`, `StyleDerive`, token attributes, and property transitions. Apply sheets with a standard `StyleLink`.
- **Fully typed** — rule and transition properties autocomplete and type-check against Roblox instance properties, with `$Token` strings accepted anywhere.
- **Themable** — layer sheets with **stilus.derive** and priorities, then switch themes at runtime by assigning a different `StyleSheet`.
- **UI-library agnostic** — returns plain Roblox instances, so it works with any UI framework, such as react-lua, vide, fusion, or none at all!
- **Dependency-free** — a small module with no runtime dependencies.

## Installation

Add the shared dependency to your `wally.toml`:

```toml
[dependencies]
stilus = "post-ill/stilus@0.1.0"
```

Then run `wally install`.

## Overview

**stilus.sheet** is the entry point. It returns the generated `StyleSheet`, which you apply with a `StyleLink`.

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

Declarations map directly to Roblox styling: selectors (including `@` queries), `$Token` references, nested rules, and property transitions. See [here](https://create.roblox.com/docs/ui/styling) for more about Roblox UI Styling.

## Inspiration and more

- [vide](https://github.com/centau/vide) — a reactive Luau library for creating UI, and the main inspiration for stilus's declarative **stilus.sheet** and **stilus.rule** tables.
- [LuauCSS](https://github.com/BitwiseAndrea/luau-css/) — _a declarative stylesheet helper for RobloxUI._ Even though I made **stilus** independently, there are many coincidences between the two.
  It has some unique features like built-in themes and a very ingenious way to write exact css-ish code:

```luau
Styling
    "Frame" {...}
    ".Button" {...}
    ".Button:Hover" {...}
```

_(yes, that's pure luau)_

## Worth mentioning tooling

- [larvae](https://larvae-luau.github.io): All-in-one luau preprocessor, format and lint tool, used in this project. One of its many niceties: you can turn this:

```luau
local util = require("@game/ReplicatedStorage/shared/util")
local feature = require("@game/ServerScriptService/server/feature")
```

to this:

```luau
local util = require("@shared/util")
local feature = require("@server/feature")
```

So you should definitely take a look to their [repository](https://github.com/larvae-luau/larvae) or [docs](https://larvae-luau.github.io/docs) if you're interested. ;)

## Issues

Feel free to open an [issue](https://github.com/post-ill/stilus/issues) if you find a bug or want a feature you'd like to see!
