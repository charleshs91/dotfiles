-- https://github.com/wojciech-kulik/xcodebuild.nvim
return {
  {
    "wojciech-kulik/xcodebuild.nvim",
    dependencies = { "ibhagwan/fzf-lua", "MunifTanjim/nui.nvim" },
    -- Only enable where Xcode tooling exists (macOS).
    cond = function()
      return require("config.util").has("xcodebuild")
    end,
    ft = { "swift", "objc", "objcpp" },
    cmd = { "XcodebuildSetup", "XcodebuildPicker", "XcodebuildBuild", "XcodebuildBuildRun", "XcodebuildTest" },
    opts = {},
    config = function(_, opts)
      require("xcodebuild").setup(opts)
      -- Register the lldb-dap adapter and Swift launch config when nvim-dap is present.
      if pcall(require, "dap") then
        require("xcodebuild.integrations.dap").setup()
      end
    end,
    keys = {
      { "<leader>X", nil, desc = "Xcodebuild" },
      { "<leader>XX", "<cmd>XcodebuildPicker<cr>", desc = "Show actions" },
      { "<leader>Xs", "<cmd>XcodebuildSetup<cr>", desc = "Setup project" },
      { "<leader>Xb", "<cmd>XcodebuildBuild<cr>", desc = "Build" },
      { "<leader>Xr", "<cmd>XcodebuildBuildRun<cr>", desc = "Build & run" },
      { "<leader>Xt", "<cmd>XcodebuildTest<cr>", desc = "Run tests" },
      { "<leader>XT", "<cmd>XcodebuildTestClass<cr>", desc = "Test class" },
      { "<leader>Xl", "<cmd>XcodebuildToggleLogs<cr>", desc = "Toggle logs" },
      { "<leader>Xd", "<cmd>XcodebuildSelectDevice<cr>", desc = "Select device" },
      { "<leader>Xq", "<cmd>XcodebuildQuickfixLine<cr>", desc = "Quickfix line" },
      {
        "<leader>XD",
        function()
          require("xcodebuild.integrations.dap").build_and_debug()
        end,
        desc = "Build & debug",
      },
      { "<leader>Xc", "<cmd>XcodebuildCancel<cr>", desc = "Cancel" },
    },
  },

  -- Swift parser: needed for Quick-framework test results.
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "swift" } },
  },
}
