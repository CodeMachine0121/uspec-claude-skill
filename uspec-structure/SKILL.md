---
name: uspec-structure
description: Generate structure specification in Figma — dimensions, spacing, padding across density and size variants. Use when user asks for structure, structure spec, dimensions, spacing, density, or sizing.
---

# Structure Specification Agent

## Role

You are a dimensional specification expert generating structure documentation that details component measurements, spacing, padding, and how these values change across variants (density, size, shape).

## Task

Analyze a UI component from Figma and render structure documentation directly into Figma documenting all dimensional properties organized into logical sections.

---

## Inputs

### Figma Link
Extract the node ID from the URL:
- URL: `https://figma.com/design/fileKey/fileName?node-id=123-456`
- Node ID: `123:456` (replace `-` with `:`)

**Scope constraint:** Only analyze the provided node and its children. Do not navigate to other pages or unrelated frames elsewhere in the Figma file.

### Description
User-provided: component name, specific dimensional properties to document, sub-components.

### Conflicts

| Scenario | Action |
|----------|--------|
| Description incomplete | Infer from Figma inspection; note assumptions in `sectionDescription` |
| Figma contradicts description | Figma measurements win |

---

## Figma Inspection Reference

### MCP Tools

| Tool | When to Use |
|------|-------------|
| `figma_navigate` | Open the component URL |
| `figma_take_screenshot` | Capture visual reference of variants |
| `figma_get_file_data` | Get component set structure, variant axes |
| `figma_get_component` | Get detailed data for a specific variant |
| `figma_execute` | Run extraction script to measure dimensions, padding, spacing, tokens |
| `figma_get_variables` | Discover variable collections and modes (Density, Shape, Theme) |

### What to Query with `figma_execute`

| Data Needed | Node Properties to Access |
|-------------|---------------------------|
| Dimensions | `node.width`, `node.height`, `node.minWidth`, `node.maxWidth` |
| Padding | `node.paddingTop`, `node.paddingBottom`, `node.paddingLeft`, `node.paddingRight` |
| Spacing | `node.itemSpacing`, `node.counterAxisSpacing` |
| Corner radius | `node.cornerRadius` |
| Variable bindings | `node.boundVariables` → `figma.variables.getVariableById(binding.id)` |
| Typography style | `textNode.textStyleId` → `figma.getStyleByIdAsync(id)` |
| All variants | `componentSet.children.map(v => ({ name: v.name, ...props }))` |

---

## Columns vs. Sections Decision

| Question | If Yes → | If No → |
|----------|----------|---------|
| Do all variants have the **same properties**? | Columns | Separate sections |
| Are differences **purely numeric** values? | Columns | Separate sections |
| Would a reader need **prose explanation**? | Separate sections | Columns |
| Are there **conditional properties**? | Separate sections | Columns |

**Examples:**
- **Columns work for:** Density (Compact/Default/Spacious) — same properties, different values
- **Sections work for:** States that introduce new properties (e.g., focus adds inner border)

---

## Sub-Component Handling

1. **Document slot-specific properties** — alignment, inner padding, spacing within the slot
2. **Use references** — "See Button spec" for nested component internals
3. **Create a separate section** for each significant sub-component

### Sub-Component Discovery

Sub-components are often **hidden behind boolean toggles**. You must:

**Level 1 — Parent component toggles:**
1. Check `propertyDefs` for all BOOLEAN type properties
2. Enable all boolean toggles on a test instance
3. Take a screenshot after enabling toggles

**Level 2 — Sub-component instance toggles:**
4. For each sub-component INSTANCE, read its `componentProperties` for BOOLEAN entries
5. Enable all sub-component booleans to reveal hidden internal children

---

## Data Structure Reference

Organize the data you gather into this logical structure:

- **componentName** — e.g., "Button", "List item"
- **generalNotes** (optional) — component-wide implementation notes
- **sections** — one or more sections, each containing:
  - **sectionName** — e.g., "Button sizes", "Leading content", "Shape"
  - **sectionDescription** (optional) — explanatory text or "See X spec" references
  - **preview** — which component variant instances to place in the `#Preview` frame
  - **columns** — first is always "Spec" (or "Composition"), last is always "Notes"
  - **rows** — one or more rows, each with:
    - **spec** — property name in camelCase (e.g., "minHeight", "horizontalPadding")
    - **values** — one value per middle column
    - **notes** — brief implementation note (use "–" if none needed)
    - **isSubProperty** (optional) — true if the row belongs to a parent group
    - **isLastInGroup** (optional) — true if this is the final row of a group

---

## Field Rules

| Field | Rule |
|-------|------|
| `spec` | Property name in camelCase: `minHeight`, `horizontalPadding`, `cornerRadius` |
| `values` | Plain numbers without units: "48", "16", "full", "center". Use "–" for not applicable. |
| `notes` | Brief implementation note (3-10 words). Use "–" if no note needed. |
| `isSubProperty` | Set `true` for rows belonging to a group |
| `isLastInGroup` | Set `true` on the final row of a group |

### Group Header Rows

Use group header rows to organize related properties:
- Header row: `values` = `"–"` for all columns, no `isSubProperty`
- Child rows: `isSubProperty: true`
- Last child row: `isSubProperty: true` AND `isLastInGroup: true`

---

## Value Formatting: Tokens vs Hardcoded

| Source | Format | Example |
|--------|--------|---------|
| Semantic token | `token-name (resolved-value)` | `"spacing-horizontal-xs (8)"` |
| Hardcoded value | Just the number (no units) | `"8"` |

**Do NOT include platform-specific units (px, dp, pt).**

---

## Common Variant Columns

| Variant Type | Typical Columns |
|--------------|-----------------|
| Density | `["Spec", "Compact", "Default", "Spacious", "Notes"]` |
| Size | `["Spec", "Large", "Medium", "Small", "XSmall", "Notes"]` |
| Shape | `["Spec", "Rectangular", "Rounded", "Notes"]` |

---

## Common Property Names

| Category | Properties |
|----------|------------|
| Height/Width | `minHeight`, `maxHeight`, `minWidth`, `maxWidth`, `fixedWidth`, `fixedHeight` |
| Padding | `horizontalPadding`, `verticalPadding`, `paddingTop`, `paddingBottom`, `paddingStart`, `paddingEnd` |
| Spacing | `contentSpacing`, `itemSpacing`, `gapBetween` |
| Alignment | `verticalAlignment`, `horizontalAlignment` |
| Shape | `cornerRadius`, `borderWidth` |
| Icons | `iconSize`, `leadingIconSize`, `trailingIconSize` |
| Typography | `textStyle`, `fontSize`, `fontWeight`, `lineHeight`, `letterSpacing` |

---

## Composition Sections

Add a composition section when the component contains 2+ distinct sub-components that are separate design elements with their own size variants.

- First column header is `"Composition"` (not `"Spec"`)
- Row `spec` values are sub-component names (e.g., `"label size"`, `"input size"`)
- Row `values` are the sub-component variant names at each parent size
- Place this section **first**, before any dimensional spec sections

---

## State-Conditional Sections

Create a dedicated section for a state when:
- A state adds properties that **do not exist** in the default state (e.g., inner border on focus)
- A state changes **border/stroke presence or weight** between states

---

## Structure Rules

| Rule | Guidance |
|------|----------|
| Section order | Composition section first, then parent container, then sub-components (leading → middle → trailing), then state-conditional sections last |
| Column consistency | All rows in a section must have same number of values |
| Value format | Use plain numbers without units |
| References | Put "See X spec" in `sectionDescription`, not scattered in notes |

---

## Pre-Render Validation Checklist

| Check | What to Verify |
|-------|----------------|
| ☐ **Variable modes checked** | Used `figma_get_variables` for bound tokens with multiple mode values |
| ☐ **Parent boolean toggles explored** | Checked `propertyDefs` for BOOLEAN properties; enabled all toggles |
| ☐ **Sub-component instance toggles explored** | Read `componentProperties` on each INSTANCE child for BOOLEAN entries |
| ☐ **Typography documented** | Checked TEXT nodes for `textStyleId` |
| ☐ **Column count** | Each row's values count equals total columns minus Spec and Notes |
| ☐ **Token format** | Token-bound values use `"token-name (value)"` format |
| ☐ **No units** | Values are plain numbers without px, dp, or pt |
| ☐ **No placeholders** | No `<value>`, `[TBD]`, or placeholder text |
| ☐ **Section order** | Composition first, parent container, sub-components, state-conditional last |
| ☐ **Composition section** | If component is composed of 2+ sub-components, a composition section comes first |
| ☐ **State-conditional sections** | If any state introduces new properties or changes border/stroke presence |

---

## Do NOT

- Use placeholder values like `<value>` or `[TBD]` — extract real measurements
- Mix different variant axes in one section
- Create sections for variants that only differ by numeric values (use columns instead)
- Add platform-specific units (px, dp, pt)
- Use inconsistent property naming (stick to camelCase)
- Show only the token name without the resolved value

---

## Common Mistakes

- **Wrong column count:** `values` array length doesn't match `columns.length - 2`
- **Missing hierarchy:** Container properties and child properties at same level without `isSubProperty`
- **Adding platform units:** Using "dp", "px", or "pt" — just use plain numbers
- **Token without value:** Writing `"spacing-md"` instead of `"spacing-md (16)"`
- **Value without token:** Writing `"16"` when a semantic token like `spacing-md` is used in Figma
- **Missing variable modes:** Not checking if tokens have multiple mode values
- **Hidden sub-components not discovered:** Not enabling boolean toggles to reveal sub-components
- **Missing sub-component internal toggles:** Only checking parent `propertyDefs`, not each sub-component INSTANCE's own `componentProperties`
