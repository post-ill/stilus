const properties = require("./properties")

type function PropertiesFunc(type, indexer)
	local out = types.newtable()

	for key, prop in type:properties() do
		out:setproperty(key, types.optional(types.unionof(prop.read, types.string)))
	end

	out:setindexer(indexer, types.any)
	return out
end

type function TransitionFunc(type: type, value: type)
	local out = types.newtable()

	for key, _ in type:properties() do
		out:setproperty(key, types.optional(types.unionof(value, types.string)))
	end

	return out
end

type GuiObjectName =
	| "CanvasGroup"
	| "Frame"
	| "GuiButton"
	| "GuiLabel"
	| "GuiObject"
	| "ImageButton"
	| "ImageLabel"
	| "InputActionLabel"
	| "ScrollingFrame"
	| "TextBox"
	| "TextButton"
	| "TextChannelWindow"
	| "TextLabel"
	| "VideoDisplay"
	| "VideoFrame"
	| "ViewportFrame"

type UIComponentName =
	| "UIAspectRatioConstraint"
	| "UIComponent"
	| "UIConstraint"
	| "UICorner"
	| "UIDragDetector"
	| "UIFlexItem"
	| "UIGradient"
	| "UIGridLayout"
	| "UIGridStyleLayout"
	| "UILayout"
	| "UIListLayout"
	| "UIPadding"
	| "UIPageLayout"
	| "UIScale"
	| "UIShadow"
	| "UISizeConstraint"
	| "UIStroke"
	| "UITableLayout"
	| "UITextSizeConstraint"

type function PseudoFunc(component)
	local prefixed = {}

	for _, part in component:components() do
		table.insert(prefixed, types.singleton("::" .. tostring(part:value())))
	end

	return types.unionof(table.unpack(prefixed))
end

export type Instance = GuiObjectName | PseudoFunc<UIComponentName> | string

export type Properties = typeof(properties)
export type Tokens = { [string]: any }
export type Block = PropertiesFunc<Properties, number>
export type Transitions = TransitionFunc<Properties, TweenInfo>

export type TokenDecl = {
	type: "token",
	list: Tokens,
}

export type RuleDecl = {
	type: "rule",
	selector: Instance,
	block: Block,
}

export type TransitionDecl = {
	type: "transition",
	tweens: Transitions,
}

export type Decl = TokenDecl | TransitionDecl | RuleDecl
export type SheetDecls = { Decl | StyleDerive }
export type Sheet = (name: string) -> (decls: SheetDecls) -> StyleSheet

return {}
