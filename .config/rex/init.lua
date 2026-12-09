-- Rex config, migrated from ~/.tmux.conf (-> ~/dotfiles/.tmux.conf)
-- and ~/.config/ghostty/config (same as ~/dotfiles/.config/ghostty/config).

---------------------------------------------------------------------------
-- tmux (prefix ctrl+space)
---------------------------------------------------------------------------
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" }) -- ~/.tmux.conf:13
rex.bind("ctrl+space>\\", "pane.split", { direction = "right" })           -- ~/.tmux.conf:19
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })             -- ~/.tmux.conf:20
rex.bind("ctrl+space>r", "client.config.reload")                           -- ~/.tmux.conf:47
rex.bind("ctrl+space>x", "pane.close")                                     -- ~/.tmux.conf:50
rex.bind("ctrl+space>z", "pane.zoom")                                      -- tmux default: resize-pane -Z
rex.bind("shift+cmd+r", "session.rename")
rex.bind("ctrl+space>shift+4", "session.rename")                           -- tmux default: prefix $
rex.bind("alt+cmd+r", "client.tab.rename")
rex.bind("ctrl+space>,", "client.tab.rename")                              -- tmux default: prefix , (window)

-- Lazygit in a floating pane, like tmux's display-popup (~/.tmux.conf:113):
-- the whole window, in the current pane's directory, closed when lazygit exits.
-- One per tab: if this tab already has it open, it is brought back to the front.
local LAZYGIT = "Lazygit"

local function window_of(view, block_id)
  for _, window in ipairs(view and view.windows or {}) do
    for _, layer in ipairs(window.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        if block.block_id == block_id then return window end
      end
    end
  end
end

local function open_lazygit(window)
  for _, layer in ipairs(window and window.layers or {}) do
    if layer.kind == "floating" then
      for _, block in ipairs(layer.blocks or {}) do
        if block.label == LAZYGIT then return layer.layer_id, block.block_id end
      end
    end
  end
end

rex.action{
  name = "lazygit",
  title = "Lazygit",
  run = function(ctx)
    local window = window_of(rex.call("session.view", { session_id = ctx.session_id }), ctx.block_id)
    local layer_id, block_id = open_lazygit(window)
    if layer_id then
      rex.call("session.raise_layer", { session_id = ctx.session_id, layer_id = layer_id })
      assert(rex.call("session.focus_block", { session_id = ctx.session_id, block_id = block_id }))
      return
    end
    local info = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
    local fg = info and (info.foreground or info.child)
    assert(rex.call("session.new_layer", {
      session_id = ctx.session_id,
      window_id = window and window.window_id or nil,
      bounds = { 0, 0, 1, 1 },
      focus = true,
      layout = { block = {
        flavor = "com.superlogical.terminal.shell",
        label = LAZYGIT,
        options = {
          command = { "/bin/sh", "-c", 'exec "$HOME/.config/lazygit/lazygit.sh"' },
          interactive = true, -- read ~/.zshrc first: it puts Homebrew on PATH
          cwd = fg and fg.cwd or nil,
        },
      } },
    }))
  end,
}
rex.bind("cmd+l", "lazygit")
rex.bind("ctrl+space>g", "lazygit")

-- Vim-aware pane navigation (~/.tmux.conf:26-31, pairs with nvim-tmux-navigation).
-- alt+h/j/k/l goes to Vim when the pane runs it, and moves pane focus otherwise.
-- The test is tmux's is_vim, run against the pane's tty.
local IS_VIM = [=[tty=$(/bin/ps -o tty= -p "$1" | /usr/bin/tr -d ' ') && [ -n "$tty" ] && /bin/ps -o state= -o comm= -t "$tty" | /usr/bin/grep -iqE '^[^TXZ ]+ +([^ ]*/)?g?(view|n?vim?x?)(diff)?$']=]

local function pane_runs_vim(block_id)
  local info = rex.block.call("com.superlogical.terminal", "process", { block_id = block_id })
  local pid = info and info.foreground and info.foreground.pid
  if not pid then return false end
  local result = rex.exec{ "/bin/sh", "-c", IS_VIM, "sh", tostring(pid) }
  return result ~= nil and result.ok
end

local VIM_KEYS = { left = "alt+h", down = "alt+j", up = "alt+k", right = "alt+l" }

rex.action{
  name = "vim_navigate",
  title = "Navigate Pane or Vim Split",
  args = { direction = "string" },
  run = function(ctx, args)
    if pane_runs_vim(ctx.block_id) then
      rex.client.queue("pane.send_key", { key = VIM_KEYS[args.direction] })
    else
      rex.client.queue("pane.focus", { direction = args.direction, wrap = true })
    end
  end,
}

rex.bind("alt+h", "vim_navigate", { direction = "left" })  -- ~/.tmux.conf:28
rex.bind("alt+j", "vim_navigate", { direction = "down" })  -- ~/.tmux.conf:29
rex.bind("alt+k", "vim_navigate", { direction = "up" })    -- ~/.tmux.conf:30
rex.bind("alt+l", "vim_navigate", { direction = "right" }) -- ~/.tmux.conf:31

---------------------------------------------------------------------------
-- Ghostty
---------------------------------------------------------------------------
rex.bind("cmd+backspace", "pane.send_key", { key = "ctrl+u" }) -- ~/.config/ghostty/config:21 (text:\x15)
rex.bind("alt+backspace", "pane.send_key", { key = "ctrl+w" }) -- ~/.config/ghostty/config:22 (text:\x17)
