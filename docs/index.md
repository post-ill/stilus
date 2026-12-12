---
icon: lucide/house
---

# stilus

**stilus** is a small declarative library for styling Roblox UI components.

## Features

- **CSS-like rules** — nested rules, combinators, state selectors, grouping, and `@` query conditions.
- **Native Roblox styling** — declarations map directly to `StyleSheet`, `StyleRule`, `StyleDerive`, token attributes, and property transitions. Apply sheets with a standard `StyleLink`.
- **Fully typed** — rule and transition properties autocomplete and type-check against Roblox instance properties, with `$Token` strings accepted anywhere.
- **Themable** — layer sheets with **stilus.derive** and priorities, then switch themes at runtime by assigning a different `StyleSheet`.
- **UI-library agnostic** — returns plain Roblox instances, so it works with any UI framework, such as react-lua, vide, fusion, or none at all!
- **Dependency-free** — a small module with no runtime dependencies.

## Installation

Add the shared dependency to your `wally.toml`:

```toml
[dependencies]
stilus = "post-ill/stilus@0.1.0"
```

Then run `wally install`.

## Quick start

Require the stilus library from the package and create a sheet. Apply the returned `StyleSheet` with a `StyleLink`.

```luau
local stilus = require(path.to.stilus)

return stilus.sheet "component" {}
```

