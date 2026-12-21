# Buried

Buried is a Luau UI library with searchable tabs, configurable controls, keyboard shortcuts and saved profiles. Both demos start in English with the Default theme and Christmas decorations enabled.

| File | Purpose |
| --- | --- |
| [test_base.luau](test_base.luau) | Start a project with tabs, named profiles and autoload. |
| [example.luau](example.luau) | Try every control and the Tools tab. |
| [DOCS.md](DOCS.md) | Read the API guide and configuration examples. |
| [Buried-Docs.luau](Buried-Docs.luau) | Open the commented reference directly in VS Code. |
| [UI/Library](UI/Library) | Window, controls, themes and notifications. |
| [UI/Manager](UI/Manager) | Input, file access and cleanup. |

Press **Ctrl + F** to search and **Right Shift** to toggle the demo window. Use **Tools** to edit colors, manage shortcuts and pin controls. See the [runtime requirements](DOCS.md#quick-start) before running the examples.

## Test Base

Test Base opens at 860 × 580. The sidebar shows the first eight characters of the GitHub main commit resolved at launch. Restart to pick up a new build. If the GitHub API is unavailable, the UI loads from main and displays Unavailable. The Account tab reads Roblox profile data. License values are demo data until a license service is connected. Copy existing profiles and autoload.txt into Buried/TestBase to keep using them. Artwork needs local PNG file access and a custom asset loader. A text title is used when images cannot load.
