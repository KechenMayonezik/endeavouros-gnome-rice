# EndeavourOS GNOME Rice — SimpleDark

Готовые dotfiles, темы GTK3/GTK4 (Libadwaita), кастомная тема GNOME Shell (`SimpleDark`), дамп настроек `dconf` и автоматический скрипт установки `install.sh` для **EndeavourOS (Arch Linux) + GNOME (Wayland)**.

![SimpleDark Desktop Preview](assets/preview.jpg)
> *Визуальный макет (Preview Mockup) целевого вида рабочего стола `SimpleDark`.*

---

## Цветовая палитра

![SimpleDark Color Palette](assets/palette.png)

---

## Что входит в сборку

- **Оформление GTK3 / GTK4 / Libadwaita:** `WhiteSur-Dark` + кастомные CSS-оверрайды (`#1c1c1e`, `#202022`, акцент `#789090`, macOS-кнопки управления окнами слева).
- **GNOME Shell:** кастомная тема `SimpleDark` (тёмная верхняя панель `#0a0a0c`, полупрозрачный док слева, скруглённые меню).
- **Иконки, курсор и шрифты:** `WhiteSur-dark`, `Bibata-Modern-Classic`, `Inter`, `JetBrainsMono Nerd Font`.
- **Терминал и оболочка:** `Ghostty`, `Zsh` (`zsh-autosuggestions`, `zsh-syntax-highlighting`), `Starship` (двухстрочный промпт с часами справа), `Fastfetch`.
- **Расширения GNOME Shell:**
  - `user-theme@gnome-shell-extensions.gcampax.github.com`
  - `dash-to-dock@micxgx.gmail.com`
  - `blur-my-shell@aunetx`
  - `rounded-window-corners@fxgn`
  - `logomenu@aryan_k`
  - `window-title-is-back@fthx`
  - `Vitals@CoreCoding.com`
  - `appindicatorsupport@rgcjonas.gmail.com`
  - `desktop-widgets@r3nhick`
  - `just-perfection-desktop@just-perfection`

---

## Инструкция по установке на чистый EndeavourOS (GNOME Wayland)

### 1. Клонирование репозитория

```bash
git clone https://github.com/KechenMayonezik/endeavouros-gnome-rice.git
cd endeavouros-gnome-rice
```

### 2. (Если переносил файлы с Windows вручную) Очистка CRLF

Если репозиторий клонирован через `git clone`, этот шаг обычно не нужен (в репо настроен `.gitattributes` с `eol=lf`), но для надёжности можно выполнить:

```bash
find . -type f \( -name "*.sh" -o -name "*.css" -o -name "*.toml" -o -name "*.jsonc" -o -name "*.dconf" -o -name "config" -o -name ".zshrc" \) -exec sed -i 's/\r$//' {} +
```

### 3. Запуск установщика

> **Важно:** НЕ запускай скрипт через `sudo` или от `root` — он сам запросит пароль `sudo`, когда потребуется. Перед изменением файлов скрипт автоматически создаст резервные копии текущих конфигов (`~/.config_backup_<дата>`) и настроек GNOME (`~/.dconf_backup_<дата>.conf`).

```bash
chmod +x install.sh
./install.sh
```

---

## Шаги после установки

1. **Перезайди в сессию GNOME** (выйди из системы и войди снова, либо перезагрузи ПК), чтобы Wayland-сессия подхватила все расширения и тему `SimpleDark`.
2. **Установи обои:** выбери тёмные обои (например, вечерний/морской пейзаж) в *Настройки → Внешний вид*.
3. **Картинка для Fastfetch:** положи любое изображение по пути:
   ```text
   ~/.config/fastfetch/avatar.png
   ```
4. **Виджеты на рабочем столе:** нажми `Super + W` (или выполни `gnome-extensions prefs desktop-widgets@r3nhick`), добавь виджеты **GitHub Commits**, **Calendar**, **Screen Time** и **Weather** и расположи их справа.
5. **Проверка расширений:** убедись, что все расширения активны:
   ```bash
   gnome-extensions list --enabled
   ```

---

## Как безопасно протестировать без установки Linux на диск

Если хочешь проверить райс вживую прямо из-под Windows, не трогая свои диски:
1. Установи **VirtualBox** или **VMware Workstation Player**.
2. Скачай образ **EndeavourOS ISO** и создай виртуальную машину (4+ ГБ ОЗУ, 25+ ГБ виртуального диска, включи 3D-ускорение).
3. Установи EndeavourOS с окружением **GNOME** внутри VM, открой терминал и запусти `git clone` + `./install.sh` — после перезахода в сессию можно сделать живой скриншот и заменить `assets/preview.jpg`.

---

## Откат изменений (если понадобится)

Вернуть старые настройки GNOME можно одной командой из бэкапа, который создал `install.sh`:

```bash
dconf load / < ~/.dconf_backup_<дата>.conf
```
