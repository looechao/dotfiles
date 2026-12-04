return {
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      -- 不接管 f/t，保留原生字符跳转
      modes = { char = { enabled = false } },
      remote_op = { motion = true, restore = true },
    },
  },
  {
    "rainzm/flash-zh.nvim",
    dependencies = "folke/flash.nvim",
    event = "VeryLazy",
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash-zh").jump({ chinese_only = false })
        end,
        desc = "Flash 中文跳转",
      },
    },
  },
}
