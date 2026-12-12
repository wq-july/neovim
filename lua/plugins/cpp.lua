return {
  -- 测试框架：键位与 trouble 集成来自 LazyVim 的 test.core extra（见 lazyvim.json）
  {
    "nvim-neotest/neotest",
    dependencies = {
      "alfaix/neotest-gtest",
      "nvim-neotest/neotest-python",
    },
    opts = {
      adapters = {
        ["neotest-gtest"] = {
          debug_adapter = "codelldb",
        },
        ["neotest-python"] = {
          dap = { justMyCode = false },
        },
      },
    },
  },

  -- clangd 扩展视图：:ClangdAST / :ClangdTypeHierarchy / :ClangdSymbolInfo / :ClangdMemoryUsage
  {
    "dchinmay2/clangd_extensions.nvim",
    ft = { "c", "cpp", "objc", "objcpp", "cuda" },
    opts = {
      symbol_info = { border = "rounded" },
      memory_usage = { border = "rounded" },
    },
  },

  -- 独立 CMake 工程的 configure/build/run；colcon/catkin 工作区仍用命令行
  {
    "Civitasv/cmake-tools.nvim",
    cmd = { "CMakeGenerate", "CMakeBuild", "CMakeRun", "CMakeDebug", "CMakeSelectBuildTarget", "CMakeSelectLaunchTarget" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
  },
}
