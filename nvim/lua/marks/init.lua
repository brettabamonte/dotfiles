local M = {}

M.marks = {}
M.current_index = 0
M.ns = vim.api.nvim_create_namespace("custom_marks")

local function update_highlights()
    -- Clear all existing highlights
    for _, mark in ipairs(M.marks) do
        if mark.extmark_id and vim.api.nvim_buf_is_valid(mark.buf) then
            pcall(vim.api.nvim_buf_del_extmark, mark.buf, M.ns, mark.extmark_id)
        end
        mark.extmark_id = nil
    end

    -- Re-add highlights for marks in loaded buffers
    for _, mark in ipairs(M.marks) do
        if vim.api.nvim_buf_is_valid(mark.buf) and vim.api.nvim_buf_is_loaded(mark.buf) then
            local ok, id = pcall(vim.api.nvim_buf_set_extmark, mark.buf, M.ns, mark.row - 1, 0, {
                line_hl_group = "MarkLine",
                sign_text = "●",
                sign_hl_group = "MarkSign",
            })
            if ok then
                mark.extmark_id = id
            end
        end
    end
end

function M.add_mark()
    local buf = vim.api.nvim_get_current_buf()
    local pos = vim.api.nvim_win_get_cursor(0)
    local filename = vim.api.nvim_buf_get_name(buf)

    -- Check if mark already exists at this location
    for i, mark in ipairs(M.marks) do
        if mark.file == filename and mark.row == pos[1] then
            M.delete_mark(i)
            vim.notify("Mark removed (" .. #M.marks .. ")", vim.log.levels.INFO)
            return
        end
    end

    local line_content = vim.api.nvim_buf_get_lines(buf, pos[1] - 1, pos[1], false)[1] or ""

    table.insert(M.marks, {
        buf = buf,
        file = filename,
        row = pos[1],
        col = pos[2],
        content = line_content,
    })

    M.current_index = #M.marks
    update_highlights()
    vim.notify("Mark added (" .. #M.marks .. ")", vim.log.levels.INFO)
end

function M.goto_mark(index)
    if #M.marks == 0 then
        vim.notify("No marks set", vim.log.levels.WARN)
        return
    end

    local mark = M.marks[index]
    if not mark then return end

    M.current_index = index

    -- Open file if needed
    if vim.api.nvim_buf_get_name(0) ~= mark.file then
        vim.cmd("edit " .. vim.fn.fnameescape(mark.file))
    end

    vim.api.nvim_win_set_cursor(0, { mark.row, mark.col })
end

function M.next_mark()
    if #M.marks == 0 then
        vim.notify("No marks set", vim.log.levels.WARN)
        return
    end

    M.current_index = M.current_index % #M.marks + 1
    M.goto_mark(M.current_index)
end

function M.prev_mark()
    if #M.marks == 0 then
        vim.notify("No marks set", vim.log.levels.WARN)
        return
    end

    M.current_index = M.current_index - 1
    if M.current_index < 1 then
        M.current_index = #M.marks
    end
    M.goto_mark(M.current_index)
end

function M.delete_mark(index)
    if M.marks[index] then
        local mark = M.marks[index]
        if mark.extmark_id and vim.api.nvim_buf_is_valid(mark.buf) then
            pcall(vim.api.nvim_buf_del_extmark, mark.buf, M.ns, mark.extmark_id)
        end
        table.remove(M.marks, index)
        if M.current_index > #M.marks then
            M.current_index = #M.marks
        end
        update_highlights()
    end
end

function M.clear_marks()
    -- Clear all highlights
    for _, mark in ipairs(M.marks) do
        if mark.extmark_id and vim.api.nvim_buf_is_valid(mark.buf) then
            pcall(vim.api.nvim_buf_del_extmark, mark.buf, M.ns, mark.extmark_id)
        end
    end
    M.marks = {}
    M.current_index = 0
    vim.notify("All marks cleared", vim.log.levels.INFO)
end

function M.show_ui()
    if #M.marks == 0 then
        vim.notify("No marks set", vim.log.levels.WARN)
        return
    end

    local total_width = math.floor(vim.o.columns * 0.8)
    local total_height = math.floor(vim.o.lines * 0.7)
    local list_width = math.floor(total_width * 0.4)
    local preview_width = total_width - list_width - 1
    local row = math.floor((vim.o.lines - total_height) / 2)
    local col = math.floor((vim.o.columns - total_width) / 2)

    -- Build marks list
    local lines = {}
    for i, mark in ipairs(M.marks) do
        local filename = vim.fn.fnamemodify(mark.file, ":t")
        if #filename > list_width - 12 then
            filename = filename:sub(1, list_width - 15) .. "..."
        end
        local prefix = M.current_index == i and "→ " or "  "
        local line = string.format("%s%d. %s:%d", prefix, i, filename, mark.row)
        table.insert(lines, line)
    end

    -- Create list buffer
    local list_buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(list_buf, 0, -1, false, lines)
    vim.bo[list_buf].modifiable = false
    vim.bo[list_buf].buftype = "nofile"

    -- Create preview buffer
    local preview_buf = vim.api.nvim_create_buf(false, true)
    vim.bo[preview_buf].buftype = "nofile"

    -- Create list window
    local list_win = vim.api.nvim_open_win(list_buf, true, {
        relative = "editor",
        width = list_width,
        height = total_height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
        title = " Marks ",
        title_pos = "center",
    })
    vim.wo[list_win].cursorline = true

    -- Create preview window
    local preview_win = vim.api.nvim_open_win(preview_buf, false, {
        relative = "editor",
        width = preview_width,
        height = total_height,
        row = row,
        col = col + list_width + 2,
        style = "minimal",
        border = "rounded",
        title = " Preview ",
        title_pos = "center",
    })

    local function update_preview()
        local cursor = vim.api.nvim_win_get_cursor(list_win)
        local index = cursor[1]
        if index < 1 or index > #M.marks then return end

        local mark = M.marks[index]
        local preview_lines = {}
        local context = math.floor(total_height / 2)

        -- Try to read from buffer or file
        local source_lines = {}
        if vim.api.nvim_buf_is_valid(mark.buf) and vim.api.nvim_buf_is_loaded(mark.buf) then
            source_lines = vim.api.nvim_buf_get_lines(mark.buf, 0, -1, false)
        elseif vim.fn.filereadable(mark.file) == 1 then
            source_lines = vim.fn.readfile(mark.file)
        end

        if #source_lines > 0 then
            local start_line = math.max(1, mark.row - context)
            local end_line = math.min(#source_lines, mark.row + context)

            for i = start_line, end_line do
                local prefix = i == mark.row and "→ " or "  "
                local line_num = string.format("%4d", i)
                local content = source_lines[i] or ""
                table.insert(preview_lines, prefix .. line_num .. " │ " .. content)
            end

            -- Set filetype for syntax highlighting
            local ft = vim.filetype.match({ filename = mark.file }) or ""
            vim.bo[preview_buf].modifiable = true
            vim.api.nvim_buf_set_lines(preview_buf, 0, -1, false, preview_lines)
            vim.bo[preview_buf].modifiable = false

            -- Highlight the marked line
            local highlight_line = mark.row - start_line
            vim.api.nvim_buf_clear_namespace(preview_buf, M.ns, 0, -1)
            if highlight_line >= 0 and highlight_line < #preview_lines then
                vim.api.nvim_buf_add_highlight(preview_buf, M.ns, "MarkLine", highlight_line, 0, -1)
            end
        end

        -- Update window title with filename
        vim.api.nvim_win_set_config(preview_win, {
            relative = "editor",
            width = preview_width,
            height = total_height,
            row = row,
            col = col + list_width + 2,
            title = " " .. vim.fn.fnamemodify(mark.file, ":t") .. " ",
            title_pos = "center",
        })
    end

    -- Initial preview
    local start_pos = M.current_index > 0 and M.current_index or 1
    vim.api.nvim_win_set_cursor(list_win, { start_pos, 0 })
    update_preview()

    -- Update preview on cursor move
    vim.api.nvim_create_autocmd("CursorMoved", {
        buffer = list_buf,
        callback = update_preview,
    })

    local function close()
        vim.api.nvim_win_close(preview_win, true)
        vim.api.nvim_win_close(list_win, true)
    end

    local function select()
        local cursor = vim.api.nvim_win_get_cursor(list_win)
        local index = cursor[1]
        if index >= 1 and index <= #M.marks then
            close()
            M.goto_mark(index)
        end
    end

    local function delete()
        local cursor = vim.api.nvim_win_get_cursor(list_win)
        local index = cursor[1]
        if index >= 1 and index <= #M.marks then
            M.delete_mark(index)
            close()
            if #M.marks > 0 then
                M.show_ui()
            end
        end
    end

    vim.keymap.set("n", "<CR>", select, { buffer = list_buf, silent = true })
    vim.keymap.set("n", "q", close, { buffer = list_buf, silent = true })
    vim.keymap.set("n", "<Esc>", close, { buffer = list_buf, silent = true })
    vim.keymap.set("n", "d", delete, { buffer = list_buf, silent = true })
end

function M.setup()
    -- Define highlight groups
    vim.api.nvim_set_hl(0, "MarkLine", { bg = "#2d4f2d" })
    vim.api.nvim_set_hl(0, "MarkSign", { fg = "#73d973" })

    vim.keymap.set("n", "<leader>m", M.add_mark, { desc = "Marks: Add mark" })
    vim.keymap.set("n", "<leader>M", M.show_ui, { desc = "Marks: Show UI" })
    vim.keymap.set("n", "<C-n>", M.next_mark, { desc = "Marks: Next" })
    vim.keymap.set("n", "<C-p>", M.prev_mark, { desc = "Marks: Previous" })
    vim.keymap.set("n", "<leader>mc", M.clear_marks, { desc = "Marks: Clear all" })
end

return M
