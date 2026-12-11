# Azeroth Solitaire

A single-player solitaire collection addon for WoW Forever 1.60.1.

Author: Arroot

> **Beta:** Includes 50 solitaire variants, but only a subset have been tested in WoW Forever 1.60.1. The other games still need in-game feedback.

## Install

Copy the AzerothSolitaire folder into:

World of Warcraft\_forever_\Interface\AddOns\

Restart the game, enable Azeroth Solitaire at the character selection screen, then use /solitaire in game. The first screen lists each game. After changing addon code, use /reload.

## Play

- The paged game list contains 50 included solitaire variants, including Klondike, Spider, FreeCell, Pyramid, TriPeaks, Poker Squares, Clock Solitaire, Grandfather's Clock, Osmosis, Crescent, Gaps, Miss Milligan, Royal Cotillion, and Sultan.
- Press the small ? beside a game to read its rules before starting. The ? button in a game shows that game's rules; Games returns to the list, and Resume Game returns to the current deal.
- Stock and waste behavior depends on the game. Use the ? rules panel for each variant.
- Click a face-up card or tableau stack, then click a destination. You can also drag it onto a tableau column or foundation; dragging a tableau card carries the face-up cards beneath it.
- Double-click a single face-up card in the waste or tableau to move it to its foundation when legal.
- Click Hint to highlight a useful move and show an arrow to its destination. It prioritizes uncovering hidden cards and useful foundation moves, explains when a setup exposes another playable card, skips cosmetic tableau shuffles and recent repeated board layouts, and draws from the stock when it cannot find a productive move.
- Click Undo to reverse the last move, stock draw, or card flip. Undo history resets when you start a new deal.
- Click New Deal for another shuffled deal of the current game.
- Drag the window by its title area. Resize it from the bottom-right corner; its size is saved.
- Click the minimap icon to open or close the game. Drag the icon around the minimap edge to reposition it.
- Your wins and best time are saved.

The card faces use a large WoW icon for each suit and a prominent center rank, with corner labels and a tooltip naming each card. Each center icon has a thin border matching the card's red or black color; rank letters and tooltip names are uppercase. The window uses built-in UI fonts, frame templates, and textures, plus a custom solitaire logo. `AzerothSolitaire-Logo.png` is the transparent CurseForge image; `AzerothSolitaire-Logo.tga` is bundled for the in-game header and start screen.

Suit icons: Clubs use INV_Mace_10, Spades use INV_Misc_Gem_Pearl_01, Hearts use INV_Misc_Gem_Sapphire_01, and Diamonds use INV_Stone_01.
