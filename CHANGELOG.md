# Bizzal's Forever Toolkit

## 0.11.4

- **Easier to find in the game's addon list:** the Toolkit and the other addons now sit together under one heading, Bizzal's Forever Toolkit. Update them all to see the whole group.

## 0.11.3

- **Copy for a bug report, with a controller:** copying takes a keyboard, which a controller doesn't have, so the page says so, and that a screenshot of it helps just as much. The on-screen keyboard no longer opens over it by itself.
- **Your controller's own button names everywhere:** PlayStation and Nintendo controllers get their own button names in X's texts.

## 0.11.2

- **Quick start with only some of the addons installed:** it says which ones aren't there and where to get them. A choice that has none of its addons can't be ticked, so nothing looks switched on that isn't.
- With none of the other addons installed, the Toolkit no longer asks what to turn on.

## 0.11.1

- **Quick start is simpler:** one button, Save changes. The ticks show how your addons are set now, so to change your mind, tick it again and save. The separate undo button is gone.
- Addons you switched on or off yourself in the window show in the ticks too.

## 0.11.0

- **New: Quick start.** Say what you like to do (questing, dungeons, gathering, crafting and the auction house, several characters, playing with a controller), and the addons for it are on and the rest are off. Everything starts ticked: untick what you don't do.
- **No surprises.** The page names what will be turned on and off before you press anything, and one press undoes your last quick start.
- **For new players:** if you have just installed the Toolkit, the first /bft opens it. If you had it already, nothing changes: find it under Quick start in the window, or type /bft start.
- **Reloading from the Toolkit works with a controller.** The game could refuse it ("Interface action failed because of an AddOn"). Turning addons on or off now ends with a small card, One reload to finish, whose button is the game's own /reload: press A or Y.
- New files: needs a full restart of the game (not just /reload).

## 0.10.0

- **New: "What should I do next?"** One short list of what is waiting for the character you're on, what matters most first: gear to repair, talent points to spend, better armor in your bags, spells to learn from your trainer, bags nearly full, mail to collect. A line below says what was checked and is fine.
- **Spells to learn, from the trainer's own list.** Talk to your class trainer once and the list is remembered for that character: which spells you have the level for, what they cost, and what comes next.
- **Better armor goes on with one press** of Put it on, straight from the list. Rings, trinkets, weapons and gear that isn't bound to you yet are named, and left for you to put on.
- **It knows more with the other addons:** gear to put on comes from SwiftQuest, the talent's name from TalentMate, the next step of your plan from SecondOpinion, gear you bought for another character from AuctionMate, and profession cooldowns from AltGlance. A line that belongs to an addon has a button that opens it.
- **Made for a controller:** Y in the Toolkit's window opens the list, and Y in the list presses the first button. The minimap button's tooltip shows the first line too. Or type /bft next, or set a key for it.
- **The Toolkit's window is easier to read.** Every addon is a tile with a few words, in three columns: Fighting, Bags, gold and characters, and Out in the world. The one you're on is explained in a box below, with its Open and Turn off buttons. With a controller: move onto a tile to read about it, A for its buttons, B to go back.
- New files: needs a full restart of the game (not just /reload).

## 0.9.2

- The button pictures in the hint line are bigger.
- On a Back button the hints no longer say "Back" twice, and a grayed-out button is never offered.

## 0.9.1

- **Fixed: B didn't always close the Toolkit's window.** After the first time, opening the window (with /bft, for example) didn't put the controller's cursor in it, so B did its usual job in the game instead. The cursor goes in every time now, and B closes the window and the Controller check even when the cursor is somewhere else.
- **The hint bar no longer promises a B that won't work,** and says "Close" once, not twice, when you're on the x.
- **Controller check:** the talents test waits until level 10, when talents open. The question now asks whether everything worked, closing with B included. A result also keeps which window the cursor was in, to help find the cause.

## 0.9.0

- **New with a controller: a hint bar under the window.** It says what each button does right now, and changes as you move: A for what you're on, Y for the green button, B to close or go back.
- **Pictures that match your controller:** Cross and Circle on a PlayStation controller, A and B on an Xbox one, and Nintendo's letters on theirs. They are the game's own pictures. The Y picture on green buttons follows your controller too; it could stay an Xbox Y before.
- The hint bar shows only while you use a controller, and goes away in a fight.

## 0.8.1

- **Correction to the 0.8.0 notes:** they said the bug report never includes your characters' names. The Controller check's results and notes don't, but an error message in the same report can name an item or a character. Read the report before you post it, as the copy window says. Nothing is ever sent by itself.

## 0.8.0

- **New: Controller check.** Find out whether your controller's buttons keep working with the addons you have on. Press **Controller check** in the Toolkit's window, or type `/bft pad`.
  - **Short tests, one at a time.** Press Start and do the three steps. The page comes back by itself and asks if your buttons still work. Tests for addons you don't have on are left out.
  - **Made for a controller.** Y starts the next test, and B goes back.
  - **Picks up after a /reload.** If your buttons stop and you have to reload, it asks about the test you were on.
  - **Asks again after an update.** When an addon or the game changes version, its test says "Updated: test again".
- **Told when the game blocks one of our addons.** After that a controller's buttons can stop working until a /reload. With a controller in use, chat says so once a session for each addon, and the page keeps a note of it.
- **Copy for a bug report** (and `/bft errors copy`) now includes the test results and anything the game blocked. Read it before you post it: an error message can name an item or a character.

## 0.7.1

- **B, A, X and Y no longer stop working after you close a window by touching the screen.** Back on the controller, the closed window still held them.

## 0.7.0

- **ChatMate Forever joins the Toolkit,** the eighteenth addon: copy chat as text, clickable web links, shorter channel names, timestamps, and chat kept after a reload. The CurseForge app installs it with the rest, and it has its own line in the window (`/bft`), with Open and Turn on / Turn off.

## 0.6.2

- The minimap button's tooltip goes away when you press the button, so it no longer covers the window it opens (seen with a controller).

## 0.6.1

- The window's accent is the exact gold-brown the other addons use (it was a shade off).
- With a controller, B closes the loot window again while one of the Toolkit's windows is open (it used to close the Toolkit's window and leave the loot up).
- **New links shown in the window:** BagMate with AltGlance (finds a thing in your other characters' bags too), BagMate with AuctionMate (the Recipes tab; needs AuctionMate 1.5.0), AuctionMate with AltGlance (who holds a recipe's reagents, and Plan this craft here; needs AltGlance 0.22.0), AltGlance with AuctionMate (what nobody has for your craft plan goes on a shopping list; needs AuctionMate 0.10.0), and BagMate's border key with JunkMate (needs JunkMate 0.47.6).
- **Fresher descriptions:** RangeShade's line mentions the flash when an ability is ready again, and MacroKit's the Wand button for priests, mages and warlocks.
- Under the hood: the shared controller files (PadClose.lua, DPad.lua) are now the same in every addon of the suite.
- Under the hood: when something inside the addon goes wrong, the error log keeps every answer the code was giving back (a function returning a gap, like 1, nil, 3, lost the 3).

## 0.6.0

- **A page in Options > AddOns**, with a button that opens the Toolkit's window.
- **A key binding:** set a key for "Open Bizzal's Forever Toolkit" in Key Bindings, under AddOns.
- **The window remembers where you put it:** drag it somewhere and it opens there next time.
- **B closes the error-copy window** (`/bft errors copy`) on a controller, as Escape does.
- **`/bft help` lists the errors command once,** not twice.

## 0.5.6

- **Grayed-out buttons** in MacroKit's and GamepadMacros' lines in the window: MacroKit 0.23.0 grays out Missing Buff while you're fully buffed, and GamepadMacros 0.13.0 grays out Eat & Drink, Potion and Quest Item while your bags have nothing for them. They light up again when there's something to use. `/macrokit dim` and `/gpm dim` turn it off or on.

## 0.5.5

- **MacroKit's seal check** (MacroKit 0.22.0) is in MacroKit's line in the window: for paladins, after each fight it says whether Seal of the Crusader was judged and, if not, why. `/macrokit seals` shows the last fights. MacroKit 0.22.1 also fixes Ret Rotation so the Crusader is always judged.

## 0.5.4

- **CooldownMate now shows your missing buffs** (CooldownMate 0.2.0): glowing icons above its cooldown bar for the self-buffs you should have up, and gathering tracking that is off. Click one, or press its key, to cast it.
- **New link, MacroKit with CooldownMate:** MacroKit's missing-buffs row hides while CooldownMate shows the same row, so you never see two (needs CooldownMate 0.2.0 and MacroKit 0.21.0). The window says when CooldownMate is too old for it.

## 0.5.3

- **New links between the addons**, shown in the window: AuctionMate with SecondOpinion (an Upgrades tab of the gear your AI's plan wants, its picks first; needs SecondOpinion 0.11.0), SecondOpinion with AuctionMate (gear for sale in your report, for your AI to pick from; needs AuctionMate 1.7.0), BagMate with SecondOpinion (gear your plan wants grouped first in your bags; needs SecondOpinion 0.10.0), and SecondOpinion with AltGlance (crafted upgrades your other characters can make).

## 0.5.2

- **The controller cursor does less in the background:** it only looks the window over while a controller is in use, and once a second (not four times) while it stays on one button.

## 0.5.1

- **Errors from other addons cost less:** when another addon fails over and over, this one no longer reads the whole error trace each time to check whether it was to blame.

## 0.5.0

- **CooldownMate joins the Toolkit:** the CurseForge app now installs all seventeen addons. CooldownMate shows only your abilities on cooldown, in one bar you can drag anywhere, with a countdown. It works with macros and in fights.
- **SecondOpinion is in this release too.** 0.4.0 added it, but CurseForge could not take that release until SecondOpinion itself was approved; it is now.

## 0.4.0

- **SecondOpinion joins the Toolkit:** the CurseForge app now installs all sixteen addons. SecondOpinion records your fights, shows what to fix first with the evidence, and writes a report your own AI (Claude, ChatGPT, any chat) can coach you from.
- **What it adds with the others, in the /bft window:** with SessionRecap it shows your leveling pace, and with TalentMate it checks your talents against the build you follow.

## 0.3.0

- **MailMate and BagMate join the Toolkit:** the CurseForge app now installs all fifteen addons. MailMate (on CurseForge as MailMate Forever) is a clean mail window: take everything in a press, and send to your own characters in a press. BagMate is a clean bank window and clean bags: move things in a press, put materials in all at once, and see what each of your characters keeps.
- **What they add to the others, in the /bft window:** MailMate shows JunkMate's and AltGlance's lists in Quick send, and BagMate runs JunkMate's Tidy up plan at the bank. Both need JunkMate 0.47.0 or newer for that, and the window says if yours is older.

## 0.2.1

- **The controller's Y:** a grayed-out button no longer takes the Y (pressing it did nothing, and the game took the press for its own), and the game's yellow pointer is put away if it stays on screen after a window closes (it held the stick and D-pad until the screen was tapped).

## 0.2.0

- **Y presses Reload to apply** when it shows, with a controller; the button shows a Y.
- **The controller's D-pad moves through the window:** A presses, B closes, and the cursor goes where you look: Up and Down keep to the same column, Left and Right to the same row, and back the way you came returns you.

## 0.1.6

- **TalentMate installs with the Toolkit:** CurseForge has approved it, so the CurseForge app now installs all thirteen addons.

## 0.1.5

- **TalentMate joins the Toolkit:** it picks a talent build for your class and the tree you want, from Forever community guides, and says which talent to take with each new point, and why. It's in the /bft window now; the CurseForge app will install it with the Toolkit once CurseForge has approved TalentMate.

## 0.1.4

- **Turn on / Turn off now sticks:** the change is saved to the game's addon settings straight away, as the game's own AddOns list does when you press Okay. Before, a reload threw it away (ZoomPad stayed off).
- **No false promises:** "On after reload" and "Off after reload" show only for what you switched this session. After the reload, if the game kept an addon as it was, chat says so and points you to the game's AddOns list.
- **/bft debug <addon>:** what the game reports about an addon, for a bug report.

## 0.1.3

- **Turn on works on every character:** the game keeps each addon on or off for all characters and also for each character, and a character's own setting wins. Turning on an addon that one character had switched off didn't take on that character, and the window wrongly said "On after reload". Turn on and Turn off now set both, and the window reads this character's own setting.

## 0.1.2

- **Nothing cut off:** each addon's description and its "With ..." lines wrap onto a second line when they need one, instead of ending in "...", and each block grows to fit.
- **Easier to read:** the descriptions, the "Install / Turn on ... for" lines, Off and Not installed are a lighter color against the dark background.

## 0.1.1

- **On CurseForge:** the first upload. Installing the Toolkit with the CurseForge app installs all twelve addons with it.

## 0.1.0

- **First version:** one install for all twelve of Bizzal's Forever addons. On CurseForge it lists each of them as a required dependency, so the CurseForge app installs them all; each is still its own addon and updates on its own.
- **`/bft` window:** every addon with its version and whether it's on, an **Open** button for its own window, a **Turn on / Turn off** switch (takes effect after a reload, with a Reload button), a line saying what it does, and what it adds when another of the addons is there too: green when working, gray when the other is missing or off, orange when the other needs updating.
- **Told when one needs updating:** if an addon is too old for another's feature (JunkMate's upgrade marks need SwiftQuest 0.8.0 or newer, for example), chat says which to update and to what, once a session, and the minimap button shows an orange !. `/bft check` says it any time.
- Minimap button (click for the window, drag to move, hide with `/bft button` or from the window), and an entry in the game's addon menu.
