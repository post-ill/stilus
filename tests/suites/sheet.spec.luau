--!nocheck
const stilus = require("@stilus")
const sheet, rule = stilus.sheet, stilus.rule

return function(t: typeof(require("../config")))
	const describe, test, expect = t.describe, t.test, t.expect

	describe("structure", function()
		test("rejects an unknown top-level declaration", function()
			expect(function()
				sheet "UnknownTopLevel" {
					{ type = "nope" },
				}
			end).fails_with("unknown declaration")
		end)

		test("rejects a declaration without a type", function()
			expect(function()
				sheet "UntypedDecl" {
					{},
				}
			end).fails_with("unknown declaration")
		end)
	end)

	describe("instances", function()
		test("attaches an empty sheet", function()
			const styleSheet = sheet "EmptySheet" {}

			expect(styleSheet:IsA("StyleSheet")).is_true()
			expect(styleSheet.Parent).exists()
			expect(#styleSheet:GetChildren()).is(0)
		end)

		test("keeps the previous sheet when the next one fails", function()
			const first = sheet "FailedReplacement" {
				rule ".Frame" {},
			}

			expect(function()
				sheet "FailedReplacement" {
					rule ".Frame" {
						UnknownProperty = true,
					},
				}
			end).fails_with("unknown property")

			expect(first.Parent).exists()
		end)

		test("replaces the previous sheet and lives under the stilus folder", function()
			const first = sheet "Replacement" {
				rule ".Frame" {},
			}
			const folder = first.Parent
			const name = first.Name

			assert(folder)
			expect(folder.Name).is("__stilus")
			expect(folder.Parent).is(game:GetService("ReplicatedStorage"))

			const second = sheet "Replacement" {
				rule ".Frame" {},
			}

			expect(first.Parent).never_exists()
			expect(second.Name).is(name)
			expect(second.Parent).is(folder)
			expect(folder:FindFirstChild(name)).is(second)
		end)

		test("names the sheet with the caller path and required name", function()
			const source = debug.info(1, "s")
			const styleSheet = sheet "NamedSheet" {}

			expect(styleSheet.Name).is(`{source}:NamedSheet`)
		end)
	end)
end
