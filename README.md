# claude-setup

My Claude Code skills and mods, kept in one repo.

```
git clone git@github.com:SengQT/claude-setup.git && cd claude-setup && ./install.sh
```

Update later: `git pull && ./install.sh`. Publish local changes: `./update-from-local.sh`, review the diff, commit, push.

Mods in `mods/` load in every session through `CLAUDE_CODE_PLUGIN_DIRS` in `~/.claude/settings.json` (`install.sh` adds them):

- **usage-bar**: every chat gets its own AI Team window beside the terminal. It shows the current folder, Main AI and the whole team of agents as animated characters, working or not, with a guessed % (from how long past runs took), what to do next (`/next <text>` saves a note, `/next` alone saves where the chat stands), context, 5h/7d limits, the prompt cache countdown, and pinned skills and projects. A click types the command into that chat. `/usage-bar` or the button above the prompt opens and closes it, `/pin` and `/unpin` change the skills, pinned projects come from `~/.claude/ai-team-projects.json` (a list of `{ "name", "fill", "about" }`, where `fill` is the text a click types), `/team Scout` opens an agent's chat. Needs a Wayland desktop with [Quickshell](https://quickshell.org); without one there is no window. On Hyprland with a Lua config that loads `~/.config/quickshell/*/hypr.lua`, link `window/` to `~/.config/quickshell/ai-team` so each window opens 380 px wide on the right of its own chat.

Most skills are by other authors: see [CREDITS.md](CREDITS.md). Each keeps its own license.
