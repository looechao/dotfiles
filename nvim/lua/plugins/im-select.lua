return {
  "keaising/im-select.nvim",
  lazy = false,
  config = function()
    require("im_select").setup({
      -- macOS 上唯一能可靠切换 CJK 输入法的命令行工具
      default_command = "macism",
      -- 普通模式 / 命令行模式下强制切到英文
      default_im_select = "com.apple.keylayout.ABC",
      set_default_events = { "InsertLeave", "CmdlineLeave" },
      -- 回到插入模式时恢复上次用的输入法（中文就还是中文）
      set_previous_events = { "InsertEnter" },
      async_switch_im = true,
    })
  end,
}
