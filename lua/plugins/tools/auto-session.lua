---@type LazySpec
return {
  {
    'rmagatti/auto-session',
    lazy = false,
    opts = function()
      return {
        -- Preserve the layout requested by -c and +cmd. Nix wrappers also use --cmd.
        auto_restore = not vim.iter(vim.v.argv):any(function(arg)
          return arg == '-c' or vim.startswith(arg, '+')
        end),
        auto_create = function()
          if vim.fn.executable('git') == 0 then
            return false
          end
          local result = vim
            .system({ 'git', 'rev-parse', '--is-inside-work-tree' }, { text = true })
            :wait()
          return result.code == 0 and vim.trim(result.stdout or '') == 'true'
        end,
        close_unsupported_windows = { preserve_buftypes = { '' } },
        purge_after_minutes = 20160, -- two weeks
        continue_restore_on_error = false,
        legacy_cmds = false,
      }
    end,
  },
}
