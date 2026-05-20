-- Keybindings Popup
-- Shows all keybindings in a floating window

local M = {}

function M.show_keybindings()
  local modes = { "n", "i", "v", "x", "s", "o", "c", "t" }
  local mode_names = {
    n = "NORMAL",
    i = "INSERT",
    v = "VISUAL",
    x = "V-BLOCK",
    s = "SELECT",
    o = "OP-PENDING",
    c = "COMMAND",
    t = "TERMINAL",
  }

  local lines = {}
  table.insert(lines, "Press q or <Esc> to close | / to search | j/k to scroll")
  table.insert(lines, string.rep("─", 76))
  table.insert(lines, "")

  for _, mode in ipairs(modes) do
    local keymaps = vim.api.nvim_get_keymap(mode)
    local buf_keymaps = vim.api.nvim_buf_get_keymap(0, mode)

    for _, km in ipairs(buf_keymaps) do
      km.buffer_local = true
      table.insert(keymaps, km)
    end

    if #keymaps > 0 then
      table.insert(lines, string.format("── %s MODE ──", mode_names[mode] or mode:upper()))
      table.insert(lines, "")

      table.sort(keymaps, function(a, b)
        return (a.lhs or "") < (b.lhs or "")
      end)

      for _, km in ipairs(keymaps) do
        local lhs = km.lhs or ""
        local rhs = km.rhs or (km.callback and "<Lua>") or ""
        local desc = km.desc or ""
        local buf_marker = km.buffer_local and "[buf]" or ""

        if #rhs > 25 then
          rhs = rhs:sub(1, 22) .. "..."
        end

        local line
        if desc ~= "" then
          line = string.format("  %-15s │ %-25s │ %s %s", lhs, rhs, desc, buf_marker)
        else
          line = string.format("  %-15s │ %-25s %s", lhs, rhs, buf_marker)
        end
        table.insert(lines, line)
      end
      table.insert(lines, "")
    end
  end

  local width = 80
  local height = math.min(#lines, math.floor(vim.o.lines * 0.8))
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].buftype = "nofile"

  local opts = {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " Keybindings ",
    title_pos = "center",
  }

  local win = vim.api.nvim_open_win(buf, true, opts)
  vim.wo[win].winblend = 10
  vim.wo[win].cursorline = true

  local close = function()
    vim.api.nvim_win_close(win, true)
  end

  vim.keymap.set("n", "q", close, { buffer = buf, silent = true })
  vim.keymap.set("n", "<Esc>", close, { buffer = buf, silent = true })
end

-- Create command
vim.api.nvim_create_user_command("Keybindings", M.show_keybindings, {})

-- Bind to <leader>k
vim.keymap.set("n", "<leader>k", M.show_keybindings, { desc = "Show all keybindings" })

return M
