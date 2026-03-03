local M = {}

M.name = function()
	local current_path = vim.fn.expand("%:p:h")

	if vim.b.gitbranch_pwd ~= current_path or not vim.b.gitbranch_path then
		M.detect(current_path)
	end

	if vim.b.gitbranch_path and vim.fn.filereadable(vim.b.gitbranch_path) == 1 then
		local file_content = vim.fn.readfile(vim.b.gitbranch_path)

		local branch = file_content[1] or ""

		if branch:match("^ref: ") then
			local ref_path = branch:sub(6) -- remove "ref: "

			-- remove possible prefixs refs/heads/, refs/remotes/, refs/tags/

			ref_path = ref_path:gsub("^refs/heads/", "")

			ref_path = ref_path:gsub("^refs/remotes/", "")

			ref_path = ref_path:gsub("^refs/tags/", "")

			return "[" .. ref_path .. "] "
		elseif branch:match("^%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x") then
			local short_hash = branch:sub(1, 7)

			return "[" .. short_hash .. "] "
		end
	end

	return ""
end

M.dir = function(path)
	local current_path = path

	local prev = ""

	local git_modules = current_path:match("/%.git/modules/")

	while current_path ~= prev do
		local git_path = current_path .. "/.git"

		local ftype = vim.fn.getftype(git_path)

		if
			ftype == "dir"
			and vim.fn.isdirectory(git_path .. "/objects") == 1
			and vim.fn.isdirectory(git_path .. "/refs") == 1
			and vim.fn.getfsize(git_path .. "/HEAD") > 10
		then
			return git_path
		elseif ftype == "file" then
			local content = vim.fn.readfile(git_path)

			local reldir = content[1] or ""

			if reldir:match("^gitdir: ") then
				return vim.fn.simplify(current_path .. "/" .. reldir:sub(9))
			end
		elseif
			git_modules
			and vim.fn.isdirectory(current_path .. "/objects") == 1
			and vim.fn.isdirectory(current_path .. "/refs") == 1
			and vim.fn.getfsize(current_path .. "/HEAD") > 10
		then
			return current_path
		end

		prev = current_path

		current_path = vim.fn.fnamemodify(current_path, ":h")
	end

	return ""
end

M.detect = function(path)
	vim.b.gitbranch_path = nil

	vim.b.gitbranch_pwd = vim.fn.expand("%:p:h")

	local git_dir = M.dir(path)

	if git_dir ~= "" then
		local head_path = git_dir .. "/HEAD"

		if vim.fn.filereadable(head_path) == 1 then
			vim.b.gitbranch_path = head_path
		end
	end
end

return M
