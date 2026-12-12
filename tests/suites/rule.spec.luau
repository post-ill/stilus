--!nocheck
const stilus = require("@stilus")
const sheet, tokens, rule, transition = stilus.sheet, stilus.tokens, stilus.rule, stilus.transition

return function(t: typeof(require("../config")))
	const describe, test, expect = t.describe, t.test, t.expect

	local function findRule(parent: Instance, selector: string): StyleRule
		for _, child in parent:GetChildren() do
			if child:IsA("StyleRule") and child.Selector == selector then
				return child
			end
		end

		error(`expected a rule with selector '{selector}' under '{parent.Name}'`)
	end

	local function check_selectors(styleSheet: StyleSheet, selectors: { string })
		for _, selector in selectors do
			const styleRule = findRule(styleSheet, selector)
			expect(styleRule.Selector).is(selector)
			expect(styleRule.SelectorError).is("")
		end
	end

	describe("structure", function()
		test("accepts rules under the sheet and under another rule", function()
			expect(function()
				sheet "NestedRules" {
					rule ".Frame" {
						rule "TextLabel" {},
					},
				}
			end).never_fails()
		end)

		test("rejects an unknown declaration inside a rule", function()
			expect(function()
				sheet "UnknownRuleDecl" {
					rule ".Frame" {
						{ type = "nope" },
					},
				}
			end).fails_with("unknown declaration")
		end)

		test("rejects an unknown rule property", function()
			expect(function()
				sheet "UnknownRuleProperty" {
					rule ".Frame" {
						UnknownProperty = true,
					},
				}
			end).fails_with("unknown property")
		end)

		test("rejects unknown properties on pseudo-instances", function()
			expect(function()
				sheet "UnknownPseudoInstanceProperty" {
					rule "Frame::UICorner" {
						UnknownProperty = true,
					},
				}
			end).fails_with("unknown property")
		end)
	end)

	describe("instances", function()
		test("nests rules as StyleRule children", function()
			const styleSheet = sheet "NestedRulesInstances" {
				tokens {},
				rule ".Frame" {
					BackgroundColor3 = Color3.fromRGB(0, 0, 255),
					rule "TextLabel" {
						Text = "Nested",
					},
				},
				rule "TextLabel" {
					Text = "Top",
				},
			}

			const sheetChildren = styleSheet:GetChildren()
			expect(#sheetChildren).is(2)

			const frame = findRule(styleSheet, ".Frame")
			expect(frame:GetProperty("BackgroundColor3")).is(Color3.fromRGB(0, 0, 255))

			const frameChildren = frame:GetChildren()
			expect(#frameChildren).is(1)

			const nested = findRule(frame, "TextLabel")
			expect(nested:GetProperty("Text")).is("Nested")

			const top = findRule(styleSheet, "TextLabel")
			expect(top:GetProperty("Text")).is("Top")
		end)

		test("nests rules deeply and keeps siblings", function()
			const styleSheet = sheet "DeepNesting" {
				rule ".Frame" {
					rule ".ScrollingFrame" {
						rule "TextLabel" {},
						rule "ImageLabel" {},
					},
					rule ".TextButton" {},
				},
			}

			const frame = findRule(styleSheet, ".Frame")
			const frameChildren = frame:GetChildren()
			expect(#frameChildren).is(2)

			const scrollingFrame = findRule(frame, ".ScrollingFrame")
			const scrollingFrameChildren = scrollingFrame:GetChildren()
			expect(#scrollingFrameChildren).is(2)

			findRule(scrollingFrame, "TextLabel")
			findRule(scrollingFrame, "ImageLabel")
			findRule(frame, ".TextButton")
		end)

		test("applies properties, nested rules, and transitions together", function()
			const styleSheet = sheet "Combined" {
				rule ".Frame" {
					Text = "hello",
					BackgroundTransparency = 0.5,
					rule "TextLabel" {
						Text = "nested",
					},
					transition {
						BackgroundColor3 = TweenInfo.new(0.5),
						TextTransparency = TweenInfo.new(1),
					},
				},
			}

			const frame = findRule(styleSheet, ".Frame")
			expect(frame:GetProperty("Text")).is("hello")
			expect(frame:GetProperty("BackgroundTransparency")).is(0.5)

			const label = findRule(frame, "TextLabel")
			expect(label:GetProperty("Text")).is("nested")

			const transitions = frame:GetPropertyTransitions()
			expect(transitions.BackgroundColor3.Time).is(0.5)
			expect(transitions.TextTransparency.Time).is(1)
		end)
	end)

	describe("selectors", function()
		test("keeps class, tag, and name selectors", function()
			const styleSheet = sheet "SimpleSelectors" {
				rule "TextLabel" {},
				rule ".Card" {},
				rule "#Sidebar" {},
			}

			check_selectors(styleSheet, { "TextLabel", ".Card", "#Sidebar" })
		end)

		test("keeps selector lists", function()
			const selector = "ImageLabel, VideoFrame"
			const styleSheet = sheet "SelectorLists" {
				rule(selector) {
					BackgroundTransparency = 1,
				},
			}

			expect(findRule(styleSheet, selector):GetProperty("BackgroundTransparency")).is(1)
		end)

		test("keeps child and descendant combinators", function()
			const child = "#Sidebar > TextButton"
			const descendant = "#Sidebar >> TextLabel"
			const styleSheet = sheet "CombinatorSelectors" {
				rule(child) {},
				rule(descendant) {},
			}

			check_selectors(styleSheet, { child, descendant })
		end)

		test("keeps state selectors", function()
			const styleSheet = sheet "StateSelectors" {
				rule "ImageLabel:Hover" {},
				rule "TextButton:Press" {},
				rule "TextButton:NonInteractable" {},
			}

			check_selectors(styleSheet, {
				"ImageLabel:Hover",
				"TextButton:Press",
				"TextButton:NonInteractable",
			})
		end)

		test("keeps relative selectors in nested rules", function()
			const styleSheet = sheet "RelativeSelectors" {
				rule "Frame" {
					rule "> TextLabel" {
						rule ":Hover" {},
					},
					rule ">> ImageLabel" {},
					rule "::UIListLayout" {},
				},
			}

			const frame = findRule(styleSheet, "Frame")
			const child = findRule(frame, "> TextLabel")
			const hover = findRule(child, ":Hover")

			expect(frame.Parent).is(styleSheet)
			expect(child.Parent).is(frame)
			expect(hover.Parent).is(child)
			expect(findRule(frame, ">> ImageLabel").Parent).is(frame)
			expect(findRule(frame, "::UIListLayout").Parent).is(frame)
		end)

		test("keeps pseudo-instance selectors", function()
			const styleSheet = sheet "PseudoInstances" {
				rule "Frame::UICorner" {},
				rule "Frame.Card::UIStroke" {},
			}

			check_selectors(styleSheet, { "Frame::UICorner", "Frame.Card::UIStroke" })
		end)

		test("keeps built-in query selectors", function()
			const queries = {
				"@ViewportDisplaySizeSmall TextLabel",
				"@PreferredInputTouch TextButton",
				"@ReducedMotionEnabledTrue Frame",
			}
			const decls = {}

			for _, selector in queries do
				table.insert(decls, rule(selector) {})
			end

			const styleSheet = sheet "BuiltInQuerySelectors" { table.unpack(decls) }
			check_selectors(styleSheet, queries)
		end)

		test("keeps custom query and query-condition selectors", function()
			const condition = "::StyleQuery #WideContainer"
			const query = "@WideContainer Frame > TextButton"
			const styleSheet = sheet "CustomQuerySelectors" {
				rule "Frame" {
					rule(condition) {
						MinSize = Vector2.new(400, 0),
					},

					rule(query) {
						BackgroundColor3 = Color3.fromRGB(204, 0, 51),
					},
				},
			}

			const frame = findRule(styleSheet, "Frame")

			expect(findRule(frame, condition):GetProperty("MinSize")).is(Vector2.new(400, 0))
			expect(findRule(frame, query):GetProperty("BackgroundColor3")).is(Color3.fromRGB(204, 0, 51))
		end)

		test("accepts UIComponent properties on pseudo-instances", function()
			const radius = UDim.new(0, 12)
			const strokeColor = Color3.fromRGB(60, 60, 68)
			const gradientColor = ColorSequence.new(Color3.fromRGB(238, 238, 242))
			const gradientTransparency = NumberSequence.new(0)
			const styleSheet = sheet "PseudoInstanceProperties" {
				rule "Frame::UICorner" {
					CornerRadius = radius,
				},
				rule "Frame::UIStroke" {
					Color = strokeColor,
					Thickness = 1,
				},
				rule "Frame" {
					rule "::UIListLayout" {
						FillDirection = Enum.FillDirection.Vertical,
						Padding = UDim.new(0, 8),
						SortOrder = Enum.SortOrder.LayoutOrder,
					},
				},
				rule "TextLabel::UIGradient" {
					Color = gradientColor,
					Transparency = gradientTransparency,
				},
			}

			expect(findRule(styleSheet, "Frame::UICorner"):GetProperty("CornerRadius")).is(radius)

			const stroke = findRule(styleSheet, "Frame::UIStroke")
			expect(stroke:GetProperty("Color")).is(strokeColor)
			expect(stroke:GetProperty("Thickness")).is(1)

			const frame = findRule(styleSheet, "Frame")
			const layout = findRule(frame, "::UIListLayout")
			expect(layout:GetProperty("FillDirection")).is(Enum.FillDirection.Vertical)
			expect(layout:GetProperty("Padding")).is(UDim.new(0, 8))
			expect(layout:GetProperty("SortOrder")).is(Enum.SortOrder.LayoutOrder)

			const gradient = findRule(styleSheet, "TextLabel::UIGradient")
			expect(gradient:GetProperty("Color")).is(gradientColor)
			expect(gradient:GetProperty("Transparency")).is(gradientTransparency)
		end)

		test("accepts union-typed UIComponent properties", function()
			const gradientOffset = Vector2.new(0.5, 0.25)
			const gradientTransparency = NumberSequence.new(0.25)
			const shadowOffset = UDim2.fromOffset(4, 6)
			const styleSheet = sheet "UIComponentUnionProperties" {
				rule "Frame::UIGradient" {
					Offset = gradientOffset,
					Transparency = gradientTransparency,
				},
				rule "Frame::UIShadow" {
					Offset = shadowOffset,
					Transparency = 0.25,
				},
				rule "Frame::UIListLayout" {
					Padding = UDim.new(0, 4),
				},
				rule "Frame::UITableLayout" {
					Padding = UDim2.fromOffset(4, 4),
				},
			}

			const gradient = findRule(styleSheet, "Frame::UIGradient")
			expect(gradient:GetProperty("Offset")).is(gradientOffset)
			expect(gradient:GetProperty("Transparency")).is(gradientTransparency)

			const shadow = findRule(styleSheet, "Frame::UIShadow")
			expect(shadow:GetProperty("Offset")).is(shadowOffset)
			expect(shadow:GetProperty("Transparency")).is(0.25)

			expect(findRule(styleSheet, "Frame::UIListLayout"):GetProperty("Padding")).is(UDim.new(0, 4))
			expect(findRule(styleSheet, "Frame::UITableLayout"):GetProperty("Padding")).is(UDim2.fromOffset(4, 4))
		end)
	end)
end
