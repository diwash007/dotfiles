# Rex

Config for the Rex terminal multiplexer. This folder is stowed with the rest of
the repo, so it is `~/.config/rex`.

| File | What it holds |
| --- | --- |
| `init.lua` | Key bindings, migrated from tmux and Ghostty. |
| `settings.plist` | Choices from Rex's Settings window: font, font size, themes, cursor, tab and pane layout. |
| `rex-settings` | Saves `settings.plist` from Rex and applies it back. |
| `.gitignore` | Keeps anything else Rex writes into this folder out of the repo. |

## Why settings live in a separate file

Rex stores what you pick in its Settings window in macOS preferences
(`com.superlogical.rex`), not in `init.lua`, and `init.lua` cannot set those
values yet. A stowed symlink to the preferences file does not work either,
because macOS rewrites the file and replaces the link. So `rex-settings` copies
the chosen keys between Rex's preferences and `settings.plist`.

## After changing something in Rex Settings

```sh
~/.config/rex/rex-settings save
git diff .config/rex/settings.plist   # check it, then commit
```

`save` writes only the keys listed in `TRACKED` at the top of `rex-settings`.
If Rex has keys the script doesn't know, `save` lists them. Add one to
`TRACKED` only if it is a setting you chose, not state Rex keeps on its own.
`save` refuses to write anything if a tracked value contains your home folder
path or user name.

## On a new machine

1. Install the font named by `Workspace.terminalFontName` in `settings.plist`,
   for example `brew install --cask font-jetbrains-mono-nerd-font`.
2. Stow the repo: `stow .` from the repo root.
3. Quit Rex, run `~/.config/rex/rex-settings apply`, then open Rex.

`apply` sets only the keys in `settings.plist` and keeps Rex's other
preferences as they are.

## What stays out of the repo

- Window positions, the last focused session, activity history, update checks,
  server routes and sync hosts. These are per-machine state and hold session
  IDs and paths.
- Any file in this folder other than the ones in the table above (see `.gitignore`).

## Key bindings

The prefix is ctrl+space, as it was in tmux.

| Keys | Action |
| --- | --- |
| ctrl+space, ctrl+space | Send ctrl+space to the program |
| ctrl+space, `\` | Split right |
| ctrl+space, `-` | Split down |
| ctrl+space, r | Reload the config |
| ctrl+space, x | Close the pane |
| ctrl+space, z | Zoom the pane, or unzoom it |
| shift+cmd+r, or ctrl+space, $ | Rename the session |
| alt+cmd+r, or ctrl+space, `,` | Rename the tab (a tmux window) |
| cmd+l, or ctrl+space, g | Lazygit in a floating pane, in the current pane's folder |
| alt+h / alt+j / alt+k / alt+l | Move between nvim windows and Rex panes |
| cmd+backspace | Delete to the start of the line (sends ctrl+u) |
| alt+backspace | Delete the previous word (sends ctrl+w) |

alt+h/j/k/l comes from [rex-nav.nvim](https://github.com/diwash007/rex-nav.nvim).
When the pane's foreground program is nvim, Rex sends nvim the key and nvim
moves between its windows; otherwise Rex moves focus to the next pane.
At nvim's edge, nvim runs `rex focus <direction>` to move on to the next Rex
pane (see the alt+h/j/k/l mappings in `.config/nvim/init.lua`; inside tmux they
still hand off to tmux through nvim-tmux-navigation).

`init.lua` loads the plugin's Rex side from nvim's copy of the plugin by adding
it to `package.path`. On a machine where nvim hasn't installed the plugin yet,
`init.lua` skips the alt+h/j/k/l bindings and loads the rest.

cmd+l (or ctrl+space, g) runs `~/.config/lazygit/lazygit.sh` in a floating layer that covers
the whole window, like the old tmux popup. It reads `~/.zshrc` first, because
that is where Homebrew is put on PATH. The layer closes when lazygit exits.
Each tab gets one: pressing the key again brings the open one back to the front.
