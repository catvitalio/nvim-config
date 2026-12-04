return {
  'f-person/git-blame.nvim',
  event = { 'BufReadPost', 'BufNewFile' },
  opts = {
    enabled = true,
    highlight_group = 'GitBlame',
    message_template = '<author> • <date> • <summary>',
    date_format = '%d.%m.%Y',
  },
}
