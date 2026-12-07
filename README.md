# Honor Kills for WoW Forever

Honor Kills is a small, movable counter for WoW Forever 1.60.1. Use it during world PvP or battleground sessions to see how many honorable kills you've earned since your last reset and compare your pace across sessions.

![Honor Kills preview with a Horde emblem behind the counter, showing 12 honorable kills since reset in 12 minutes, 1.00 per minute, and 1228 lifetime kills](docs/honor-kills-preview.png)

*Illustration with sample values.*

## What it tracks

- **HK since reset** counts honorable kills credited to your character since you reset the counter.
- **HK per minute** shows your average pace since the first honorable kill after a reset.
- **Lifetime HK** shows your character's total from the game.

Drag the window to move it. Right-click it to reset the counter, toggle the pace and lifetime total, refresh the stats, or hide the window. Honor Kills saves its position, display options, and counter separately for each character.

## Install

1. Download the repository ZIP from the **Code** menu and extract it.
2. Copy the `HonorKills` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
3. Start or restart WoW Forever. Use `/honorkills show` to bring up the counter.

If you are upgrading, remove the previous addon folder before installing this version. Per-character settings and the session counter start fresh.

## Commands

| Command | Action |
| --- | --- |
| `/honorkills show` | Show the counter |
| `/honorkills rc` | Reset the counter |
| `/honorkills resetposition` | Move the window back to the center |
| `/honorkills ?` | Show addon credits |

Created by Omega Nosorog &lt;Linux PvP&gt;.
