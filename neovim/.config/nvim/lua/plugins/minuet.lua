-- LLM-backed completion, surfaced as a blink.cmp source
-- https://github.com/milanglacier/minuet-ai.nvim
-- API key is read from macOS Keychain (service: openrouter-api-key), so the
-- plugin and its blink source are only enabled where `security` exists.
local has_keychain = require("config.util").has("security")

return {
  {
    "milanglacier/minuet-ai.nvim",
    cond = has_keychain,
    event = "InsertEnter",
    opts = {
      provider = "openai_compatible",
      request_timeout = 3,
      throttle = 1500, -- Increase to reduce costs and avoid rate limits
      debounce = 600, -- Increase to reduce costs and avoid rate limits
      provider_options = {
        openai_compatible = {
          name = "OpenRouter",
          api_key = function()
            return vim.trim(vim.fn.system({ "security", "find-generic-password", "-s", "openrouter-api-key", "-w" }))
          end,
          end_point = "https://openrouter.ai/api/v1/chat/completions",
          model = "deepseek/deepseek-v4.1-flash",
          optional = {
            max_tokens = 256,
            top_p = 0.9,
            provider = { sort = "throughput" },
            -- disable thinking to avoid first token latency
            reasoning_effort = "none",
          },
        },
      },
    },
  },
  {
    "saghen/blink.cmp",
    optional = true,
    -- A function, not a table: `cond` on this fragment would disable blink.cmp
    -- itself, so the minuet additions are skipped here instead.
    opts = function(_, opts)
      if not has_keychain then
        return
      end
      opts.keymap = opts.keymap or {}
      -- manually request minuet completions
      opts.keymap["<A-y>"] = {
        function(cmp)
          cmp.show({ providers = { "minuet" } })
        end,
      }
      opts.sources = opts.sources or {}
      opts.sources.default = opts.sources.default or {}
      table.insert(opts.sources.default, "minuet")
      opts.sources.providers = opts.sources.providers or {}
      opts.sources.providers.minuet = {
        name = "minuet",
        module = "minuet.blink",
        async = true,
        timeout_ms = 3000, -- match request_timeout
        score_offset = 50, -- rank above LSP items
      }
      -- avoid an LLM request on every InsertEnter
      opts.completion = opts.completion or {}
      opts.completion.trigger = opts.completion.trigger or {}
      opts.completion.trigger.prefetch_on_insert = false
    end,
  },
}
