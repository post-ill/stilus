const types = require("@self/types")
const props = require("@self/properties") :: { [string]: any }

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const FOLDER_NAME = "__stilus"
local stilusFolder = ReplicatedStorage:FindFirstChild(FOLDER_NAME) :: Folder

if not stilusFolder then
	stilusFolder = Instance.new("Folder", game:GetService("ReplicatedStorage"))
	stilusFolder.Name = FOLDER_NAME
end

const stilus = {}

const DeclarationType = {
	TokenList = "token",
	Rule = "rule",
	Transition = "transition",
}

type DeclNode = {
	parent: Instance?,
	decl: types.Decl | StyleDerive,
}

--[=[
    Creates a [StyleSheet]. The first call passes the name, while the second the declarations:
    ```
    stilus.sheet "<Name>" {...}
    ```

    Derives must be declared before tokens and rules. A sheet with the same name replaces the previous one.

    @param name string -- The name of the sheet
    @external StyleSheet https://create.roblox.com/docs/reference/engine/classes/StyleSheet
    @return (types.SheetDecls) -> StyleSheet -- The declarations function
]=]
function stilus.sheet(name: string): (decls: types.SheetDecls) -> StyleSheet
	const source = debug.info(2, "s")

	return function(decls: types.SheetDecls): StyleSheet
		const styleSheet = Instance.new("StyleSheet")
		const tree: { DeclNode } = {}
		styleSheet.Name = `{source}:{name}`

		while #decls > 0 do
			const candidate = decls[1]

			if typeof(candidate) ~= "Instance" then
				break
			end

			const instance = candidate :: Instance

			if not instance:IsA("StyleDerive") then
				break
			end

			table.remove(decls, 1)

			if instance.StyleSheet and instance.StyleSheet.Name == styleSheet.Name then
				error(`stilus: sheet cannot derive from itself in '{name}' sheet`)
			end

			instance.Parent = styleSheet
		end

		if #decls > 0 then
			const first = decls[1]

			if typeof(first) == "Instance" then
				error(`stilus: derive must be before tokens and rules in '{name}' sheet`)
			end

			const firstDecl = first :: types.Decl

			if firstDecl.type == DeclarationType.TokenList then
				for tokenName, value in firstDecl.list do
					if typeof(value) == "Instance" and (value :: Instance):IsA("StyleDerive") then
						error(`stilus: derive is not allowed inside tokens in '{name}' sheet`)
					end

					if type(tokenName) ~= "string" then
						if type(value) == "table" and value.type == DeclarationType.Rule then
							error(`stilus: rule is not allowed inside tokens in '{name}' sheet`)
						end

						if type(value) == "table" and value.type == DeclarationType.Transition then
							error(`stilus: transition is not allowed inside tokens in '{name}' sheet`)
						end

						error(`stilus: unknown declaration in '{name}' sheet`)
					end

					styleSheet:SetAttribute(tokenName, value)
				end
			else
				table.insert(tree, {
					parent = styleSheet,
					decl = firstDecl,
				})
			end

			for index = 2, #decls do
				table.insert(tree, {
					parent = styleSheet,
					decl = decls[index],
				})
			end
		end

		while #tree > 0 do
			const node = table.remove(tree, 1) :: DeclNode
			const item = node.decl

			if typeof(item) == "Instance" then
				error(`stilus: derive must be before tokens and rules in '{name}' sheet`)
			end

			const decl = item :: types.Decl

			if decl.type == DeclarationType.TokenList then
				error(`stilus: tokens must be the first declaration in '{name}' sheet`)
			end

			if decl.type == DeclarationType.Transition then
				error(`stilus: transition must be inside a rule in '{name}' sheet`)
			end

			if decl.type ~= DeclarationType.Rule then
				error(`stilus: unknown declaration in '{name}' sheet`)
			end

			const rule = Instance.new("StyleRule")
			const styleProperties = {}
			local transition = false
			rule.Selector = decl.selector
			rule.Parent = node.parent

			for key, value in decl.block do
				if typeof(value) == "Instance" and (value :: Instance):IsA("StyleDerive") then
					error(`stilus: derive is not allowed inside a rule in '{name}' sheet`)
				end

				if type(key) == "string" then
					if props[key] == nil then
						error(`stilus: unknown property '{key}' in '{name}' sheet`)
					end

					styleProperties[key] = value
					continue
				end

				if type(value) ~= "table" then
					error(`stilus: unknown declaration in '{name}' sheet`)
				end

				if value.type == DeclarationType.TokenList then
					error(`stilus: tokens is not a direct child of '{name}' sheet`)
				end

				if value.type == DeclarationType.Rule then
					table.insert(tree, {
						parent = rule,
						decl = value,
					})
					continue
				end

				if value.type == DeclarationType.Transition then
					if transition then
						error(`stilus: only one transition is allowed per rule in '{name}' sheet`)
					end

					transition = true

					for property, tween in value.tweens do
						if typeof(tween) == "Instance" and (tween :: Instance):IsA("StyleDerive") then
							error(`stilus: derive is not allowed inside a transition in '{name}' sheet`)
						end

						if type(property) ~= "string" then
							if type(tween) == "table" and tween.type == DeclarationType.Rule then
								error(`stilus: rule is not allowed inside a transition in '{name}' sheet`)
							end

							if type(tween) == "table" and tween.type == DeclarationType.TokenList then
								error(`stilus: tokens is not allowed inside a transition in '{name}' sheet`)
							end

							error("stilus: transition properties must be strings")
						end

						if props[property] == nil then
							error(`stilus: unknown transition property '{property}' in '{name}' sheet`)
						end

						if typeof(tween) ~= "TweenInfo" and type(tween) ~= "string" then
							error("stilus: transition properties must be TweenInfo or a token reference")
						end
					end

					rule:SetPropertyTransitions(value.tweens)
					continue
				end

				error(`stilus: unknown declaration in '{name}' sheet`)
			end

			rule:SetProperties(styleProperties)
		end

		const existingSheet = stilusFolder:FindFirstChild(styleSheet.Name)

		if existingSheet then
			existingSheet.Parent = nil
		end

		styleSheet.Parent = stilusFolder
		return styleSheet
	end
end

--[=[
    Creates a [StyleDerive] instance out of a sheet and an optional priority.

    @param default StyleSheet -- The initial sheet it takes
    @param priority number? -- The priority among other derived rules, defaults to 0
    @external StyleDerive https://create.roblox.com/docs/reference/engine/classes/StyleDerive
    @return StyleDerive -- The created instance
]=]
function stilus.derive(default: StyleSheet, priority: number?): StyleDerive
	if not default:IsA("StyleSheet") then
		error("stilus: derive base must be a StyleSheet")
	end

	const derive = Instance.new("StyleDerive")
	derive.StyleSheet = default
	derive.Priority = priority or 0
	return derive
end

--[=[
    Creates a token declaration.

    @param list types.Tokens -- The list of desired tokens
    @return types.TokenDecl -- The token declaration
]=]
function stilus.tokens(list: types.Tokens): types.TokenDecl
	return {
		type = DeclarationType.TokenList,
		list = list,
	}
end

--[=[
    Creates a rule declaration. The first call passes the selector, while the second the block:
    ```
    stilus.rule "<Selector>" {...}
    ```

    @param selector types.Instance -- The target selector
    @external StyleRule https://create.roblox.com/docs/reference/engine/classes/StyleRule
    @return (block: types.Block) -> types.RuleDecl -- The block function
]=]
function stilus.rule(selector: types.Instance): (block: types.Block) -> types.RuleDecl
	return function(block: types.Block)
		return {
			type = DeclarationType.Rule,
			selector = selector,
			block = block,
		}
	end
end

--[=[
    Creates a transition declaration.

    @param tweens types.Transitions -- The properties transitions
    @return types.TransitionDecl -- The transition declaration
]=]
function stilus.transition(tweens: types.Transitions): types.TransitionDecl
	return {
		type = DeclarationType.Transition,
		tweens = tweens,
	}
end

return table.freeze(stilus)
