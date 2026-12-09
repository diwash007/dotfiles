-- Prefix ctrl+space, as in tmux. Pressed twice, it reaches the program.
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })
rex.bind("ctrl+space>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>r", "client.config.reload")
rex.bind("ctrl+space>x", "pane.close")
rex.bind("ctrl+space>z", "pane.zoom")

rex.bind("shift+cmd+r", "session.rename")
rex.bind("ctrl+space>shift+4", "session.rename") -- prefix $
rex.bind("alt+cmd+r", "client.tab.rename")
rex.bind("ctrl+space>,", "client.tab.rename")

-- Lazygit over the whole tab, in the current pane's directory. One per tab:
-- pressing the key again brings the open one back to the front.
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
          interactive = true, -- ~/.zshrc puts Homebrew on PATH
          cwd = fg and fg.cwd or nil,
        },
      } },
    }))
  end,
}
rex.bind("cmd+l", "lazygit")
rex.bind("ctrl+space>g", "lazygit")

-- alt+h/j/k/l goes to vim when the pane runs it (tmux's is_vim test on the
-- pane's tty) and moves Rex focus otherwise. nvim moves on to Rex panes itself.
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
rex.bind("alt+h", "vim_navigate", { direction = "left" })
rex.bind("alt+j", "vim_navigate", { direction = "down" })
rex.bind("alt+k", "vim_navigate", { direction = "up" })
rex.bind("alt+l", "vim_navigate", { direction = "right" })

rex.bind("cmd+backspace", "pane.send_key", { key = "ctrl+u" }) -- delete to line start
rex.bind("alt+backspace", "pane.send_key", { key = "ctrl+w" }) -- delete previous word
