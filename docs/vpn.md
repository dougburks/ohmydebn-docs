OhMyDebn supports two VPN options: [Cloudflare WARP](https://one.one.one.one/) and [Tailscale](https://tailscale.com/). Both are available as optional installations. You can install either via the OhMyDebn menu (Apps > VPN).

Both need systemd: each runs a background service that only systemd starts. So neither is available on [Devuan, LCOS, or MX Linux with sysvinit](installation.md#devuan-6-excalibur), where opening one from the menu explains this instead of installing it.

## Cloudflare WARP

[Cloudflare WARP](https://one.one.one.one/) is available as an optional installation. You can install it from the OhMyDebn menu (Apps > VPN). You can run it from the menu or [hotkey](hotkeys.md) `Ctrl + Alt + W`. That hotkey checks to see if it's installed first, so even on a new installation you can just press `Ctrl + Alt + W` and it will install and then run.

## Tailscale

[Tailscale](https://tailscale.com/) is available as an optional installation. You can install it from the OhMyDebn menu (Apps > VPN). You can then run it from the menu.

## IPsec VPNs

For security, OhMyDebn stops the Linux kernel from loading a few rarely used modules that have had serious vulnerabilities. IPsec VPNs, such as those set up with strongSwan or Libreswan, need two of them (`esp4` and `esp6`), and so does the AFS network file system (`rxrpc`). WARP, Tailscale, WireGuard and OpenVPN don't use any of them.

If you need one of these, turn the block off by emptying its file:

```bash
sudo truncate -s 0 /etc/modprobe.d/disable-esp4-esp6-rxrpc.conf
```

Then apply the change to the files your system starts from:

```bash
sudo update-initramfs -u
```

Empty the file rather than deleting it, since the next OhMyDebn update puts a missing one back. To turn the block on again, delete the file and [update OhMyDebn](updating.md).
