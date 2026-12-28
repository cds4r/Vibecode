# +1 Speed Keyboard Escape

Плейс Roblox в жанре **+1 Speed Keyboard Escape**: шоколадные и карамельные клавиши, шоколадная река, каждый шаг даёт скорость, этапы заканчиваются жёлтой кнопкой Wins.

## Как открыть плейс

1. Установи [Roblox Studio](https://create.roblox.com/).
2. Открой файл `SpeedKeyboardEscape.rbxlx`.
3. Нажми **Play**.
4. WASD — бег, пробел — прыжок.

Пересобрать плейс из исходников:

```bash
node tools/build-place.mjs
```

## Визуализация

Интерактивное 3D-превью лежит в `preview/`. Локальный запуск:

```bash
python -m http.server 8765 --bind 127.0.0.1
```

из папки `preview`.

## Правила

- Каждый новый шаг по клавише даёт `+Speed`. От Speed растёт Level и WalkSpeed.
- Беговая дорожка в лобби фармит скорость, пока стоишь на ней.
- 5 этапов. В конце каждого — безопасная зона и жёлтая кнопка **WIN**.
- Wins тратятся на шаг x2 / x3.
- С Level 15 можно сделать Rebirth: скорость сбрасывается, множитель растёт.
- После Wins персонаж возвращается в хаб.
- Падение возвращает к началу текущего этапа.

## Исходники

| Файл | Назначение |
|------|------------|
| `src/ReplicatedStorage/Config.lua` | Этапы, магазин, формулы скорости |
| `src/ServerScriptService/BuildMap.server.lua` | Лобби, дорожка, этапы |
| `src/ServerScriptService/Game.server.lua` | Speed, Wins, rebirth |
| `src/StarterPlayer/StarterPlayerScripts/Client.client.lua` | Интерфейс |
| `SpeedKeyboardEscape.rbxlx` | Готовый плейс для Studio |
