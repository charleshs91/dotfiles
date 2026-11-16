-- Sort JSON/YAML object keys (recursively) on demand via jq/yq.
-- Format-on-save stays with prettier (formatting.prettier extra); this is opt-in
-- so files like package.json or docker-compose.yml don't get reordered unexpectedly.
local sorters = {
  json = "jq_sort",
  jsonc = "jq_sort",
  json5 = "jq_sort",
  yaml = "yq_sort",
}

return {
  "stevearc/conform.nvim",
  opts = {
    formatters = {
      jq_sort = {
        command = "jq",
        args = { "--sort-keys", "--indent", "2", "." },
      },
      -- mikefarah/yq: preserves comments and handles multi-document files.
      yq_sort = {
        command = "yq",
        args = { "-P", "sort_keys(..)", "-" },
      },
    },
  },
  keys = {
    {
      "<leader>cj",
      function()
        local formatter = sorters[vim.bo.filetype]
        if not formatter then
          vim.notify("Not a JSON/YAML buffer", vim.log.levels.WARN)
          return
        end
        require("conform").format({ formatters = { formatter }, async = true })
      end,
      desc = "Sort JSON/YAML Keys",
    },
  },
}
