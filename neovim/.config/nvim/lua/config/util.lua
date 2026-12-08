-- Helpers for gating plugins on external tools (see lazy.nvim `cond`).
local M = {}

-- Checked when a command is not on $PATH, e.g. when Neovim is started from a
-- GUI that does not inherit the login shell's environment.
local fallback_dirs = { "~/.local/bin", "/opt/homebrew/bin", "/usr/local/bin" }

local cache = {}

--- Full path of an executable, or nil when it is not installed.
---@param cmd string
---@return string?
function M.exepath(cmd)
  if cache[cmd] == nil then
    local path = vim.fn.exepath(cmd)
    if path == "" then
      for _, dir in ipairs(fallback_dirs) do
        local candidate = vim.fn.expand(dir) .. "/" .. cmd
        if vim.fn.executable(candidate) == 1 then
          path = candidate
          break
        end
      end
    end
    cache[cmd] = path
  end
  return cache[cmd] ~= "" and cache[cmd] or nil
end

--- Whether an executable is installed.
---@param cmd string
---@return boolean
function M.has(cmd)
  return M.exepath(cmd) ~= nil
end

return M
