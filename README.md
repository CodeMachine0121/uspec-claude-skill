# uspec-claude-skill

A collection of Claude Code skills for generating UI component specifications directly in Figma. These skills automate the creation of structured, accurate documentation — from anatomy annotations and API tables to color tokens, dimensions, accessibility, and motion specs.

Built on top of [uSpec](https://github.com/redongreen/uSpec) by redongreen, extended with additional skills and customizations.

---

## Skills

| Skill | Trigger keywords | Description |
|-------|-----------------|-------------|
| `uspec-anatomy` | anatomy, component anatomy, create anatomy | Annotated component anatomy with numbered markers and an attribute table |
| `uspec-api` | api, props, properties, component api | API overview with property names, values, defaults, and configuration examples |
| `uspec-color` | color, color annotation, tokens | Design token mapping for every element and interactive state |
| `uspec-structure` | structure, structure spec, dimensions, spacing, density, sizing | Dimensions, padding, and spacing across density and size variants |
| `uspec-screen-reader` | voice, voiceover, screen reader, talkback, aria | VoiceOver, TalkBack, and ARIA accessibility specifications |
| `uspec-motion` | motion, motion spec, animation spec, timeline | Animation timeline documentation from After Effects export data |

---

## Installation

```bash
./install.sh
```

This copies all skills into `~/.claude/skills/`, making them available in Claude Code.

---

## Usage

In Claude Code, invoke a skill by describing what you want. For example:

- "Create an anatomy spec for this button component: [Figma URL]"
- "Generate the API overview for this component: [Figma URL]"
- "Show color tokens for all states of this input: [Figma URL]"
- "Document the structure spec across all densities: [Figma URL]"
- "Create a screen reader spec for this modal: [Figma URL]"
- "Build the motion spec from this After Effects export"

---

## Credits

Based on [uSpec](https://github.com/redongreen/uSpec) by redongreen.
