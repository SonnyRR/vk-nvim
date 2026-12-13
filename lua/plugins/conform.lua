local biome_config = vim.fn.stdpath 'config' .. '/biome.json'
local markdownlint_config = vim.fn.stdpath 'config' .. '/.markdownlint-cli2.yaml'

-- MSBuild / .NET XML-based document formats. Neovim still labels these `xml`,
-- but they belong to the .NET tooling (easy-dotnet's projx / Roslyn language
-- server), so xmlformatter must leave them alone.
local dotnet_xml_extensions = {
  csproj = true,
  fsproj = true,
  vbproj = true,
  vcxproj = true,
  njsproj = true,
  pyproj = true,
  shproj = true,
  wixproj = true,
  proj = true,
  props = true,
  targets = true,
  projitems = true,
  nuspec = true,
  resx = true,
  ruleset = true,
  runsettings = true,
  vsct = true,
  vsixmanifest = true,
  appxmanifest = true,
  wxs = true,
  slnx = true,
}

local function is_dotnet_xml(filename)
  local name = vim.fs.basename(filename)
  -- Sidecar user files, e.g. Foo.csproj.user / Foo.fsproj.user.
  if name:match '%.%a+proj%.user$' then
    return true
  end
  return dotnet_xml_extensions[vim.fn.fnamemodify(name, ':e')] == true
end

local M = {
  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>f',
        function()
          require('conform').format { async = true, lsp_format = 'fallback' }
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = function(bufnr)
        -- Disable "format_on_save lsp_fallback" for languages that don't
        -- have a well standardized coding style. You can add additional
        -- languages here or re-enable it for the disabled ones.
        local disable_filetypes = { c = true, cpp = true }
        local lsp_format_opt
        if disable_filetypes[vim.bo[bufnr].filetype] then
          lsp_format_opt = 'never'
        else
          lsp_format_opt = 'fallback'
        end
        return {
          timeout_ms = 500,
          lsp_format = lsp_format_opt,
        }
      end,
      formatters = {
        biome = {
          args = function(self, ctx)
            if self:cwd(ctx) then
              return { 'format', '--stdin-file-path', '$FILENAME' }
            end
            return {
              'format',
              '--stdin-file-path',
              '$FILENAME',
              '--config-path',
              biome_config,
            }
          end,
        },
        ['markdownlint-cli2'] = {
          -- `--config` is a base config: a local .markdownlint-cli2.yaml in the
          -- tool's cwd is merged on top and takes precedence.
          args = { '--fix', '--config', markdownlint_config, '$FILENAME' },
        },
        xmlformatter = {
          -- Skip MSBuild / .NET project files so easy-dotnet (projx / Roslyn)
          -- owns their formatting. With `lsp_format = 'fallback'` in both
          -- format-on-save and <leader>f, conform hands these buffers to the
          -- attached .NET language server instead of running xmlformatter.
          condition = function(_, ctx)
            return not is_dotnet_xml(vim.api.nvim_buf_get_name(ctx.buf))
          end,
          -- NOTE: option order matters — every flag must come BEFORE the
          -- trailing `-` (stdin marker), otherwise xmlformat eats them as
          -- junk after the input spec.
          args = {
            '--indent',
            '2',
            '--indent-char',
            ' ',
            '--selfclose', -- collapse <x></x> to <x/>
            '--preserve-attributes', -- no alphabetical attribute sorting
            '--blanks', -- keep blank separator lines
            '--disable-correction', -- don't reflow long prose onto one line
            '--eof-newline',
            '--preserve',
            'pre,notes', -- pass through xml:space-ish elements
            '-',
          },
        },
      },
      formatters_by_ft = {
        lua = { 'stylua' },
        elixir = { 'mix' },
        javascript = { 'biome' },
        javascriptreact = { 'biome' },
        typescript = { 'biome' },
        typescriptreact = { 'biome' },
        html = { 'biome' },
        css = { 'biome' },
        scss = { 'biome' },
        markdown = { 'markdownlint-cli2' },
        yaml = { 'biome' },
        ['yaml.github-actions'] = { 'actionlint' },
        dockerfile = { 'dockerfmt' },
        json = { 'biome' },
        jsonc = { 'biome' },
        json5 = { 'biome' },
        xml = { 'xmlformatter' },
      },
    },
  },
}

return M
-- vim: ts=2 sts=2 sw=2 et
