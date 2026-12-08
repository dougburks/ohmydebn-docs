## OhMyDebn Logo

To show the OhMyDebn logo in all of its glory, press `Ctrl + Shift + O`. The logo takes its colors from your current [theme](desktop-themes.md), and an open logo window updates when you change themes.

![OhMyDebn logo gui](images/ohmydebn-logo-gui.png)

## OhMyDebn Demo

To show an animated OhMyDebn logo demo, open the OhMyDebn menu and choose the Demo option or just use [hotkey](hotkeys.md) `Ctrl + Alt + D`.

![OhMyDebn animated logo demo](images/ohmydebn-demo.gif)

## System Summary

To see a system summary, open the OhMyDebn menu and choose the About option or just use [hotkey](hotkeys.md) `Ctrl + Shift + S`.

The OhMyDebn grin next to the summary takes your theme's colors. Every few seconds a shimmer of light crosses it and it winks; to keep it still, turn off Desktop and window effects in System Settings > Effects, or turn off animations for accessibility.

![OhMyDebn system summary via fastfetch](images/ohmydebn-fastfetch-gui.png)

## System Monitoring

To monitor your system performance, launch btop via Cinnamon menu or via [hotkey](hotkeys.md) `Super + T`.

![OhMyDebn btop](images/ohmydebn-btop.png)

## Speed Test

To test your network or disk speed, open the OhMyDebn menu and choose Trigger > Speed Test > Network Speed Test or Disk Speed Test. Each shows a live dial readout while it measures, running a download/read pass followed by an upload/write pass. If you'd rather see the results in a [terminal](terminal.md) instead, run `ohmydebn-network-speedtest` or `ohmydebn-disk-speedtest`.

![OhMyDebn network speed test](images/ohmydebn-network-speedtest.png)

![OhMyDebn disk speed test](images/ohmydebn-disk-speedtest.png)

### velo

For a closer look at your connection, choose Trigger > Speed Test > Speed and Bufferbloat (velo). [velo](https://github.com/bjarneo/velo) is a terminal speed test: it finds the nearest [speedtest.net](https://www.speedtest.net) server and measures latency and jitter, download and upload, and bufferbloat (how much your connection slows down while it's busy, which is what makes video calls and games lag during a big download), with a grade from A+ to D. It installs the first time you choose it. When you quit with `q`, the result of the last run stays on screen until you press Enter. Once it's installed, you can also run `velo` in any terminal.

velo counts only its own test traffic, while the Network Speed Test above counts everything on your connection, so the two read differently if something else is downloading at the same time. They also test against different servers (speedtest.net and Netflix's fast.com).

## Screenshots, Screen Recording, and Color Picker

Open the OhMyDebn menu and choose Trigger > Capture:

- `Screenshot` - capture a region, a window, or the whole display (the [Capture hotkeys](hotkeys.md#capture) do the same without the menu). In Cinnamon's Wayland session, where the window screenshot hotkey doesn't work, Window asks you to click the window you want, and saves it to your Pictures folder.
- `Screenrecord` - start or stop Cinnamon's built-in screen recorder, or launch [SimpleScreenRecorder](https://www.maartenbaert.be/simplescreenrecorder/) for more control; SimpleScreenRecorder installs itself the first time you pick it
- `Color` - pick a color from anywhere on screen with gcolor3

## Deskflow

[Deskflow](https://github.com/deskflow/deskflow) is available as an optional installation. You can install it from the OhMyDebn menu (Apps > Utility). You can then run it from the menu and share your keyboard and mouse with other systems running Deskflow. It isn't available on Ubuntu 24.04 or the distros based on it (Linux Mint 22, Pop!_OS 24.04 and Zorin OS 18), whose repositories don't have it.

## LocalSend

[LocalSend](https://github.com/localsend/localsend) is available as an optional installation. You can install it from the OhMyDebn menu (Apps > Utility). You can then run it from the menu and transfer files to other systems running LocalSend.

The [firewall](firewall.md) blocks LocalSend's port, 53317, so other devices can't find this one or send files to it until you open it:

```bash
sudo ufw allow 53317
```

Without it, you can still send: if the other device doesn't show up in LocalSend's list, add it by its IP address.

## rclone

[rclone](https://rclone.org/) syncs files to and from cloud storage from the command line. It is available as an optional installation from the OhMyDebn menu (Apps > Utility). Picking it installs rclone if needed and then opens a [terminal](terminal.md) showing its help, ready for whatever remote you want to configure. It isn't available on Kali, whose repositories don't have it.

## SSH Server

SSH server is available as an optional installation. You can install it from the OhMyDebn menu (Apps > Utility). You can then SSH to the system from other systems.

OhMyDebn's [firewall](firewall.md) denies inbound connections by default and OhMyDebn never opens a port for you, so the server stays unreachable until you allow port 22. The installer and the menu's status window show the firewall's current rules for that port, or, when there are none yet, the two commands to add one: allow from one address or range (recommended; the example given is this machine's own network), or allow from anywhere.

## Remote Desktop Client

[Remmina](https://remmina.org/), a remote desktop client for RDP and VNC, is available as an optional installation from the OhMyDebn menu (Apps > Utility > Remote Desktop Client (Remmina)). Use it to connect to another machine's desktop, such as an OhMyDebn machine running the Remote Desktop Server below.

## Remote Desktop Server

Remote desktop access to this machine over RDP, using [XRDP](https://www.xrdp.org/), is available as an optional installation from the OhMyDebn menu (Apps > Utility > Remote Desktop Server (XRDP)). It installs XRDP, lets it use the system's TLS certificate, limits each user to one desktop at a time (see below), and starts the service. Remote logins get your normal Cinnamon desktop. Connect from another machine with Remmina or any RDP client, using the address the menu shows and port 3389. It isn't available on [LCOS](installation.md#lcos), whose XLibre X server XRDP can't use.

Some things to know:

- As with SSH, the firewall stays closed to port 3389 until you allow it. The installer and status window show the current rules for that port, or the commands for allowing one address or range, or anywhere, when there are none yet.
- One desktop per user. A user's Cinnamon desktop can run locally or over RDP, not both at once, so log out of the local desktop before connecting, and log out of the remote session before using the local desktop again. OhMyDebn refuses the second login with a message saying which session is in the way. A remote session you disconnected from without logging out is still open; the message tells you how to end it.
- If one person needs to work at the screen while another connects remotely, give the remote person their own user account with a strong password. **Never leave an account's password empty: an account with an empty password can log in over RDP.** A user new to OhMyDebn gets a stock Cinnamon desktop until they run the installer once in their own session, with `bash /usr/share/ohmydebn/install.sh`, and afterwards refreshes their own desktop configuration with `ohmydebn-update`. Both need the user to have sudo rights.

To remove it later, run `ohmydebn-remote-desktop-server-remove`. It removes the packages and the settings OhMyDebn added, and leaves any firewall rule you created for you to remove.
