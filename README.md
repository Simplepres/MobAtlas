<p align="center"><img src="docs/images/icon.png" width="96" alt="MobAtlas"></p>

# MobAtlas · Следопыт

Атлас добычи, экипировки и заданий для **WoW Forever**: что падает с мобов и боссов, с каким шансом, где взять вещь получше для твоего спека и что делать дальше. **Бета 0.8.2.**

A loot atlas, gear finder and character helper for **WoW Forever**: what creatures and bosses drop, how often, where to get a better item for your spec, and what to do next. **Beta 0.8.2.**

[**Скачать / Download**](https://github.com/Simplepres/MobAtlas/releases/latest) · [Скриншоты / Gallery](#скриншоты--gallery) · [Сообщить о баге / Report an issue](https://github.com/Simplepres/MobAtlas/issues)

## Что нового в 0.8.2

- **Темы окон из Quiet Blue.** Если установлен [Quiet Blue](https://github.com/Simplepres/QuietBlue) 0.9.0, окна MobAtlas берут тему, выбранную в `/qb` → «Оформление»: Следопыт, Графит, Полночь, Кузня, Роща или Иней. Без него остаётся «Следопыт».
- **Атлас крупнее.** Окно открывается в полный масштаб, пока помещается на экран (раньше 85%).

## Что нового в 0.8.1

- **Новый вид окон.** Тёмно-синее стекло с золотыми заголовками и рамками вместо коричневого пергамента: ярче, контрастнее, названия вещей в цветах качества читаются лучше.
- **Темы оформления переехали в Quiet Blue.** Выбор тем и перестройка интерфейса теперь в аддоне Quiet Blue, а MobAtlas отвечает за добычу и подбор вещей. Настройки стали короче.

## Что нового в 0.8.0

- **Точнее добыча и шансы.** Общий мировой дроп (самоцветы, рецепты, свитки, контракты) больше не выдаётся за добычу конкретного моба. Известные шансы боссов Classic видны, даже если у Forever есть запись без шанса. Шанс по 1–2 находкам помечен «~» и «мало данных». Шкуры и карманная кража больше не записываются как дроп с моба.
- **Подбор вещей с учётом пассивок.** Учитываются эффекты «Если на персонаже»: урон от тьмы для жреца тьмы, огня и льда для мага, исцеление, проценты меткости, крита, уклонения. Меткость сверх нужной (с учётом талантов вроде «Средоточия тьмы» и «Точности») ценится меньше.
- **Оценка вещей во всех подсказках.** Вещь в сумке, награда за задание или ссылка в чате показывают, лучше ли она надетой для твоего спека. Выключается в настройках.
- **Окно «Персонаж».** Опыт и отдых, золото за сессию, прочность, место в сумках, время в игре, профессии с подсказкой про следующего учителя, короткий список «что дальше» и другие персонажи. У торговца есть кнопки «Продать серое» и «Починить». Открыть: Shift+клик по книжке, ПКМ → «Персонаж» или `/mobatlas hero`.
- **Исправления.** Выпадающие списки настроек больше не перекрывают друг друга. Профессии видны, даже если раздел навыков свёрнут. Стрелки к редким мобам и значки «▾», которых не было в шрифте, заменены. Цена у торговца с особой валютой читается верно.

## What’s new in 0.8.2

- **Window themes from Quiet Blue.** With [Quiet Blue](https://github.com/Simplepres/QuietBlue) 0.9.0 installed, MobAtlas windows use the theme chosen in `/qb`; without it they keep the “Следопыт” look.
- **Larger atlas.** The window opens at full scale while it fits the screen (was 85%).

## What’s new in 0.8.1

- **New window look.** Deep blue glass with gold headings and borders instead of brown parchment: brighter, with more contrast, so quality-coloured item names read better.
- **Themes moved to Quiet Blue.** Theme choice and interface restyling now live in the Quiet Blue addon, and MobAtlas focuses on loot and gear. Settings are shorter.

## What’s new in 0.8.0

- **More accurate loot and rates.** Shared world drops (gems, recipes, scrolls, writs) no longer count as a creature's own loot. Known Classic boss rates show even when Forever has an entry without a rate. Rates from one or two finds are marked “~” and “thin sample”. Skinning and pickpocket finds are no longer recorded as creature drops.
- **Gear scoring with passives.** Equip effects count: Shadow damage for Shadow priests, Fire and Frost for mages, healing, and percent hit, crit and dodge. Hit beyond what you need (including talents such as Shadow Focus and Precision) is worth less.
- **Item scores in every tooltip.** Items in bags, quest rewards and chat links show whether they beat what you wear for your spec. You can turn this off in settings.
- **Character window.** XP and rest, gold this session, durability, bag space, time played, professions with the next trainer rank, a short “next steps” list and your other characters. At a merchant you get Sell grey items and Repair. Open it with Shift-click on the book, right-click → Character, or `/mobatlas hero`.
- **Fixes.** Settings drop-downs no longer overlap. Professions show even when the skills header is collapsed. Rare-creature arrows and drop-down marks that the font could not draw were replaced. Prices for items bought with special currency read correctly.

**Цены аукциона / Auction prices.** MobAtlas не читает аукцион, поэтому неверные цены аукциона в других аддонах с ним не связаны. MobAtlas does not read the auction house, so wrong auction prices in other addons are not caused by it.

[Как работает подбор экипировки / Gear discovery and comparison](docs/DEVELOPMENT-NOTES.ru.md#как-атлас-помогает-выбрать-экипировку)

## Установка / Install

Распакуй **MobAtlas-0.8.1.zip** в `Interface/AddOns/` клиента Forever и полностью перезапусти WoW (новые файлы и текстуры не подхватываются через `/reload`). Открой атлас через книжку у миникарты или `/mobatlas`. ПКМ по книжке открывает отслеживание, Shift+клик открывает окно персонажа.

Extract **MobAtlas-0.8.1.zip** into the Forever client’s `Interface/AddOns/` folder and fully restart WoW (new files and textures are not picked up by `/reload`). Click the minimap book or type `/mobatlas`. Right-click the book for tracking, Shift-click for the character window.

macOS, из терминала: ставит текущую версию с GitHub, а прежнюю папку аддона сохраняет в домашней папке. Настройки и находки в `WTF` не трогаются.

macOS, from Terminal: installs the current version from GitHub and keeps the old addon folder in your home folder. Settings and finds in `WTF` are not touched.

```sh
cd "$HOME/Documents/World of Warcraft/_forever_/Interface/AddOns" && curl -fL -o /tmp/MobAtlas-main.zip https://github.com/Simplepres/MobAtlas/archive/refs/heads/main.zip && rm -rf /tmp/MobAtlas-main && unzip -q /tmp/MobAtlas-main.zip -d /tmp && { [ ! -d MobAtlas ] || mv MobAtlas "$HOME/MobAtlas-backup-$(date +%Y%m%d-%H%M)"; } && cp -R /tmp/MobAtlas-main/MobAtlas . && grep Version MobAtlas/MobAtlas.toc
```

## Скриншоты / Gallery

**Атлас экипировки / Gear atlas**

Рекомендации слева, карта источника справа. / Gear suggestions on the left, source map on the right.

![Gear recommendations and a source map](docs/images/atlas-gear.webp)

**Обнаружение редких мобов / Rare discovery**

Следопыт заметил Крыло скорби. Клик по уведомлению берёт моба в цель вне боя, если он ещё доступен, или открывает карту с известным местом появления.

MobAtlas spotted Sorrow Wing. Click the alert to target it out of combat if it is still available, or open its known spawn location on the map.

![Уведомление об обнаружении Крыла скорби / Sorrow Wing detection alert](docs/images/rare-alert.webp)

<details>
<summary>Ещё скриншоты / More screenshots</summary>

**Закреплённый редкий моб / Pinned rare**

Карточка добычи Sorrow Wing и его метка в Когтистых горах. / Sorrow Wing’s loot card and map marker in Stonetalon Mountains.

![Pinned Sorrow Wing and loot details](docs/images/pinned-rare.webp)

**Питомцы / Pets**

Где искать детёныша кроколиска в Штормграде. / Where to look for the crocolisk pet in Stormwind.

![Pet sources on the Stormwind map](docs/images/atlas-pets.webp)

**Перед данжем / Dungeon prep**

Задания и цепочки для Пещер Стенаний. / Wailing Caverns quests and prerequisites.

![Wailing Caverns quest preparation](docs/images/dungeon-quests.webp)

**Добыча при наведении / Loot on hover**

Известные предметы прямо в подсказке моба. / Known drops in the creature tooltip.

![Creature tooltip with possible loot](docs/images/creature-hover.webp)

</details>

Метки показывают известные места появления. Обнаружение живых мобов зависит от данных клиента. Проценты Classic подписаны отдельно, а неизвестные шансы и цены отмечены в интерфейсе.

Spawn markers show known locations. Live detection depends on what the game client exposes. Classic rates are labeled and unknown prices or chances are marked in the UI.

[Источники и авторы / Data and credits](docs/DATA-AND-CREDITS.md) · [Лицензии / Licenses](LICENSE.md) · [Telegram @brunotwin](https://t.me/brunotwin) · [Threads @teur_person](https://www.threads.com/@teur_person)
