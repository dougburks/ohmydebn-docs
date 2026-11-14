## Cinnamon Menu

The Cinnamon desktop includes its own menu that allows you to launch apps and configure Cinnamon. You can activate this menu by clicking the upper left corner or by pressing the `Super` key (usually the Windows key on most keyboards).

![Cinnamon Menu](images/cinnamon-menu.png)

The Cinnamon menu includes an entry to launch the OhMyDebn menu.

## OhMyDebn Menu

The OhMyDebn menu allows you to launch apps, learn about OhMyDebn, and configure and control the system. You can activate this menu by clicking the grinning face on the panel, right next to the Cinnamon menu, by pressing `Super + Space`, or from the Cinnamon menu. If you remove that button from the panel, updates won't put it back. The robot right after it is the [AI button](ai.md#the-ai-button).

![OhMyDebn Menu](images/ohmydebn-menu.png)

Once open, you can browse categories with the arrow keys or start typing to search. From the top of the menu, search covers every option in every category, however deep; inside a category, it covers everything under that category. Categories that lead to a further submenu are marked with a `>` on the right.

The first option, Apps, opens the apps menu (see below). The rest of the top level:

- `Learn` - documentation links (see below)
- `Trigger` - screenshots, screen recording, a color picker, and [speed tests](utilities.md#speed-test) for your network and disk, including velo's bufferbloat test
- `Appearance` - everything about how the desktop looks: the [theme carousel](desktop-themes.md) for your theme and background, [theme intros](desktop-themes.md#theme-intros) on or off, your [lock screen](lock-screen.md), [tiling](window-tiling.md) settings, and Cinnamon's effects, fonts, notifications, panel, screensaver, windows, and workspaces settings
- `Install` and `Remove` - add or remove a package from your distro's repos (see [below](#installing-and-removing-packages)), a web app (a website wrapped as its own desktop app), or a terminal (TUI) app
- `Update` - [update OhMyDebn](updating.md), choose your update [channel](updating.md#channels), run the [doctor](updating.md#checking-your-installation), update your [firmware](updating.md#firmware), and change your password or timezone
- `Setup` - Bluetooth, defaults (your default [AI assistant](ai.md#default-ai-assistant) and [browser](browser.md#changing-the-default-browser)), display, gestures, [keybindings](hotkeys.md#customizing-keybindings), keyboard, mouse, network, power, printers, and sound
- `About` and `Demo` - the [system summary and animated logo](utilities.md)
- `System` - lock, suspend, relaunch Cinnamon, restart, or shut down. In Cinnamon's Wayland session, Cinnamon can't be relaunched without ending your session, so Relaunch asks you to log out and back in instead.

## Installing and removing packages

Install > Package and Remove > Package open a searchable list: every package your distro's repos offer, or every package that's installed. Type to search, press `Tab` to pick more than one, and `Enter` to go ahead. A preview below the list describes the highlighted package.

Removing shows everything apt will remove before it does anything (which can include other packages that depend on the ones you picked) and asks you to confirm. It removes the packages' system-wide settings too, not just the programs. Either way, the window tells you if the install or removal didn't finish.

## Apps Menu

To run applications, you can select `Apps` from the OhMyDebn menu. You can then use arrow keys to select which application you'd like to run or start typing the first few letters of the application name.

![OhMyDebn Apps Menu](images/ohmydebn-apps.png)

## Learn Menu

Select `Learn` from the OhMyDebn menu for quick references. Keybindings opens the hotkey list, as `Super + K` does; the rest open documentation in your [browser](browser.md):

- Keybindings (the [hotkeys](hotkeys.md) that work on your desktop right now, in a searchable list)
- OhMyDebn (ohmydebn.org)
- Cinnamon
- Debian
- Neovim (LazyVim keymaps)
- Bash
