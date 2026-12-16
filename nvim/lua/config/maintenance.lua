-- Headless maintenance, called by ~/dotfiles-pv/fix.sh (the `fix` alias):
--   nvim --headless "+Lazy! sync" +qa                                  (dashboard `s`)
--   nvim --headless "+lua require('config.maintenance').cli('treesitter')"  (dashboard `t`)
--   nvim --headless "+lua require('config.maintenance').cli('mason')"       (Mason `U`)
-- Each step exits 0 on success and 1 on failure.

local M = {}

local TIMEOUT = 10 * 60 * 1000

local function out(msg)
  io.stdout:write(msg .. "\n")
end

--- :TSUpdate, waiting for it to finish.
function M.treesitter()
  local ok, res = require("nvim-treesitter").update(nil, { summary = true }):pwait(TIMEOUT)
  if not ok or res == false then
    out("\ntreesitter: update failed " .. tostring(res or ""))
    return false
  end
  out("\ntreesitter: ok")
  return true
end

--- Mason `U`: refresh the registry, then install the latest version of every outdated package.
function M.mason()
  local registry = require("mason-registry")

  local done, reg_ok, reg_err = false, false, nil
  registry.update(function(success, res)
    done, reg_ok, reg_err = true, success, res
  end)
  if not vim.wait(TIMEOUT, function() return done end, 200) or not reg_ok then
    out("mason: registry update failed " .. vim.inspect(reg_err))
    return false
  end

  local installed = registry.get_installed_packages()
  local pending, updated, failed = 0, {}, {}
  for _, pkg in ipairs(installed) do
    local ok, current, latest = pcall(function()
      return pkg:get_installed_version(), pkg:get_latest_version()
    end)
    if not ok then
      table.insert(failed, pkg.name .. " (version check)")
    elseif current ~= latest and not pkg:is_installing() and pkg:is_installable({ version = latest }) then
      pending = pending + 1
      out(("mason: %s %s -> %s"):format(pkg.name, tostring(current), latest))
      pkg:install({}, function(success)
        table.insert(success and updated or failed, pkg.name)
        pending = pending - 1
      end)
    end
  end

  if not vim.wait(TIMEOUT, function() return pending == 0 end, 200) then
    table.insert(failed, "timeout")
  end
  out(("mason: %d checked, %d updated%s"):format(#installed, #updated, #failed > 0 and (", failed: " .. table.concat(failed, ", ")) or ""))
  return #failed == 0
end

--- Run one step and exit Neovim with its status.
---@param step "treesitter"|"mason"
function M.cli(step)
  local ok, res = pcall(M[step])
  if not ok then
    out(step .. ": " .. tostring(res))
  end
  vim.cmd(ok and res and "qa!" or "cq!")
end

return M
