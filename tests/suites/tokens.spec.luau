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
		test("accepts tokens as the first sheet declaration", function()
			expect(function()
				sheet "TokensFirst" {
					tokens {
						BackgroundColor3 = Color3.fromRGB(255, 0, 0),
					},
				}
			end).never_fails()
		end)

		test("rejects tokens that are not the first declaration", function()
			expect(function()
				sheet "TokensNotFirst" {
					rule ".Frame" {},
					tokens {},
				}
			end).fails_with("tokens must be the first")
		end)

		test("rejects tokens inside a rule", function()
			expect(function()
				sheet "TokensInRule" {
					rule ".Frame" {
						tokens {},
					},
				}
			end).fails_with("tokens is not a direct child")
		end)

		test("rejects more than one token list", function()
			expect(function()
				sheet "TwoTokenLists" {
					tokens {},
					tokens {},
				}
			end).fails_with("tokens must be the first")
		end)

		test("rejects a rule inside tokens", function()
			expect(function()
				sheet "RuleInTokens" {
					tokens {
						rule ".Frame" {},
					},
				}
			end).fails_with("rule is not allowed inside tokens")
		end)

		test("rejects a transition inside tokens", function()
			expect(function()
				sheet "TransitionInTokens" {
					tokens {
						transition {
							BackgroundColor3 = TweenInfo.new(1),
						},
					},
				}
			end).fails_with("transition is not allowed inside tokens")
		end)

		test("accepts arbitrary token names", function()
			expect(function()
				sheet "ArbitraryTokens" {
					tokens {
						FrameColor = Color3.fromRGB(255, 0, 0),
						CornerRadius = 8,
					},
				}
			end).never_fails()
		end)
	end)

	describe("instances", function()
		test("writes tokens to the sheet attributes", function()
			const styleSheet = sheet "TokenAttributes" {
				tokens {
					FrameColor = Color3.fromRGB(255, 0, 0),
					CornerRadius = 0.25,
				},
			}

			expect(styleSheet:IsA("StyleSheet")).is_true()

			const attributes = styleSheet:GetAttributes()
			expect(attributes.FrameColor).is(Color3.fromRGB(255, 0, 0))
			expect(attributes.CornerRadius).is(0.25)
		end)

		test("keeps token references on rule properties", function()
			const styleSheet = sheet "TokenRuleReference" {
				tokens {
					FrameColor = Color3.fromRGB(255, 0, 0),
				},
				rule ".Frame" {
					BackgroundColor3 = "$FrameColor",
				},
			}

			const frame = findRule(styleSheet, ".Frame")
			expect(frame:GetProperty("BackgroundColor3")).is("$FrameColor")
		end)

		test("keeps token references on transitions", function()
			const styleSheet = sheet "TokenTransitionReference" {
				tokens {
					LinearTransition = TweenInfo.new(1),
				},
				rule ".Frame" {
					transition {
						BackgroundColor3 = "$LinearTransition",
					},
				},
			}

			const token = styleSheet:GetAttribute("LinearTransition")
			expect(typeof(token)).is("TweenInfo")
			expect(token.Time).is(1)

			const frame = findRule(styleSheet, ".Frame")
			expect(frame:GetPropertyTransitions().BackgroundColor3).is("$LinearTransition")
		end)
	end)
end
