---
icon: lucide/palette
---

# Tokens

**stilus.tokens** sets attributes on the generated sheet. Token names and values are free-form. It must be the first declaration after any derives, and there can only be one.

## A small palette

```luau
sheet "palette" {
	tokens {
		Background = Color3.fromRGB(24, 24, 28),
		Surface = Color3.fromRGB(34, 34, 40),
		Text = Color3.fromRGB(238, 238, 242),
		TextMuted = Color3.fromRGB(150, 150, 162),
		Accent = Color3.fromRGB(84, 160, 255),
	},

	rule "Frame" {
		BackgroundColor3 = "$Background",
		BorderSizePixel = 0,
	},

	rule ".Surface" {
		BackgroundColor3 = "$Surface",
	},

	rule "TextLabel" {
		BackgroundTransparency = 1,
		TextColor3 = "$Text",
	},
}
```

## More than colors

Tokens can hold any value a property accepts, including numbers, `UDim2`, and `TweenInfo`.

```luau
sheet "sizes" {
	tokens {
		BodyTextSize = 14,
		ButtonSize = UDim2.fromOffset(160, 40),
		Fast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	},

	rule "TextLabel" {
		TextSize = "$BodyTextSize",
	},

	rule "TextButton" {
		Size = "$ButtonSize",
	},
}
```

## Reusing tokens in nested rules

The same token can be referenced from any rule in the sheet, including nested ones.

```luau
sheet "content" {
	tokens {
		Text = Color3.fromRGB(238, 238, 242),
		TextMuted = Color3.fromRGB(150, 150, 162),
		Slow = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	},

	rule "TextLabel" {
		TextColor3 = "$Text",

		transition {
			TextColor3 = "$Slow",
		},

		rule ">> .Muted" {
			TextColor3 = "$TextMuted",
		},
	},
}
```

## Tokens in transitions

Transition values accept tokens too, so hover and press timings stay consistent.

```luau
sheet "buttons" {
	tokens {
		Surface = Color3.fromRGB(34, 34, 40),
		SurfaceHover = Color3.fromRGB(48, 48, 56),
		Accent = Color3.fromRGB(84, 160, 255),
		Fast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	},

	rule "TextButton" {
		BackgroundColor3 = "$Surface",
		BorderSizePixel = 0,

		transition {
			BackgroundColor3 = "$Fast",
		},

		rule ":Hover" {
			BackgroundColor3 = "$SurfaceHover",
		},

		rule ":Press" {
			BackgroundColor3 = "$Accent",
		},
	},
}
```

A token reference is always a string beginning with `$`. Token names never include the `$`.
