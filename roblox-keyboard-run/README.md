# +1 Speed Keyboard Escape

Плейс Roblox в жанре **+1 Speed Keyboard Escape**: шоколадные и карамельные клавиши, шоколадная река, каждый шаг даёт скорость, этапы заканчиваются жёлтой кнопкой Wins.

## Как открыть плейс

1. Установи [Roblox Studio](https://create.roblox.com/).
2. Открой файл `roblox-keyboard-run/SpeedKeyboardEscape.rbxlx` через **File → Open from File**.
3. Карта уже лежит в Workspace: папка `KeyboardWorld`, клавиши, этапы и стойка доната. Нажми **Play**, чтобы запустить игру.
4. На компьютере: WASD — бег, пробел — прыжок.
5. На телефоне и планшете: левый стик Roblox — бег, кнопка прыжка справа. Интерфейс сам уменьшается, магазин открывается на весь экран.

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
- Интерфейс как у симулятора: кубки слева сверху, кнопки Rebirth / FREE! / Sound / Teleport / Inventory, справа Магазин, 2x Speed и своя скорость, снизу уровень и покупка скорости за Wins.
- FREE! открывает Social Code. Код `CANDYRUN` даёт +500 Speed один раз.
- Золотая стойка в хабе и кнопка **Магазин** открывают донат: Robux-донаты, бусты Speed/Wins и геймпассы x2 Speed, x2 Wins, Diamond/Admin Treadmill, VIP.
- Интерфейс подстраивается под телефон и планшет.
- Кнопка **Админ** видна владельцу плейса и UserId из `Config.Admins`. В Studio она есть у всех. Панель выдаёт Speed и Wins, телепортирует, выдаёт геймпассы, сбрасывает игрока, кикает и пишет объявление.

## Админка

1. Опубликуй плейс. Владелец получает кнопку **Админ** сам.
2. Других админов добавь в `Config.Admins` по UserId.
3. Если плейс принадлежит группе, впиши свой UserId в `Config.Admins`.

## Донат

В `src/ReplicatedStorage/Config.lua` у каждого товара `productId = 0` и у геймпасса `passId = 0`.

1. Опубликуй плейс в Roblox.
2. Создай Developer Products и Game Passes в Creator Dashboard.
3. Вставь их ID в `Config.Donate`.
4. Пока ID равен 0, в Studio покупка выдаётся тестом, а в опубликованной игре появится просьба указать ID.

## Исходники

| Файл | Назначение |
|------|------------|
| `src/ReplicatedStorage/Config.lua` | Этапы, магазин, донат, формулы скорости |
| `src/ServerScriptService/BuildMap.server.lua` | Лобби, дорожка, этапы |
| `src/ServerScriptService/Game.server.lua` | Speed, Wins, rebirth, донат и геймпассы |
| `src/StarterPlayer/StarterPlayerScripts/Client.client.lua` | Интерфейс для компьютера, телефона и планшета |
| `SpeedKeyboardEscape.rbxlx` | Готовый плейс для Studio |
