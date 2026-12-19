# Standard Procedures — Mod Loader + RGB Clothing Mod

Установщик для игры **Standard Procedures** (версия 1.0.3 / Godot 4.8).

## Что устанавливается

1. **PCK-мод-лоудер** — встраивается в `Standard_Procedures.pck`.
   При запуске игры загружает все `*.pck` из:
   - `<папка игры>\mods\`
   - `user://mods`
2. **Мод `rgb_colors.pck`** — RGB-палитра для одежды:
   - `Top color`
   - `Pants color`
   - `Accessory color`
   - по умолчанию окраска выключена, цвета одежды оригинальные;
   - чекбокс включает окраску, квадрат-свотч справа задаёт цвет;
   - по клику на свотч открывается отдельная Photoshop-подобная панель выбора цвета поверх всего интерфейса (CanvasLayer поверх любого текста): квадрат насыщенности/яркости, полоса оттенка, RGB/HEX-поля;
   - у панели есть красная кнопка `X` в левом верхнем углу (закрытие), закрытие также по клику на затемнение или `Esc`;
   - цвета сохраняются и передаются другим игрокам через `lobby_member_preferences`.

## Установка

### Вариант 1: через `install.cmd`

Скачай репозиторий и запусти `install.cmd`.

### Вариант 2: через PowerShell

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Если игра лежит не в `C:\Games\Standard Procedures`, укажи путь:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -GameDir "D:\Games\Standard Procedures"
```

Установщик:

1. проверяет наличие `git`;
2. если `git` нет — ставит его через `winget install --id Git.Git -e --source winget`;
3. клонирует/обновляет репозиторий мода;
4. делает резервную копию `Standard_Procedures.pck` в `Standard_Procedures.pck.modloader-backup`;
5. патчит `Standard_Procedures.pck` — встраивает мод-лоудер;
6. копирует `rgb_colors.pck` в `mods\`.

Перед установкой закрой игру.

## Удаление

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1
```

или запусти `uninstall.cmd`.

## Важно

- Другие игроки увидят твой RGB-цвет одежды только если у них тоже установлен этот мод.
- Ванильные клиенты видят стандартные цвета.
- Оригинальный `Standard_Procedures.pck` сохраняется в резервной копии.

## Структура репозитория

```text
install.ps1 / install.cmd
uninstall.ps1 / uninstall.cmd
payload/network.gdc.b64      — скомпилированный network.gdc с мод-лоудером
payload/rgb_colors.pck.b64   — готовый мод rgb_colors.pck
src/                         — исходники мода и лоудера
  rgb_mod/ps_color_picker.gd — Photoshop-подобная панель выбора цвета
  rgb_mod/color_swatch.gd    — квадрат-свотч, открывающий панель
```
