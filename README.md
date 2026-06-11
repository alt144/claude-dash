# claude-dash

**See the status of every Claude Code session, at a glance, in your macOS menu bar.**

If you run Claude Code in several terminals at once, you've felt the problem: an agent
finished five minutes ago — or is sitting blocked on a permission prompt — and you didn't
notice. claude-dash puts a live indicator in the menu bar so you always know which
sessions need you.

```
⏳1 ⚡2 ✓1        ← menu bar: 1 waiting on you, 2 busy, 1 idle
```

Click it for the detail:

```
⏳ waiting (permission)   flightdeck     PID 41823  TTY s003  CPU   0.2%  idle 4m
⚡ busy                   onestream      PID 39102  TTY s001  CPU  48.3%  idle 2s
⚡ busy                   risk-shield    PID 40277  TTY s005  CPU  31.0%  idle 1s
✓ idle                   glossary       PID 38554  TTY s002  CPU   0.0%  idle 12m
```

The title turns **red** whenever a session is waiting for your input.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/alt144/claude-dash/main/install.sh | bash
```

The installer:

1. Installs [SwiftBar](https://swiftbar.app) via Homebrew if you don't have it.
2. Copies the `claude-dash` script to `~/bin/claude-dash`.
3. Registers a SwiftBar plugin that refreshes the menu bar every 3 seconds.
4. Launches SwiftBar.

Re-running the same command updates everything in place.

## Requirements

- macOS with `python3` (included with the Xcode Command Line Tools).
- A recent version of [Claude Code](https://claude.com/claude-code). claude-dash reads
  the session files Claude Code writes to `~/.claude/sessions/` — if your version
  doesn't write them yet, the menu shows `∅` until you upgrade.
- No Python packages, no daemons, no network access. It only reads local files.

## Usage

The menu bar updates on its own. The same script also works as a CLI:

| Command | What it does |
|---|---|
| `claude-dash` | One-shot table of interactive sessions |
| `claude-dash --watch` | Live table in the terminal, refreshed every 2s |
| `claude-dash --all` | Include non-interactive (SDK / headless) sessions |

## Status meanings

| Icon | State | Meaning |
|---|---|---|
| ⏳ | waiting | Claude needs you — a permission prompt or a question (shown in red) |
| ⚡ | busy | Claude is actively working |
| ✓ | idle | Session is open, waiting for your next prompt |
| ? | stale | Session file exists but reports no recognizable status |

Sessions are ordered most-urgent-first: waiting, then busy, then idle.

## How it works

Claude Code writes a small JSON status file per session to `~/.claude/sessions/<pid>.json`.
claude-dash reads those files, drops entries whose process is no longer alive, enriches
each with TTY and CPU usage from `ps`, and renders the result — as a terminal table, or
in [SwiftBar's plugin format](https://github.com/swiftbar/SwiftBar#plugin-api) for the
menu bar. That's all: one ~220-line Python script, standard library only.

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/alt144/claude-dash/main/uninstall.sh | bash
```

Removes `~/bin/claude-dash` and the SwiftBar plugin. SwiftBar itself and your
`~/.claude` data are left untouched.

## Troubleshooting

- **Menu shows `∅` but I have sessions running** — check that `~/.claude/sessions/`
  contains `.json` files. If not, update Claude Code.
- **Nothing appears in the menu bar** — make sure SwiftBar is running (`open -a SwiftBar`)
  and that its plugin folder (SwiftBar → Preferences → Plugin Folder) contains
  `claude-dash.3s.sh`.
- **`claude-dash` not found in terminal** — add `~/bin` to your `PATH`:
  `echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc`
