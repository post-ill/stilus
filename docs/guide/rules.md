---
icon: lucide/ruler
---

# Rules

**stilus.rule** takes any Roblox selector and returns a function that accepts the rule body. Each rule generates a `StyleRule`; nested rules generate child `StyleRule` instances.

## Class, name, and tag selectors

- `Frame` matches every `Frame`.
- `#Sidebar` matches the instance named `Sidebar`.
- `.Card` matches every instance tagged `Card`.

```luau
sheet "component" {
	rule "Frame" {
		BackgroundColor3 = Color3.fromRGB(28, 28, 32),
		BorderSizePixel = 0,
	},

	rule "#Sidebar" {
		BackgroundColor3 = Color3.fromRGB(38, 38, 44),
	},

	rule ".Card" {
		BackgroundColor3 = Color3.fromRGB(28, 28, 32),
	},
}
```

## Grouping

Separate selectors with a comma to apply one block to several classes.

```luau
rule "ImageLabel, VideoFrame, TextLabel" {
	BackgroundTransparency = 1,
}
```

## Combinators

- `>` matches direct children.
- `>>` matches descendants.

```luau
rule "#Sidebar > TextButton" {
	BackgroundColor3 = Color3.fromRGB(48, 48, 56),
}

rule "#Sidebar >> TextLabel" {
	TextColor3 = Color3.fromRGB(150, 150, 162),
}
```

## Nesting

Nested rules are relative to their parent. They merge into the parent selector, so `rule "> TextLabel"` inside `rule "Frame"` becomes `Frame > TextLabel`.

```luau
rule "Frame" {
	BackgroundColor3 = Color3.fromRGB(28, 28, 32),
	BorderSizePixel = 0,

	rule "> TextLabel" {
		TextColor3 = Color3.fromRGB(238, 238, 242),

		rule ":Hover" {
			TextColor3 = Color3.fromRGB(84, 160, 255),
		},
	},

	rule ">> ImageLabel" {
		BackgroundTransparency = 1,
	},
}
```

## Pseudo-instances

Use `::` to target a `UIComponent` attached to the matched `GuiObject`. The property block belongs to that component.

```luau
rule "Frame::UICorner" {
	CornerRadius = UDim.new(0, 12),
}

rule "Frame::UIStroke" {
	Color = Color3.fromRGB(60, 60, 68),
	Thickness = 1,
}

rule "Frame::UIListLayout" {
	FillDirection = Enum.FillDirection.Vertical,
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}

rule "TextLabel::UIGradient" {
	Color = ColorSequence.new(Color3.fromRGB(238, 238, 242)),
	Transparency = NumberSequence.new(0),
}
```

Pseudo-instances nest like any other selector. These merge into `Frame::UICorner` and `Frame::UIStroke`:

```luau
rule "Frame" {
	BackgroundColor3 = Color3.fromRGB(28, 28, 32),

	rule "::UICorner" {
		CornerRadius = UDim.new(0, 12),
	},

	rule "::UIStroke" {
		Color = Color3.fromRGB(60, 60, 68),
		Thickness = 1,
	},
}
```

## States

State selectors such as `:Hover`, `:Press`, and `:NonInteractable` match a `GuiObject` while that state is active.

```luau
rule "TextButton" {
	BackgroundColor3 = Color3.fromRGB(45, 45, 52),
	TextColor3 = Color3.fromRGB(235, 235, 240),

	rule ":Hover" {
		BackgroundColor3 = Color3.fromRGB(70, 70, 82),
	},

	rule ":Press" {
		BackgroundColor3 = Color3.fromRGB(84, 160, 255),
		TextColor3 = Color3.fromRGB(24, 24, 28),
	},

	rule ":NonInteractable" {
		BackgroundTransparency = 0.5,
		TextTransparency = 0.5,
	},
}
```

## Queries

Queries are conditional selectors. Built-in ones need no setup:

```luau
rule "@ViewportDisplaySizeSmall TextLabel" {
	TextSize = 14,
}

rule "@PreferredInputTouch TextButton" {
	Size = UDim2.fromOffset(48, 48),
}
```

Custom queries are declared with `::StyleQuery #Name` and reused with `@Name`. The global style defines the query once per element type and reuses `@Name` from separate rules:

```luau
rule "Frame" {
	rule "::StyleQuery #Wide" {
		MinSize = Vector2.new(480, 0),
	},
}

rule "TextLabel" {
	rule "::StyleQuery #Wide" {
		MinSize = Vector2.new(360, 0),
	},
}

rule "@Wide Frame" {
	BackgroundColor3 = Color3.fromRGB(40, 40, 48),
}

rule "@Wide TextLabel" {
	TextSize = 18,
}
```

Each element measures itself, so the same `Wide` name can mean different thresholds on different components.

The selector-first style keeps the definition and its main usage together. A `@Name` rule nested under a rule is scoped to that rule's element:

```luau
rule "Frame" {
	rule "::StyleQuery #Wide" {
		MinSize = Vector2.new(480, 0),
	},

	rule "@Wide" {
		Padding = UDim.new(0, 16),
	},
}
```
