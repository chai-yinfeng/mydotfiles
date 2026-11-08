return {
  {
    'sudo-tee/opencode.nvim',
    dependencies = { 'MeanderingProgrammer/render-markdown.nvim' },
    opts = {
      default_mode = 'plan',
      context = {
        cursor_data = {
          enabled = true,
          context_lines = 5,
        },
      },
    },
  },
}
