require "nvchad.autocmds"

-- open nvim-tree on startup; keep focus on the buffer unless a directory was given
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function(data)
    local is_dir = vim.fn.isdirectory(data.file) == 1
    local is_file = data.file ~= "" and not is_dir -- new (not yet existing) files count too
    if is_dir then
      vim.cmd.cd(data.file)
    elseif is_file then
      -- file outside cwd (e.g. `sudo nvim /etc/systemd/system/foo.service` from ~):
      -- root the tree at the file's directory instead of cwd
      local parent = vim.fn.fnamemodify(data.file, ":p:h")
      if vim.fn.isdirectory(parent) == 1 and not vim.fs.relpath(vim.fn.getcwd(), parent) then
        vim.cmd.cd(parent)
      end
    end
    -- tree.open() always focuses the tree; jump back to the (file or empty) buffer
    -- unless a directory was given
    require("nvim-tree.api").tree.open()
    if not is_dir then
      vim.cmd.wincmd "p"
    end
  end,
})
