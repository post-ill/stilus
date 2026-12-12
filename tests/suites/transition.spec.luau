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

	describe("structure", function()
		test("accepts one transition in each rule", function()
			expect(function()
				sheet "OneTransition" {
					rule ".Frame" {
						transition {
							BackgroundColor3 = TweenInfo.new(1),
						},
					},
					rule "TextLabel" {
						transition {
							BackgroundTransparency = TweenInfo.new(1),
						},
					},
				}
			end).never_fails()
		end)

		test("rejects a transition outside a rule", function()
			expect(function()
				sheet "TransitionOutsideRule" {
					transition {
						BackgroundColor3 = TweenInfo.new(1),
					},
				}
			end).fails_with("transition must be inside a rule")
		end)

		test("rejects more than one transition in a rule", function()
			expect(function()
				sheet "TwoTransitions" {
					rule ".Frame" {
						transition {
							BackgroundColor3 = TweenInfo.new(1),
						},
						transition {
							BackgroundTransparency = TweenInfo.new(1),
						},
					},
				}
			end).fails_with("only one transition")
		end)

		test("rejects a rule inside a transition", function()
			expect(function()
				sheet "RuleInTransition" {
					rule ".Frame" {
						transition {
							rule "TextLabel" {},
						},
					},
				}
			end).fails_with("rule is not allowed inside a transition")
		end)

		test("rejects tokens inside a transition", function()
			expect(function()
				sheet "TokensInTransition" {
					rule ".Frame" {
						transition {
							tokens {},
						},
					},
				}
			end).fails_with("tokens is not allowed inside a transition")
		end)

		test("rejects transition properties that are not strings", function()
			expect(function()
				sheet "TransitionPropertyKey" {
					rule ".Frame" {
						transition {
							[1] = TweenInfo.new(1),
						},
					},
				}
			end).fails_with("transition properties must be strings")
		end)

		test("rejects transition values that are not TweenInfo or a token reference", function()
			expect(function()
				sheet "TransitionValue" {
					rule ".Frame" {
						transition {
							BackgroundColor3 = 1,
						},
					},
				}
			end).fails_with("must be TweenInfo or a token reference")
		end)

		test("rejects an unknown transition property", function()
			expect(function()
				sheet "UnknownTransitionProperty" {
					rule ".Frame" {
						transition {
							UnknownProperty = TweenInfo.new(1),
						},
					},
				}
			end).fails_with("unknown transition property")
		end)

		test("accepts an empty transition", function()
			expect(function()
				sheet "EmptyTransition" {
					rule ".Frame" {
						transition {},
					},
				}
			end).never_fails()
		end)
	end)

	describe("instances", function()
		test("writes transitions to the StyleRule", function()
			const styleSheet = sheet "RuleTransitions" {
				rule ".Frame" {
					transition {
						BackgroundColor3 = TweenInfo.new(1),
					},
				},
			}

			const frame = findRule(styleSheet, ".Frame")
			const tween = frame:GetPropertyTransitions().BackgroundColor3
			expect(tween.Time).is(1)
		end)

		test("keeps transitions isolated per rule", function()
			const styleSheet = sheet "IsolatedTransitions" {
				rule ".Frame" {
					transition {
						BackgroundColor3 = TweenInfo.new(1),
					},
				},
				rule "TextLabel" {
					transition {
						TextTransparency = TweenInfo.new(2),
					},
				},
			}

			const frameTransitions = findRule(styleSheet, ".Frame"):GetPropertyTransitions()
			expect(frameTransitions.BackgroundColor3.Time).is(1)
			expect(frameTransitions.TextTransparency).never_exists()

			const labelTransitions = findRule(styleSheet, "TextLabel"):GetPropertyTransitions()
			expect(labelTransitions.TextTransparency.Time).is(2)
			expect(labelTransitions.BackgroundColor3).never_exists()
		end)

		test("accepts an empty transition", function()
			const styleSheet = sheet "EmptyTransitionInstances" {
				rule ".Frame" {
					transition {},
				},
			}

			const frame = findRule(styleSheet, ".Frame")
			expect(next(frame:GetPropertyTransitions())).never_exists()
		end)
	end)
end
