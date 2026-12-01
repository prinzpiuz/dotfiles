# VS Code setup

Last updated: 2026-12-01
Machine: Debian 11, i3wm, fish shell, kitty. VS Code installed from Microsoft's apt repository.

This document records what was changed in VS Code and why, and how to rebuild the same setup on a new machine. The configuration files themselves are kept in chezmoi. This document explains them.

---

## 1. Goals

- Fast start-up and low background load.
- A minimal, distraction-free window.
- Keyboard-first work, with Vim keys in the editor.
- Agentic coding with Claude Code and Codex in the terminal, with Claude's edits reviewed in VS Code's diff editor.

---

## 2. What changed, in summary

| Area | Change | Reason |
|---|---|---|
| Copilot / built-in AI | Turned off with `chat.disableAIFeatures` | Copilot used ~3.7 s at start-up and ran a 10 s sign-in, though unused |
| Extensions | From about 80 down to 39 (19 shared + 20 across the four profiles); duplicates and unused removed | Fewer extensions to load and fewer conflicts |
| Profiles | Flutter, JS, Python, Go, plus a lean Default | Each project loads only its own tools |
| Profile selection | fish function `code` picks the profile from the project files | No manual switching |
| Python | Pylance replaced by ty; Ruff for linting, formatting and import sorting | Faster; one toolchain (Astral) |
| TOML | Even Better TOML replaced by Tombi | Safer formatter |
| File watching | `files.watcherExclude` and `search.exclude` for build and dependency folders | Biggest CPU saving in Flutter and Python projects |
| Auto-save | `afterDelay` changed to `onFocusChange` | `afterDelay` skips format-on-save |
| Layout | Sidebar left, panel (terminal) right | Explorer, code and agent chat side by side |
| Agents | Claude Code extension (for editor diffs); Codex CLI only | Claude's diffs open in VS Code's diff editor; the Codex extension adds no better review |
| Terminal | Quieter terminal; agent launch keys; Shift+Enter for new lines | Better agent chat |
| Vim | VSCodeVim with a minimal configuration | `hjkl`, `yy`, `dd`, visual mode, without extra plugins |
| Look | Breadcrumbs, lightbulb, indent guides, activity bar and hints removed | Minimal look |

Start-up result after the extension cleanup (cold start, empty window): extension registration went from 1766 ms to 1236 ms, and all extensions were active after about 2 s.

---

## 3. Extensions and profiles

The script `setup-profiles.sh` installs everything below. It is the source of truth for extensions.

### Shared (every profile, including Default)

| Extension | ID |
|---|---|
| Lights Out theme | `nedy.lights-out` |
| vscode-icons | `vscode-icons-team.vscode-icons` |
| Error Lens | `usernamehw.errorlens` |
| Better Comments | `aaron-bond.better-comments` |
| Code Spell Checker | `streetsidesoftware.code-spell-checker` |
| Markdownlint | `davidanson.vscode-markdownlint` |
| YAML | `redhat.vscode-yaml` |
| Tombi (TOML) | `tombi-toml.tombi` |
| Docker DX | `docker.docker` |
| GitHub Actions | `github.vscode-github-actions` |
| Caddyfile | `matthewpi.caddyfile-support` |
| Just | `nefrob.vscode-just-syntax` |
| Remote SSH (3) | `ms-vscode-remote.remote-ssh`, `ms-vscode-remote.remote-ssh-edit`, `ms-vscode.remote-explorer` |
| SQLite Viewer | `qwtel.sqlite-viewer` |
| Excalidraw | `pomdtr.excalidraw-editor` |
| Claude Code | `anthropic.claude-code` |
| Vim | `vscodevim.vim` |

### Per profile

| Profile | Extensions |
|---|---|
| Python | Python, Python Debugger, Python Environments, Ruff, ty, Jupyter, Jupyter Renderers, SQLTools + Postgres/MySQL/SQLite drivers |
| Flutter | Dart, Flutter, Kotlin (syntax only). Gradle is optional and off by default. |
| JS | ESLint, Prettier, HTML CSS Support, CSS Peek, Image Preview |
| Go | Go |

All four profiles share the Default profile's settings, keyboard shortcuts, snippets and tasks. Only the extension sets differ.

### Removed, and what replaces them

| Removed | Replaced by |
|---|---|
| GitHub Copilot / Copilot Chat | Claude Code and Codex CLIs |
| Kilo Code, Codex extension, Codex Audio | Codex CLI in the terminal |
| Pylance, Pylint, isort, Mypy | ty and Ruff |
| Auto Close Tag, Auto Rename Tag | Built in: `html.autoClosingTags`, `editor.linkedEditing` |
| Path Intellisense | Built-in path completion |
| Git History, Git Graph | Built-in Source Control graph |
| DotENV | Built-in `.env` highlighting |
| Dart Import Sorter | Dart's `source.organizeImports` |
| Duplicate Action | Copy and paste in the Explorer |
| Even Better TOML | Tombi |
| Docker pack, Container Tools, Dev Containers | Docker DX for editing; containers managed in the terminal |
| Makefile Tools, Hugo Themer, Vetur, Django HTML, Rainbow CSV, Markdown Preview Enhanced, LTeX, Live Share, Jupyter extras, Material Icon Theme, Import Cost, Graphviz, SVG, CodeSnap, Lua, Firefox Debugger, Spreadsheet Viewer, Azure Repos, Remote Repositories, RemoteHub | Not needed, or built-in features cover them |

---

## 4. Automatic profile selection (fish)

File: `~/.config/fish/functions/code.fish`

`code .` or `code <folder>` opens the folder in the matching profile. First match wins:

| Found in the folder | Profile |
|---|---|
| `.vscode-profile` file | The name inside the file (manual override) |
| `pubspec.yaml` | Flutter |
| `go.mod` | Go |
| `pyproject.toml`, `requirements.txt`, `setup.py`, `manage.py`, `uv.lock`, `Pipfile` | Python |
| `package.json` | JS |
| Nothing | Default |

Other uses of `code` (files, flags, several paths, scripts) are passed through unchanged. If a profile name does not exist, the function opens the folder in Default and prints a warning, instead of letting VS Code create an empty profile.

`.vscode-profile` is listed in the global git ignore file (`~/.config/git/ignore`), so it is never committed to client repositories.

---

## 5. Layout and look

- Sidebar on the **left**, panel (terminal) on the **right**: `workbench.sideBar.location: "left"`, `workbench.panel.defaultLocation: "right"`.
- Single editor tab (`workbench.editor.showTabs: "single"`), at most 8 open editors in the background.
- Removed: minimap, sticky scroll, breadcrumbs, lightbulb, indent guides, activity bar, command center, layout control, empty-editor hint, tree indent guides, debug status bar item.
- Inlay hints show only while you hold `Ctrl+Alt`.
- Changes made in the interface (not in settings, so redo them by hand on a new machine):
  - Panel tab bar: only **Terminal** is visible (Problems, Output, Debug Console and Ports are unticked).
  - Explorer: **Open Editors**, **Outline** and **Timeline** are unticked.
  - Status bar: notifications bell, encoding, line endings and indentation are unticked.

---

## 6. Terminal and agents

### Agent setup
- **Claude Code:** run `claude` in VS Code's terminal. The Claude Code extension connects the CLI to the editor, so proposed edits open in VS Code's diff editor, with accept or reject for each change.
- **Codex:** run `codex` in VS Code's terminal. To review its edits, commit or stage before the task, then review in Source Control (`Ctrl+Shift+G`).
- Both agents use their subscriptions directly. No third-party agent extension is used, because Anthropic does not allow Claude subscriptions in third-party tools.

### Terminal settings (why)

| Setting | Value | Reason |
|---|---|---|
| `terminal.integrated.profiles.linux` | `Claude` and `Codex` profiles | One key opens each agent in its own named tab |
| `terminal.integrated.commandsToSkipShell` | Panel, focus and navigation commands | Shortcuts keep working while the terminal has focus |
| `terminal.integrated.shellIntegration.decorationsEnabled` | `never` | No command markers in the gutter |
| `terminal.integrated.stickyScroll.enabled` | `false` | No pinned line over agent output |
| `terminal.integrated.suggest.enabled` | `false` | No completion pop-up while typing prompts |
| `terminal.integrated.enableMultiLinePasteWarning` | `never` | Paste long prompts without a dialog |
| `terminal.integrated.minimumContrastRatio` | `1` | Agents' real colors |
| `terminal.integrated.scrollback` | `10000` | Long conversations (default is 1000 lines) |

### Multi-line prompts
- Run `/terminal-setup` once inside `claude` in VS Code's terminal. It writes the Shift+Enter binding into `keybindings.json`.
- `Ctrl+J` also inserts a new line in both agents. VS Code binds `Ctrl+J` to "toggle panel" by default, and that binding wins even inside the terminal. `keybindings.json` therefore removes it (`-workbench.action.togglePanel`); `meta+j` toggles the panel instead.

---

## 7. Keyboard shortcuts

`meta` is the Super (Windows) key.

| Keys | Action |
|---|---|
| `meta+j` | Show or hide the terminal panel (replaces the default `Ctrl+J`, which is removed so agents receive it) |
| `meta+shift+j` | Maximize or restore the panel |
| `meta+,` | Focus the terminal |
| `meta+.` | Focus the code editor |
| `meta+h` / `meta+l` | Move focus left or right (Explorer, code, chat) |
| `meta+[` / `meta+]` | Previous or next terminal tab |
| `meta+a c` | New Claude tab |
| `meta+a x` | New Codex tab |
| `meta+b` | Show or hide the sidebar |
| `meta+x` | Extensions view |
| `meta+f i` | Focus the Explorer |
| `meta+s q` | SQLTools view |
| `meta+g i` | GitHub Actions view |
| `meta+t e` | Testing view |
| `meta+z` | Zen mode |
| `meta+m` | Show or hide the menu bar |
| `meta+d f` | Format with Prettier |
| `meta+a f` | Auto-fix |
| `meta+r b` | Remove all breakpoints |
| `j` / `k` / `l` / `h` (in Explorer and lists) | Down / up / open / collapse |
| `F11` | VS Code full screen |

### Vim (VSCodeVim)
All standard Vim keys work in the editor. Additions:

| Keys | Action |
|---|---|
| `Space f` | Find a file |
| `Space e` | Explorer |
| `Space s g` | Search in all files |
| `Space c f` | Format the file |
| `grr` / `grn` / `gra` | References / rename / code actions |
| `gd`, `K`, `gc`, `J` | Definition, hover, comment, join lines (Vim defaults) |

`Ctrl+P`, `Ctrl+F`, `Ctrl+B`, `Ctrl+J` and `Ctrl+W` are left to VS Code. Vim runs in its own extension process (`extensions.experimental.affinity`), so busy language servers do not slow typing.

---

## 8. Important settings, by purpose

The full files are in chezmoi. These are the non-obvious entries and why they exist.

| Setting | Value | Reason |
|---|---|---|
| `chat.disableAIFeatures` | `true` | Removes Copilot and built-in AI |
| `telemetry.telemetryLevel` | `off` | Fewer background network calls |
| `workbench.enableExperiments` | `false` | No A/B experiment fetch at start-up |
| `files.autoSave` | `onFocusChange` | Format-on-save still runs |
| `files.watcherExclude` | `.dart_tool`, `build`, `.venv`, `node_modules`, caches | Less file watching |
| `search.exclude` | Same folders plus generated Dart files | Cleaner, faster search |
| `search.followSymlinks` | `false` | Faster search |
| `task.autoDetect` | `off` | No scanning for tasks |
| `window.restoreWindows` | `one` | Faster start-up |
| `extensions.ignoreRecommendations` | `true` | No recommendation pop-ups |
| `python.languageServer` | `None` | ty is the language server; stops Jedi from starting |
| `[python]` → `editor.codeActionsOnSave` | `source.organizeImports.ruff` | Ruff sorts imports |
| `[dart]` → `editor.codeActionsOnSave` | `source.organizeImports` | Dart sorts imports |
| `dart.debugSdkLibraries`, `dart.debugExternalPackageLibraries` | `false` | Faster debugging |
| `docker.extension.enableComposeLanguageServer` | `true` | Compose completion without Container Tools |
| `js/ts.updateImportsOnFileMove.enabled` | `always` | Replaces the deprecated `javascript.` setting |
| `editor.linkedEditing` | `true` | Replaces Auto Rename Tag |
| `editor.formatOnPaste` | `false` (JS and TSX keep it on) | Faster pastes |

---

## 9. Backup with chezmoi

### Files to track

| Path | Contents |
|---|---|
| `~/.config/Code/User/settings.json` | All settings (shared by every profile) |
| `~/.config/Code/User/keybindings.json` | All shortcuts (shared by every profile) |
| `~/.config/Code/User/snippets/` | Your snippets, if you have any |
| `~/.config/fish/functions/code.fish` | Automatic profile selection |
| `~/.local/bin/vscode-setup-profiles` | `setup-profiles.sh`, renamed and executable |
| `~/.config/git/ignore` | Contains `.vscode-profile` |

Commands:

```fish
chezmoi add ~/.config/Code/User/settings.json ~/.config/Code/User/keybindings.json
chezmoi add ~/.config/fish/functions/code.fish ~/.config/git/ignore
# only if the folder exists and has files:
chezmoi add ~/.config/Code/User/snippets

cp setup-profiles.sh ~/.local/bin/vscode-setup-profiles
chmod +x ~/.local/bin/vscode-setup-profiles
chezmoi add ~/.local/bin/vscode-setup-profiles
```

### Do not track

| Path | Reason |
|---|---|
| `~/.config/Code/User/globalStorage/` | Sign-in tokens, profile registry, extension state |
| `~/.config/Code/User/workspaceStorage/`, `History/`, `sync/` | Per-machine state; large |
| `~/.config/Code/User/profiles/` | Recreated by the script |
| `~/.config/Code/` (any other folder) | Caches and logs |
| `~/.vscode/extensions/` | Installed extensions; reinstalled by the script |
| `~/.claude.json`, `~/.codex/auth.json` | Sign-in tokens |

Never run `chezmoi add ~/.config/Code` on the whole folder.

### Keeping chezmoi up to date
VS Code writes to `settings.json` and `keybindings.json` itself (for example, when you change a setting in the Settings editor, or when `/terminal-setup` runs). chezmoi keeps a copy, so after such changes run:

```fish
chezmoi diff        # see what changed
chezmoi re-add      # copy the changes into chezmoi
```

### Settings Sync and chezmoi
Both can manage the same two files, and they would overwrite each other. Choose one owner:
- **Recommended:** chezmoi owns settings and shortcuts. In VS Code, run **Settings Sync: Configure** and untick **Settings** and **Keyboard Shortcuts**. Keep **Extensions**, **Profiles** and **UI State** in Settings Sync if you want them synced live.
- Alternatively, turn Settings Sync off and rely on chezmoi and the script alone.

---

## 10. Set up a new machine

### 10.1 Install the software

1. **VS Code** from Microsoft's apt repository, so `apt upgrade` updates it. Follow the official Linux instructions: https://code.visualstudio.com/docs/setup/linux
2. **Font:** FiraCode Nerd Font (used by the editor and terminal).
3. **fish** shell.
4. **Agents:**
   - Claude Code, standalone CLI install, so `claude` is on your PATH. The VS Code extension alone does not add it.
   - Codex CLI, so `codex` is on your PATH.
   - Shared agent configuration: run your `setup-agents.sh` after `chezmoi apply`.
5. **Language toolchains** used by the profiles:
   - Flutter SDK at `/usr/lib/flutter` (the path in `dart.flutterSdkPath`). Change the setting if you install it elsewhere.
   - Python and uv.
   - Node.js (for ESLint and Prettier in JS projects).
   - Go.
6. **chezmoi**, then `chezmoi init --apply prinzpiuz` to restore the files in section 9.

### 10.2 Configure VS Code

1. Open VS Code once, then close it.
2. Decide on Settings Sync (section 9). If you use it, sign in and untick Settings and Keyboard Shortcuts.
3. Create the four profiles: **Profiles: New Profile** → name (`Flutter`, `JS`, `Python`, `Go`) → **Copy from: None** → set Settings, Keyboard Shortcuts, Snippets and Tasks to **Use Default profile** → Create.
4. Install extensions:
   ```fish
   vscode-setup-profiles
   ```
5. Open one project in each profile and check it works. Then remove the language extensions from Default:
   ```fish
   vscode-setup-profiles --clean-default
   ```
6. In a VS Code terminal, run `claude`, then `/terminal-setup`. Run `chezmoi re-add` afterwards, since this changes `keybindings.json`.
7. Redo the interface-only changes in section 5 (panel tabs, Explorer sections, status bar items). If the panel opens at the bottom, run **View: Move Panel Right** once.

### 10.3 Check the result

| Check | How | Expected |
|---|---|---|
| Profiles are visible to the fish function | `grep -o '"name": *"[^"]*"' ~/.config/Code/User/globalStorage/storage.json` | Flutter, JS, Python, Go |
| Profile selection | `code .` in a Flutter project | Prints `code: Flutter profile` |
| Start-up speed | **Developer: Startup Performance** | Extensions registered in about 1.2 s; no Copilot entries |
| Claude diffs | Ask `claude` for a small edit | Opens in VS Code's diff editor |
| Full-screen chat | `meta+shift+j` with the terminal focused | Panel fills the window (see open item 1) |
| Shift+Enter | Press it in `claude` | New line, not submit |

---

## 11. Open items

1. **`meta+shift+j` with the panel on the right.** If maximizing does not fill the window, rebind the key to `workbench.action.toggleEditorVisibility`.
2. **Gradle extension.** Off by default. Enable it in the Flutter list of the script only if you edit Gradle builds often.
3. **Harper.** Optional grammar checker for prose (the same one used in Obsidian). Not installed.
4. **ACP billing.** Not used now. If you add an ACP client later, check Anthropic's current policy on Agent SDK usage first.
