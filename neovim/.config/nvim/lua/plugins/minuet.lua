-- LLM-backed completion, surfaced as a blink.cmp source
-- https://github.com/milanglacier/minuet-ai.nvim
-- API key is read from macOS Keychain (service: openrouter-api-key).
return {
  {
    "milanglacier/minuet-ai.nvim",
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
    opts = {
      keymap = {
        -- manually request minuet completions
        ["<A-y>"] = {
          function(cmp)
            cmp.show({
              providers = { "minuet" },
            })
          end,
        },
      },
      sources = {
        default = { "minuet" },
        providers = {
          minuet = {
            name = "minuet",
            module = "minuet.blink",
            async = true,
            timeout_ms = 3000, -- match request_timeout
            score_offset = 50, -- rank above LSP items
          },
        },
      },
      -- avoid an LLM request on every InsertEnter
      completion = {
        trigger = {
          prefetch_on_insert = false,
        },
      },
    },
  },
}
