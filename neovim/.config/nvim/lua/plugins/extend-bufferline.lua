-- https://github.com/akinsho/bufferline.nvim
return {
  "akinsho/bufferline.nvim",
  opts = {
    -- Transparent tabline: clear bg on every bufferline highlight group
    -- so the terminal background shows through.
    highlights = function(defaults)
      local hl = {}
      for name in pairs(defaults.highlights) do
        hl[name] = { bg = "NONE" }
      end
      return hl
    end,
  },
}
