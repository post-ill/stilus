--!nocheck
const stilus = require("@stilus")
const sheet, tokens, rule, transition, derive =
	stilus.sheet,
	stilus.tokens,
	stilus.rule,
	stilus.transition,
	stilus.derive

return function(t: typeof(require("../config")))
	const describe, test, expect = t.describe, t.test, t.expect

	local function findDerives(parent: StyleSheet): { StyleDerive }
		const derives = {}

		for _, child in parent:GetChildren() do
			if child:IsA("StyleDerive") then
				table.insert(derives, child)
			end
		end

		return derives
	end

	describe("structure", function()
		test("accepts derives before tokens and rules", function()
			const base = sheet "BeforeBase" {}

			expect(function()
				sheet "BeforeSheet" {
					derive(base),
					derive(base, 2),
					tokens {},
					rule ".Frame" {},
				}
			end).never_fails()
		end)

		test("rejects a derive after tokens", function()
			const base = sheet "AfterTokensBase" {}

			expect(function()
				sheet "AfterTokensSheet" {
					tokens {},
					derive(base),
				}
			end).fails_with("derive must be before tokens and rules")
		end)

		test("rejects a derive after a rule", function()
			const base = sheet "AfterRuleBase" {}

			expect(function()
				sheet "AfterRuleSheet" {
					rule ".Frame" {},
					derive(base),
				}
			end).fails_with("derive must be before tokens and rules")
		end)

		test("rejects a sheet deriving from itself", function()
			const base = sheet "SelfDerive" {}

			expect(function()
				sheet "SelfDerive" {
					derive(base),
				}
			end).fails_with("cannot derive from itself")
		end)

		test("rejects a derive inside tokens", function()
			const base = sheet "InsideTokensBase" {}

			expect(function()
				sheet "InsideTokensSheet" {
					tokens {
						derive(base),
					},
				}
			end).fails_with("derive is not allowed inside tokens")
		end)

		test("rejects a derive inside a rule", function()
			const base = sheet "InsideRuleBase" {}

			expect(function()
				sheet "InsideRuleSheet" {
					rule ".Frame" {
						derive(base),
					},
				}
			end).fails_with("derive is not allowed inside a rule")
		end)

		test("rejects a derive inside a transition", function()
			const base = sheet "InsideTransitionBase" {}

			expect(function()
				sheet "InsideTransitionSheet" {
					rule ".Frame" {
						transition {
							derive(base),
						},
					},
				}
			end).fails_with("derive is not allowed inside a transition")
		end)

		test("rejects a non-StyleSheet base", function()
			expect(function()
				derive(Instance.new("Folder"))
			end).fails_with("derive base must be a StyleSheet")
		end)

		test("rejects a StyleDerive base", function()
			const base = sheet "StyleDeriveBase" {}
			const detached = derive(base)

			expect(function()
				derive(detached)
			end).fails_with("derive base must be a StyleSheet")
		end)

		test("uses the required sheet name in errors", function()
			const base = sheet "ErrorNameBase" {}

			expect(function()
				sheet "ErrorNameSheet" {
					tokens {},
					derive(base),
				}
			end).fails_with("in 'ErrorNameSheet' sheet")
		end)
	end)

	describe("instances", function()
		test("attaches a derive to the sheet", function()
			const base = sheet "AttachBase" {}
			const styleSheet = sheet "AttachSheet" {
				derive(base, 5),
			}

			const derives = findDerives(styleSheet)
			expect(#derives).is(1)
			expect(derives[1].StyleSheet).is(base)
			expect(derives[1].Priority).is(5)
		end)

		test("accepts tokens referenced from a derived sheet", function()
			const base = sheet "DerivedTokenBase" {
				tokens {
					Surface = Color3.fromRGB(34, 34, 40),
					Fade = TweenInfo.new(0.25),
				},
			}

			const styleSheet = sheet "DerivedTokenSheet" {
				derive(base),
				rule ".Frame" {
					BackgroundColor3 = "$Surface",

					transition {
						BackgroundColor3 = "$Fade",
					},
				},
			}

			const frame = styleSheet:FindFirstChildWhichIsA("StyleRule") :: StyleRule
			expect(frame:GetProperty("BackgroundColor3")).is("$Surface")
			expect(frame:GetPropertyTransitions().BackgroundColor3).is("$Fade")

			expect(styleSheet:GetAttribute("Surface")).never_exists()
			expect(styleSheet:GetAttribute("Fade")).never_exists()
			expect(base:GetAttribute("Surface")).is(Color3.fromRGB(34, 34, 40))
			expect((base:GetAttribute("Fade") :: TweenInfo).Time).is(0.25)

			const derives = findDerives(styleSheet)
			expect(#derives).is(1)
			expect(derives[1].StyleSheet).is(base)
		end)

		test("defaults the derive priority to zero", function()
			const base = sheet "DefaultPriorityBase" {}
			const styleSheet = sheet "DefaultPrioritySheet" {
				derive(base),
			}

			expect(findDerives(styleSheet)[1].Priority).is(0)
		end)

		test("keeps derive declaration order and priorities", function()
			const first = sheet "OrderBaseFirst" {}
			const second = sheet "OrderBaseSecond" {}
			const third = sheet "OrderBaseThird" {}

			const styleSheet = sheet "OrderSheet" {
				derive(first, 10),
				derive(second, 5),
				derive(third, 0),
			}

			const derives = findDerives(styleSheet)
			expect(#derives).is(3)
			expect(derives[1].StyleSheet).is(first)
			expect(derives[1].Priority).is(10)
			expect(derives[2].StyleSheet).is(second)
			expect(derives[2].Priority).is(5)
			expect(derives[3].StyleSheet).is(third)
			expect(derives[3].Priority).is(0)
		end)

		test("returns an unparented derive with the default name", function()
			const base = sheet "UnparentedBase" {}
			const detached = derive(base)

			expect(detached.Parent).never_exists()
			expect(detached.Name).is("StyleDerive")
			expect(detached.StyleSheet).is(base)
			expect(detached.Priority).is(0)
		end)

		test("attaches a derives-only sheet under the stilus folder", function()
			const base = sheet "DerivesOnlyBase" {}
			const source = debug.info(1, "s")
			const styleSheet = sheet "DerivesOnlySheet" {
				derive(base),
			}

			const folder = styleSheet.Parent
			assert(folder)

			expect(folder.Name).is("__stilus")
			expect(folder.Parent).is(game:GetService("ReplicatedStorage"))
			expect(styleSheet.Name).is(`{source}:DerivesOnlySheet`)
			expect(findDerives(styleSheet)[1].StyleSheet).is(base)
		end)

		test("replaces a sheet that has derives", function()
			const base = sheet "ReplacementBase" {}
			const first = sheet "ReplacementSheet" {
				derive(base),
			}
			const firstDerive = findDerives(first)[1]

			const second = sheet "ReplacementSheet" {
				derive(base, 2),
			}
			const secondDerive = findDerives(second)[1]

			expect(first.Parent).never_exists()
			expect(firstDerive.Parent).is(first)
			expect(second.Parent).exists()
			expect(secondDerive.Parent).is(second)
			expect(secondDerive.Priority).is(2)
		end)
	end)
end
