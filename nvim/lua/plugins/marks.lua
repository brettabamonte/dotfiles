return {
    dir = vim.fn.stdpath("config") .. "/lua/marks",
    name = "marks",
    config = function()
        local marks = require("marks")
        marks.setup()
    end,
}
