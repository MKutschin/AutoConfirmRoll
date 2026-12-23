# AutoConfirmRoll

A small World of Warcraft addon, written for **WoW Forever**, that skips the
"this item will bind to you" confirmation dialogs.

## What it does

When you roll on a bind-on-pickup item, the game asks you to confirm that the
item will become soulbound. AutoConfirmRoll answers that dialog for you:

- **Loot rolls:** after you click **Need**, **Greed** or **Disenchant** on a
  bind-on-pickup item, the confirmation is accepted and the dialog is closed.
- **Solo looting (optional):** when you loot a bind-on-pickup item directly
  from a loot window, the "Looting this item will bind it to you" dialog is
  accepted as well.

The addon **never rolls for you**. You still choose Need, Greed, Disenchant or
Pass yourself; AutoConfirmRoll only removes the extra confirmation click that
follows. It does not read or act on combat data.

## Installation

1. Download or clone this repository.
2. Copy the `AutoConfirmRoll` folder into your game's `Interface/AddOns/` folder.
3. Restart the game or type `/reload`, then make sure **AutoConfirmRoll** is
   enabled in the AddOns list on the character select screen.

## Settings page and minimap button

All settings can be changed without slash commands:

- **Settings page:** open the game's Options window, go to **AddOns** and pick
  **AutoConfirmRoll**, or type `/acr config`. Each setting has a checkbox.
- **Minimap button:** the dice button at the edge of the minimap.
  - **Left-click** opens the settings page.
  - **Right-click** turns the addon on or off. The icon is grey while it is off.
  - **Drag** moves the button around the minimap; its position is saved.
  - Hide it with the **Show minimap button** checkbox or `/acr minimap`.

The Options window can't be opened during combat; the addon tells you so in
chat and you can try again afterwards.

## Slash commands

| Command          | Effect                                                                 |
|------------------|------------------------------------------------------------------------|
| `/acr`           | Turn the whole addon on or off.                                        |
| `/acr rolls`     | Turn auto-confirming of loot rolls (Need/Greed/Disenchant) on or off.  |
| `/acr loot`      | Turn auto-confirming of solo bind-on-pickup looting on or off.         |
| `/acr announce`  | Turn chat messages on or off. When on, each auto-confirm prints the item link. |
| `/acr minimap`   | Show or hide the minimap button.                                       |
| `/acr config`    | Open the settings page in the game's Options window.                   |
| `/acr status`    | Show the current settings.                                             |

Any other argument prints a short usage line.

## Settings

Settings are saved per account in `AutoConfirmRollDB` and kept between
sessions. Defaults:

| Setting    | Default |
|------------|---------|
| Enabled    | on      |
| Rolls      | on      |
| Loot       | on      |
| Announce   | off     |
| Minimap button | shown |

## Status and compatibility

This is an early version and has **not yet been tested in the WoW Forever
client**. It is built on the retail (Mainline 12.x) addon API, which WoW Forever
is reported to share. Before relying on it, check:

- The `## Interface:` number in `AutoConfirmRoll.toc` (currently `16001`)
  matches the client. You can see the client's number with
  `/dump select(4, GetBuildInfo())`.
- `ConfirmLootRoll`, `ConfirmLootSlot` and the events `CONFIRM_LOOT_ROLL`,
  `CONFIRM_DISENCHANT_ROLL` and `LOOT_BIND_CONFIRM` exist (search for them with `/api`).
- If a confirmation dialog still appears, run `/fstack` while it is open and
  report the dialog's name in an issue.

## How it works

The addon listens for `CONFIRM_LOOT_ROLL`, `CONFIRM_DISENCHANT_ROLL` and
`LOOT_BIND_CONFIRM`. For rolls it calls `ConfirmLootRoll(rollID, rollType)`,
for looting `ConfirmLootSlot(slot)`, and then hides the matching
`CONFIRM_LOOT_ROLL` or `LOOT_BIND` dialog. The dialog is hidden once right
away and once on the next frame, so it closes even if the game shows it
after the addon has already responded.
