-- Rex key bindings migrated from Ghostty (~/.config/ghostty/config).
-- cmd+k stays on Rex's session picker (session.switch), by choice.

rex.bind("cmd+enter", "pane.split", { direction = "right" }) -- config:1635
rex.bind("cmd+a", "pane.select_all") -- config:1651
rex.bind("cmd+left", "pane.send_key", { key = "ctrl+a" }) -- config:1652 text:\x01
rex.bind("cmd+0", "client.font.reset") -- config:1654
rex.bind("cmd+2", "client.tab.goto", { index = 2 }) -- config:1655
rex.bind("shift+cmd+,", "client.config.reload") -- config:1657
rex.bind("alt+left", "pane.send_key", { key = "alt+b" }) -- config:1664 esc:b
rex.bind("cmd+4", "client.tab.goto", { index = 4 }) -- config:1667
rex.bind("shift+cmd+up", "client.prompt.previous") -- config:1669
rex.bind("ctrl+cmd+=", "pane.balance") -- config:1671
rex.bind("cmd+7", "client.tab.goto", { index = 7 }) -- config:1672
rex.bind("cmd+f", "client.window.fullscreen.toggle") -- config:1674
rex.bind("cmd+backspace", "pane.send_key", { key = "ctrl+u" }) -- config:1675 text:\x15
rex.bind("cmd+6", "client.tab.goto", { index = 6 }) -- config:1676
rex.bind("cmd+9", "client.tab.goto", { index = -1 }) -- config:1687
rex.bind("cmd+1", "client.tab.goto", { index = 1 }) -- config:1690
rex.bind("cmd+v", "pane.paste") -- config:1697
rex.bind("cmd+c", "pane.copy") -- config:1699
rex.bind("cmd+right", "pane.send_key", { key = "ctrl+e" }) -- config:1702 text:\x05
rex.bind("cmd+8", "client.tab.goto", { index = 8 }) -- config:1705
rex.bind("shift+cmd+down", "client.prompt.next") -- config:1707
rex.bind("alt+right", "pane.send_key", { key = "alt+f" }) -- config:1714 esc:f
rex.bind("cmd+n", "client.window.new") -- config:1715
rex.bind("cmd+5", "client.tab.goto", { index = 5 }) -- config:1718
rex.bind("cmd+3", "client.tab.goto", { index = 3 }) -- config:1719

-- cmd+p: open a new tab in the focused pane's directory, start `cc`
-- (claude --dangerously-skip-permissions ...) with the clipboard as the
-- first prompt, and leave a login shell in the tab after claude exits.
rex.action{
  name  = "claude_clipboard",
  title = "Claude: New Tab With Clipboard",
  run   = function(ctx, args)
    local clip, err = rex.exec({ "pbpaste" }, { timeout = 5 })
    if clip == nil then error(err, 0) end
    if not clip.ok then error(clip.stderr, 0) end

    local cwd = os.getenv("HOME")
    if ctx.block_id ~= nil then
      local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
      if p ~= nil and p.foreground ~= nil and p.foreground.cwd ~= nil then
        cwd = p.foreground.cwd
      end
    end

    -- bash -i loads ~/.bash_aliases, so `cc` expands. The clipboard goes in
    -- as $1, so no quoting of its contents is needed.
    local _, werr = rex.session.new_window{
      label  = "claude",
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = {
          cwd     = cwd,
          shell   = "none",
          command = { "/opt/homebrew/bin/bash", "-lic", 'cc "$1"; exec bash -l', "claude-clipboard", clip.stdout },
        },
      },
    }
    if werr ~= nil then error(werr, 0) end
  end,
}

rex.bind("cmd+p", "claude_clipboard")
