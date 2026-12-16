# Neovim

LazyVim + camada fina para PHP/Laravel. Backup via `bkp` (a pasta não é repositório git).

## Estrutura

```
lua/config/
  lazy.lua       extras do LazyVim habilitadas
  options.lua    só o que difere do padrão do LazyVim (indent 4, undodir, etc.)
  keymaps.lua    só o que o LazyVim não tem
  autocmds.lua   dim do fundo quando perde o foco (casa com o tmux)
lua/plugins/
  php.lua        intelephense, formatação, PHPStan, laravel.nvim, Pest, Xdebug
  lsp.lua        sem inlay hints, sem file watching
  colorscheme.lua, snacks.lua, editor.lua, coding.lua, blink.lua, treesitter.lua,
  review.lua     diffview + copiar referência @arquivo:linha
  virt-column.lua, disabled.lua, disable-jsonc.lua
snippets/        snippets VSCode próprios
```

Padrões do LazyVim: https://www.lazyvim.org (keymaps: `<leader>?` / which-key).

## PHP / Laravel

- LSP: Intelephense premium (`~/.config/intelephense/licence.txt`).
- Formatar: `<leader>cf` (sem format-on-save). O conform escolhe pelo projeto:
  - `.php-cs-fixer(.dist).php` na raiz → `phpcbf --standard=PSR12` (se houver `vendor/bin/phpcbf`) + `php-cs-fixer`
  - senão → Laravel Pint
- Lint: PHPStan ao salvar, só se a raiz tiver `phpstan.neon(.dist)` e `vendor/bin/phpstan`.
- Laravel (só com `artisan` no cwd): `<leader>ll` picker, `la` artisan, `lr` routes, `lm` related, `lk` make.
- Testes e debug não rodam no nvim (ficam com os agentes / terminal).

## Revisão (fluxo com agentes)

Os agentes (OpenBot / sessões do Orca) editam o repo; o nvim revisa.

| Atalho | Ação |
|---|---|
| `<leader>gv` | Diffview: mudanças não commitadas |
| `<leader>gV` | Diffview: branch atual vs `origin/staging` (ou `main`/`master`), via merge-base |
| `<leader>gF` | Diffview: histórico do arquivo |
| `q` | fecha o Diffview |
| `<leader>yr` | copia `@caminho:L10-20` da linha/seleção para colar no prompt do agente |

Markdown dos agentes (briefings, handoffs, PRs) é renderizado no buffer pelo render-markdown (extra `lang.markdown`).

## Atalhos próprios

| Atalho | Ação |
|---|---|
| `<C-p>` / `<C-e>` | arquivos / buffers (Snacks) |
| `<Tab>` / `<S-Tab>` | próximo / anterior buffer |
| `<C-t>` | terminal flutuante (Snacks) |
| `<c-f>` | Hop pattern |
| `<leader>ha` / `<leader>hl` | Harpoon: marcar / menu |
| `<leader>ta` | Aerial (outline) |
| `<leader>rl` / `<leader>rf` | substituir na linha / no arquivo |
| `<leader>xd` | diagnósticos na loclist |
| `J` / `K` (visual) | mover seleção |
| `dw` | apagar palavra para trás |
