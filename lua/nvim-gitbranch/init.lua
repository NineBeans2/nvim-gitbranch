local core = require("nvim-gitbranch.core")

local M = {}

--Expose core functions
M.name = core.name
M.dir = core.dir
M.detect = core.detect

return M
