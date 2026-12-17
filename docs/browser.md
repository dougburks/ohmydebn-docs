## Default Browser

The default browser is [Brave Origin](https://brave.com/), the minimal edition of Brave: the same Chromium engine with Brave's Shields content blocker built in, without the extras of the full Brave Browser.

Brave Origin is the default for new OhMyDebn installs. If you installed OhMyDebn before this change, you keep [Chromium](https://www.chromium.org/Home/) (with the uBlock Origin Lite content blocker) as your default browser - OhMyDebn never changes the default browser of an existing install, unless that browser has been uninstalled (see below). Brave Origin is one selection away in the Browsers menu if you'd like to try it. If your distribution already ships Brave Origin (LCOS does), OhMyDebn uses that copy and adds nothing. If it already has Brave's package repository set up (Zorin OS does), OhMyDebn installs Brave Origin from it and adds no repository of its own.

Brave Origin is free on Linux, with an optional purchase to support Brave. OhMyDebn pre-accepts the free tier for you, so the first launch opens straight to the browser instead of Brave's buy-or-proceed dialog. You can still buy it later from Brave's settings. The first launch also skips Brave's welcome tour, since OhMyDebn has already made Brave Origin your default browser, leaves its theme following your system light/dark setting, and leaves diagnostic (crash) reports off. OhMyDebn also turns off Brave's privacy-preserving product analytics and its daily usage ping, which Brave turns on by default. If you used Brave Origin before OhMyDebn 4.20.0, that happens once, the next time you open Brave from the OhMyDebn menu or hotkey, or update OhMyDebn while Brave is closed. You can turn diagnostic reports back on under Settings > Privacy and security, and your choice stays.

Brave Origin's settings have no switch for product analytics or the daily usage ping. To turn them back on, close Brave Origin, then run this in a [terminal](terminal.md):
```
f=~/.config/BraveSoftware/Brave-Origin/"Local State"; jq '.brave.p3a.enabled = true | .brave.stats.reporting_enabled = true' "$f" > "$f.new" && chmod --reference="$f" "$f.new" && mv "$f.new" "$f"
```
OhMyDebn doesn't turn them off again.

To launch the browser, you can open it from the Cinnamon menu, from the OhMyDebn menu (Apps > Browsers), or via [hotkey](hotkeys.md) `Super + B`.

## Installing Other Browsers

If you prefer other browsers you can install them by going to OhMyDebn Menu > Apps > Browsers:

- [Brave](https://brave.com/) Browser (extras). As with Brave Origin, OhMyDebn turns off Brave's product analytics and daily usage ping. Unlike Brave Origin, Brave Browser has switches for both, so you can turn them back on under Settings > Privacy and security.
- [Chromium](https://www.chromium.org/Home/) with the uBlock Origin Lite content blocker
- [Firefox](https://www.mozilla.org/firefox/): Debian's Firefox ESR, or otherwise your distro's own Firefox package (as on Linux Mint and Pop!_OS). Ubuntu ships Firefox as a snap: the menu opens it if you have it, and otherwise points you to Install > Package and the `firefox` package.
- [Google Chrome](https://www.google.com/chrome/)
- [Helium](https://helium.computer/)

After a browser is installed, you'll be asked whether to make it your default browser. The default answer is no, so your current default stays unless you type `y`.

## Changing the Default Browser

To change your default browser at any time, go to OhMyDebn Menu > Setup > Defaults > Browser. It lists the browsers you have installed, marks your current default, and makes whichever one you pick the new default. This sets everything in one step: the desktop-wide default that `Super + B` and links from other apps use, the `x-www-browser` alternative that command-line tools use, and the PDF viewer.

If you uninstall your default browser, another installed browser takes over as the default: Brave Origin if you have it, then Chromium, then any other. Removing it with OhMyDebn Menu > Remove > Package does this right away and tells you which browser is now the default. If you remove it some other way, such as with `apt` in a terminal, the next OhMyDebn update does it. The PDF viewer moves too, unless you had picked a different app for PDFs.
