---
icon: lucide/timer
---

# Transitions

**stilus.transition** sets the parent rule's property transitions. Values are `TweenInfo` or `$Token` references, and a rule can only contain one transition.

A transition animates a change that another rule causes, such as a state selector or a derived sheet. On its own, it has nothing to animate.

## Hover, press, and non-interactable states

```luau
rule "TextButton" {
	BackgroundColor3 = Color3.fromRGB(45, 45, 52),
	BackgroundTransparency = 0,
	TextColor3 = Color3.fromRGB(235, 235, 240),
	TextTransparency = 0,

	transition {
		BackgroundColor3 = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		BackgroundTransparency = TweenInfo.new(0.15),
		TextColor3 = TweenInfo.new(0.15),
		TextTransparency = TweenInfo.new(0.15),
	},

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

## Transitions on nested rules

Each rule owns its transitions, including nested ones. This animates an image inside a `Frame` when the image is hovered.

```luau
rule "Frame" {
	rule "> ImageLabel" {
		ImageTransparency = 1,

		transition {
			ImageTransparency = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		},

		rule ":Hover" {
			ImageTransparency = 0.7,
		},
	},
}
```

## Token transitions

A transition value can be a `$Token`, which keeps timing consistent across a sheet.

```luau
sheet "component" {
	tokens {
		Fast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Slow = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	},

	rule "TextButton" {
		BackgroundColor3 = Color3.fromRGB(45, 45, 52),

		transition {
			BackgroundColor3 = "$Fast",
			Size = "$Slow",
		},

		rule ":Hover" {
			BackgroundColor3 = Color3.fromRGB(70, 70, 82),
			Size = UDim2.fromOffset(168, 42),
		},
	},
}
```

## Animated properties

Transitions work with the animatable Roblox properties, such as `BackgroundColor3`, `BackgroundTransparency`, `TextColor3`, `TextTransparency`, `Size`, and `Rotation`.

```luau
rule "TextButton" {
	Size = UDim2.fromOffset(160, 40),
	Rotation = 0,

	transition {
		Size = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Rotation = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	},

	rule ":Press" {
		Size = UDim2.fromOffset(156, 36),
		Rotation = -1,
	},
}
```
