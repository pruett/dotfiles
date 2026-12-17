-- Migrated from Herdr (~/.config/herdr/config.toml) and Ghostty (~/.config/ghostty/config).

-- Herdr: prefix ctrl+a
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>f", "session.switch")
rex.bind("ctrl+a>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" }) -- vertical split
rex.bind("ctrl+a>-", "pane.split", { direction = "down" }) -- horizontal split
rex.bind("ctrl+a>n", "client.tab.new")
rex.bind("ctrl+a>shift+n", "session.new")
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })
rex.bind("ctrl+shift+h", "pane.resize", { direction = "left" })
rex.bind("ctrl+shift+j", "pane.resize", { direction = "down" })
rex.bind("ctrl+shift+k", "pane.resize", { direction = "up" })
rex.bind("ctrl+shift+l", "pane.resize", { direction = "right" })

-- Rex sends Ctrl-[ as ESC[91;5u; zsh vi-mode reads that as Esc + "u" (undo).
-- Send a plain Esc instead, like other terminals.
rex.bind("ctrl+[BracketLeft]", "pane.send_key", { key = "escape" })
