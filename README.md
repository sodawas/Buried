# Buried

Buried is a Luau UI library with configurable windows, themes and per-game profiles.

[User guide](Docs/README.md) · [Control gallery](Examples/example.luau) · [Luau reference](Docs/Buried-Docs.luau)

## Getting started

Use [Examples/launch.luau](Examples/launch.luau) to start the full interface. To build a window from individual controls, follow the [quick start](Docs/README.md#quick-start).

The [loader](loader.luau) accepts `Latest`, `Stable` or a full commit ID. `Latest` follows the main branch. Choose a commit ID to keep the UI on a specific revision. Review remote scripts before running them.

## Project layout

| Folder | Contents |
| --- | --- |
| [Core](Core/main.luau) | Window setup, game modules and profile management |
| [UI](UI/) | [Library](UI/Library), [Manager](UI/Manager) and [artwork](UI/Assets/) |
| [Helpers](Helpers/) | Optional Potassium integrations for files, console, codecs and network requests |
| [Examples](Examples/) | Launcher and interactive control gallery |
| [Docs](Docs/) | User guide and annotated Luau examples |
