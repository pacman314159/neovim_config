return {
  'ggandor/leap.nvim',
  enabled = true,
  config = function()
    require('leap').create_default_mappings()

    vim.keymap.set('n', 's', '<Plug>(leap)')
    vim.keymap.set('n', 'S', '<Plug>(leap-from-window)')
    vim.api.nvim_set_hl(0, 'LeapBackdrop', { fg = '#606060' })
    -- vim.api.nvim_set_hl(0, 'LeapBackdrop', { link = 'Comment' })
    vim.api.nvim_set_hl(0, 'LeapLabel', { fg = '#ff7f00' })

    -- Exclude uppercase letters from label targets
    -- local lowercase_labels = "fjdksaghaurieowqpitybvmcxzn789456123"
    -- require('leap').opts.labels = lowercase_labels
    -- require('leap').opts.safe_labels = lowercase_labels

  end
}
