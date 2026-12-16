-- Reviewing what agents changed (OpenBot / Orca sessions edit the repo; nvim reviews it).

--- First remote base branch that exists: staging, then main, then master.
local function base_branch()
  local cwd = LazyVim.root.git()
  for _, ref in ipairs({ "origin/staging", "origin/main", "origin/master" }) do
    if vim.system({ "git", "rev-parse", "--verify", "--quiet", ref }, { cwd = cwd }):wait().code == 0 then
      return ref
    end
  end
end

--- Copies "@path/from/root:L10-20" (or ":L10") of the cursor line / visual selection,
--- ready to paste into an agent prompt.
local function copy_reference()
  local path = vim.fn.expand("%:p")
  local root = LazyVim.root.git()
  if root and vim.startswith(path, root .. "/") then
    path = path:sub(#root + 2)
  end
  local l1, l2 = vim.fn.line("v"), vim.fn.line(".")
  if l1 > l2 then
    l1, l2 = l2, l1
  end
  local ref = ("@%s:L%d"):format(path, l1) .. (l1 ~= l2 and ("-%d"):format(l2) or "")
  vim.fn.setreg("+", ref)
  vim.notify("Copied " .. ref)
  if vim.fn.mode():match("[vV\22]") then
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
  end
end

return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Diffview: uncommitted changes" },
      {
        "<leader>gV",
        function()
          local base = base_branch()
          if not base then
            vim.notify("No origin/staging, origin/main or origin/master", vim.log.levels.WARN)
            return
          end
          vim.cmd("DiffviewOpen " .. base .. "...HEAD")
        end,
        desc = "Diffview: branch vs base (staging/main)",
      },
      { "<leader>gF", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview: file history" },
    },
    opts = {
      keymaps = {
        view = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } } },
        file_panel = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } } },
        file_history_panel = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } } },
      },
    },
  },

  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>yr", copy_reference, mode = { "n", "x" }, desc = "Copy @file:line reference" },
    },
  },
}
