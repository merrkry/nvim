---@type LazySpec
return {
  'okuuva/auto-save.nvim',
  cmd = 'ASToggle',
  event = { 'InsertLeave', 'TextChanged' },
  keys = {
    { '<localleader>S', '<cmd>ASToggle<CR>', desc = 'Toggle auto save' },
  },
  config = function()
    require('auto-save').setup({
      trigger_events = { defer_save = { 'InsertLeave' } },
      ---@param buf integer
      condition = function(buf)
        local bo = vim.bo[buf]
        return bo.buftype == '' and bo.filetype ~= 'gitcommit'
          and bo.filetype ~= 'oil' and not bo.readonly
          and vim.api.nvim_buf_get_name(buf) ~= ''
      end,
      noautocmd = true, -- Skip format on save.
      debounce_delay = 4000,
    })

    local group = vim.api.nvim_create_augroup('AutoSaveEvents', {})
    vim.api.nvim_create_autocmd('User', {
      pattern = 'AutoSaveWritePost',
      group = group,
      callback = function(event)
        local buf = event.data.saved_buffer
        if not vim.bo[buf].modified then
          require('config.save').watch(buf)
        end
      end,
    })
    vim.api.nvim_create_autocmd('User', {
      pattern = { 'AutoSaveEnable', 'AutoSaveDisable' },
      group = group,
      callback = function(event)
        vim.notify(event.match == 'AutoSaveEnable' and 'Auto save enabled' or 'Auto save disabled')
      end,
    })
  end,
}
