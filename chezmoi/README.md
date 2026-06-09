# dotfiles

Личные конфиги macOS, синхронизируемые между ноутбуками через [chezmoi](https://www.chezmoi.io/).

Один git-репозиторий → на любом маке одна команда разворачивает идентичное окружение.

## Что синхронизируется

| Инструмент | Статус |
|------------|--------|
| VSCode (`settings.json`) | ✅ |
| VSCode (`keybindings.json`) | ✅ |
| VSCode-расширения | ✅ (см. ниже) |
| iTerm2 | ⏳ план |
| Ghostty | ⏳ план |
| zsh (`.zshrc`, `.zprofile`) | ⏳ план |
| git (`.gitconfig`) | ⏳ план |
| Claude Code (`~/.claude`) | ⏳ план |

## Новая машина

Одной командой на чистом маке (скрипт тянется с GitHub):

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/isuvorov/dotfiles/main/init.sh)"
```

Скрипт `init.sh` поставит Homebrew (если нет), chezmoi, и выполнит:

```sh
chezmoi init --apply --source ~/bash/chezmoi isuvorov
```

`--source` указывает нестандартный каталог-источник `~/bash/chezmoi` при первом
init. Дальше путь сохраняется через `.chezmoi.toml.tmpl` (см. ниже) и флаг больше
не нужен.

## Ежедневный цикл

```sh
chezmoi update              # git pull + apply (забрать изменения с других машин)
chezmoi add <файл>          # взять текущий файл из системы в репо
chezmoi edit <файл>         # править ИСТОЧНИК файла (не оригинал)
chezmoi diff                # что изменится при apply
chezmoi apply               # применить изменения из репо в систему
```

Закоммитить и расшарить изменения:

```sh
chezmoi cd                  # перейти в ~/bash/chezmoi
git add -A && git commit -m "..." && git push
exit
```

## Устройство

Источник chezmoi лежит в `~/bash/chezmoi` (не в дефолтном `~/.local/share/chezmoi`).

### Конвенции имён chezmoi

- `dot_` → `.` (например `dot_zshrc` → `~/.zshrc`)
- `private_` → права 600/700, вне общего доступа
- `.tmpl` → файл-шаблон (Go templates: переменные, условия, секреты)
- `executable_` → +x

### `.chezmoi.toml.tmpl`

Шаблон в корне репо, из которого chezmoi генерирует `~/.config/chezmoi/chezmoi.toml`
при `init`. Именно он сохраняет нестандартный `sourceDir` на каждой машине:

```toml
sourceDir = "{{ .chezmoi.homeDir }}/bash/chezmoi"
```

`{{ .chezmoi.homeDir }}` подставляет домашний каталог любого пользователя.

## Пути конфигов (macOS)

| Что | Путь в системе |
|-----|----------------|
| VSCode settings | `~/Library/Application Support/Code/User/settings.json` |
| VSCode keybindings | `~/Library/Application Support/Code/User/keybindings.json` |
| Ghostty | `~/.config/ghostty/config` |
| iTerm2 | `~/.config/iterm2/` (включить «Load prefs from custom folder») |
| zsh | `~/.zshrc`, `~/.zprofile` |
| git | `~/.gitconfig`, `~/.gitignore_global` |

## VSCode-расширения

Источник правды — `data/vscode-extensions.yaml` (YAML-список `- id  # коммент`,
сгруппирован по типам; пометка «дубль X» в комментарии = есть перекрывающий
аналог). Каталог `data/` в `$HOME` не раскатывается (он в `.chezmoiignore`),
список читает скрипт
`run_onchange_after_install-vscode-extensions.sh.tmpl`: список вшивается в скрипт
через `include`, поэтому при изменении файла chezmoi пересобирает скрипт и на
следующем `apply` доустанавливает недостающие расширения (уже стоящие пропускает).

Файл курируемый (с комментариями и группами) — целиком не перезатираем. Показать,
что стоит на машине, но отсутствует в списке:

```sh
comm -23 <(code --list-extensions | sort) \
  <(sed -n 's/^- *\([^ #]*\).*/\1/p' ~/bash/chezmoi/data/vscode-extensions.yaml | sort)
```

Нужное дописать в `data/vscode-extensions.yaml` строкой `- publisher.id  # коммент`
(в подходящую группу), затем `chezmoi apply`.

Удаление из списка расширения не удаляет (только additive) — снести вручную через
`code --uninstall-extension <id>`.

## Заметки

- **iTerm2** хранит настройки в бинарном plist. Включить
  Settings → General → Preferences → *Load preferences from a custom folder* →
  `~/.config/iterm2`, затем `chezmoi add`.
- **Секреты** (GPG signingkey, API-токены) в git открытым текстом не класть —
  подключить KeePassXC/1Password через шаблоны (`.tmpl`) отдельным шагом.
