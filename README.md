# Dotfiles 
My personal configurations directory


## Install Stow
```
brew install stow
```

## Clone the Repo
Clone it into your home folder. Stow links into the folder above the repo, so
the repo must be `~/dotfiles`.
```
git clone https://github.com/diwash007/dotfiles.git ~/dotfiles
```

## Run Stow command on the folder
Run it from the repo root, not from `.config`:
```
cd ~/dotfiles
stow .
```
This links `~/.zshrc`, `~/.p10k.zsh`, `~/.tmux.conf` and the `ghostty`,
`lazygit`, `nvim` and `rex` folders in `~/.config` to the files here.

Rex needs one more step for its Settings-window choices (font, theme, layout):
see [.config/rex/README.md](.config/rex/README.md).
