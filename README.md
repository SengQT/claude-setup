# claude-setup

My Claude Code skills and mods, kept in one repo.

```
git clone git@github.com:SengQT/claude-setup.git && cd claude-setup && ./install.sh
```

Update later: `git pull && ./install.sh`. Publish local changes: `./update-from-local.sh`, review the diff, commit, push.

Mods in `mods/` load in every session through `CLAUDE_CODE_PLUGIN_DIRS` in `~/.claude/settings.json` (`install.sh` adds them):

- **usage-bar**: sidebar with what to do next (`/next <text>` saves a note, `/next` alone saves where the chat stands, hover a title to read it), running agents (click one to open it), context fill, 5h/7d limits and their reset countdown, the prompt cache countdown (how long until it goes cold and the next message re-caches the whole prompt), plus pinned skills and projects.

Most skills are by other authors: see [CREDITS.md](CREDITS.md). Each keeps its own license.
