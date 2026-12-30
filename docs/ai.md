OhMyDebn includes several different options for your AI needs: OpenCode, OpenCode Desktop, Claude Code, Claude Desktop, ChatGPT, Codex, Grok Build, Crush, Pi, Oh My Pi, T3 Code, Herdr TUI and Herdr App, and Visual Studio Code with GitHub Copilot AI.

## Default AI Assistant

Hotkey Super + A always launches your *default* AI assistant, so whichever one you use most is just a keypress away. If you haven't picked one yet and OpenCode isn't installed, it opens the OhMyDebn menu on Apps > AI instead, so you can choose any of them: the one you pick is installed and becomes your default. Until you pick one yourself, the default is OpenCode, if it's installed.

## The AI button

The robot on the panel, right after the OhMyDebn menu's grinning face, opens a short list:

- **Open** your default AI assistant (it names it, such as Open Claude Code), the same as Super + A. If you haven't chosen one yet and OpenCode isn't installed, this item is **Choose an AI assistant** instead, which opens Apps > AI.
- **Make a theme**: your assistant asks what look or inspiration you have in mind, builds a new [desktop theme](desktop-themes.md) and switches to it.
- **Make an app**: your assistant asks what the app should do, builds it, and adds it to the Cinnamon menu.
- **Fix my desktop**: your assistant checks your installation with `ohmydebn-doctor`, explains anything it finds, asks what you're seeing, and fixes the problem, asking before it changes anything.
- **Open another assistant** opens Apps > AI, to open or install a different one. To change which one the AI button and `Super + A` open, use Setup > Defaults > Agent.

Make a theme, Make an app and Fix my desktop start your assistant with the request as its first message. OpenCode, Claude Code, Codex, Grok Build, Pi and Oh My Pi take it directly. The others (OpenCode Desktop, Claude Desktop, ChatGPT, Crush, T3 Code, Herdr TUI, Herdr App and VS Code) open as usual with the request on the clipboard: paste it as your first message (`Ctrl + Shift + V` in a terminal). Your assistant still asks before running commands or changing files, as it always does.

If you remove the button from the panel, updates won't put it back.

When you install one of these AI tools from the OhMyDebn menu, you'll be asked whether to make it your default. The default answer is no, so your current default stays unless you type `y`. The first one you install, if OpenCode isn't installed, becomes your default without the question.

To change your default AI assistant at any time, go to OhMyDebn Menu > Setup > Defaults > Agent. It lists the AI tools you have installed, marks your current default, and makes whichever one you pick the new default.

If you're in a terminal, the `a` alias runs your default assistant directly in that terminal (or opens it on the current directory for GUI options like ChatGPT and VS Code; Claude Desktop, OpenCode Desktop, T3 Code and Herdr App just open).

## Drop-down Console

Hotkey `Super` + the key left of `1` (`` ` `` on a US keyboard) drops down a console: a terminal in the middle of your screen, above your other windows, running your [default AI assistant](#default-ai-assistant). Press the same keys again to hide it; if it's behind other windows or on another workspace, the press brings it back to you instead. Whatever runs in it keeps running while it's hidden, so you can ask your assistant something, hide the console, and come back to the same conversation from any workspace. It opens on the monitor your mouse is on, and stays floating even when [window tiling](window-tiling.md) arranges your other windows.

When your assistant exits, the console carries on as a shell. If your default assistant is a desktop app (Claude Desktop, ChatGPT, OpenCode Desktop, T3 Code, Herdr App or VS Code), or a terminal one you haven't installed yet, the console opens a shell and says so. Closing the console ends what was running in it; the next press starts a fresh one.

## OpenCode

OpenCode is available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI). [OpenCode](https://opencode.ai/) runs in a terminal and automatically adapts to our [desktop themes](desktop-themes.md). If you pick a different theme in OpenCode, it keeps that choice instead. To follow your OhMyDebn theme again, pick the system theme there. From an existing terminal session, the `c` alias runs OpenCode directly.

![OhMyDebn opencode-cli](images/ohmydebn-opencode-cli.png)

OhMyDebn installs OpenCode 2. If you used OpenCode 1 before, your settings, sign-ins and conversations carry over: OpenCode converts its data to its new format the first time it starts, so it can't go back to version 1 afterwards. Plugins written for OpenCode 1 don't run in OpenCode 2 and need porting; see OpenCode's [guide to moving from version 1](https://opencode.ai/v2/docs/migrate-v1). OpenCode updates come with OhMyDebn's, so OpenCode's own `/update` command just tells you to update with your package manager.

## OpenCode Desktop

OpenCode Desktop is OpenCode's desktop app: the same OpenCode, in a window of its own instead of a terminal. It's available as an optional installation on x86_64 and arm64. You can install it from the OhMyDebn menu (Apps > AI), where it's listed as "OpenCode App (desktop GUI)". You can then run it from the menu.

It uses the same settings, sign-ins and conversations as the [OpenCode](#opencode) terminal app. OhMyDebn keeps the two on the same version, and updates come with OhMyDebn's, so the app's own "Check for updates" always says you're up to date.

Unlike the terminal app, it doesn't take its colors from your [desktop theme](desktop-themes.md): it has its own themes, which you choose in its File > Settings > Appearance. With its Color scheme left on System, it switches between light and dark along with your OhMyDebn theme.

## Claude Code

[Claude Code](https://claude.com/claude-code) is available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI). You can run it in an existing terminal session with the `claude` command. Alternatively, you can use hotkey Ctrl + Alt + C to start a terminal and run Claude. That hotkey checks to see if it's installed first, so even on a new installation you can just press Ctrl + Alt + C and it will install and then run. Claude Code automatically adapts to our [desktop themes](desktop-themes.md).

Claude Code installs on its stable release channel, which is about a week behind the newest release and skips releases with serious bugs. To get every release as soon as it ships, switch to the latest channel in OhMyDebn Menu > Update > Channel > Claude Code. See [Channels](updating.md#channels).

## Claude Desktop

[Claude Desktop](https://claude.com/download) is Anthropic's desktop app for Claude, with Claude Code built in, and is available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI), where it's listed as "Claude Desktop (Anthropic GUI)" to distinguish it from the Claude Code terminal app above. You can then run it from the menu. It follows your theme's light or dark mode.

You sign in with your Claude account. Chat works on any plan, while Claude Code and some other features need a paid plan (Pro, Max, Team or Enterprise). Anthropic's Linux version is still in beta: Computer Use and dictation aren't available on Linux yet.

Larger tasks, which Claude Desktop used to keep in a separate Cowork tab, now start from any chat. Claude can run them in a virtual machine on your computer, and OhMyDebn installs the software that virtual machine needs along with Claude Desktop. If those tasks won't start, check that your computer has what that virtual machine needs:

- Hardware virtualization turned on in your computer's firmware (BIOS or UEFI) settings. If OhMyDebn itself runs in a virtual machine, that virtual machine needs nested virtualization turned on.
- Your user in the `kvm` group. To join it, run `sudo usermod -aG kvm $USER`, then log out and back in.
- At least 8 GB of memory. The virtual machine uses 4 GB of it while it runs.
- About 25 GB of free disk space.

Claude Desktop updates come from Anthropic's own repository whenever you update OhMyDebn.

## ChatGPT

[ChatGPT](https://chatgpt.com/) is OpenAI's desktop app and is available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI), where it's listed as "ChatGPT (OpenAI GUI)" to distinguish it from Codex below. You can then run it from the menu.

## Codex

[Codex](https://github.com/openai/codex) is OpenAI's terminal-based coding agent and is available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI), where it's listed as "Codex (OpenAI CLI)". From an existing terminal session, the `codex` alias runs it directly.

Codex updates come from the OhMyDebn repository whenever you update OhMyDebn, so Codex doesn't check for new versions itself. Leave that off: Codex's own updater can't update OhMyDebn's copy, and would install a second one outside it.

OhMyDebn also turns off Codex's usage analytics, which it would otherwise send to OpenAI. To send them, add these lines to `~/.codex/config.toml`:

```toml
[analytics]
enabled = true
```

## Grok Build

[Grok Build](https://x.ai/cli) is xAI's terminal-based coding agent and is available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI), where it's listed as "Grok Build (xAI CLI)". From an existing terminal session, the `grok` alias runs it directly. Grok Build automatically adapts to our [desktop themes](desktop-themes.md).

Grok Build needs either a SuperGrok or X Premium+ subscription, which you sign in with by running `grok login`, or an xAI API key from [console.x.ai](https://console.x.ai), which you set as the `XAI_API_KEY` environment variable.

OhMyDebn starts Grok Build, from the menu, the `grok` alias or T3 Code, with its product analytics, usage metrics and crash reports turned off. To send them, add these lines to `~/.grok/config.toml` (if it already has a `[features]` section, add the `telemetry` line there):

```toml
[features]
telemetry = true
```

Any `telemetry` setting there is yours: OhMyDebn leaves it to Grok Build.

## Crush

[Crush](https://github.com/charmbracelet/crush) is Charm's terminal-based coding agent and is available as an optional installation. Like OpenCode, it isn't tied to one AI company: it works with models from Anthropic, OpenAI, Google, OpenRouter and many other providers, including models you run yourself, and you can switch models in the middle of a session. You can install it from the OhMyDebn menu (Apps > AI), where it's listed as "Crush (Charm, any model)". From an existing terminal session, the `crush` alias runs it directly.

To choose a model, press `Ctrl + L` in Crush, pick a provider, and paste your API key for it. Charm also offers its own subscription, Hyper, which you can choose there and sign in to.

Crush adapts to our [desktop themes](desktop-themes.md): a new theme shows the next time Crush starts. If you pick a different theme in Crush itself, it keeps that choice instead. To follow your OhMyDebn theme again, pick the ohmydebn theme there.

Crush updates come from the OhMyDebn repository whenever you update OhMyDebn.

OhMyDebn turns off Crush's usage metrics, which it would otherwise send to Charm: it sets `"disable_metrics": true` under `"options"` in `~/.config/crush/crush.json`. To send them, change that to `false`. OhMyDebn does this only once, so your choice stays.

## Pi

[Pi](https://github.com/earendil-works/pi) is a terminal-based coding agent from earendil-works and is available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI). From an existing terminal session, the `pi` alias runs it directly.

Pi updates come from the OhMyDebn repository whenever you update OhMyDebn, so Pi doesn't check for new versions itself.

## Oh My Pi

[Oh My Pi](https://github.com/can1357/oh-my-pi) is Stencil Labs' extended version of [Pi](#pi): a terminal-based coding agent with built-in code navigation and debugging, and support for many AI providers, including signing in with a subscription you already have. It's available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI), where it's listed as "Oh My Pi (Stencil Labs)". From an existing terminal session, the `omp` alias runs it directly. Oh My Pi automatically adapts to our [desktop themes](desktop-themes.md).

Oh My Pi updates come from the OhMyDebn repository whenever you update OhMyDebn, so OhMyDebn turns off its own update check and auto-update when it installs Oh My Pi. Its update command can't update OhMyDebn's copy, so leave these off.

## T3 Code

[T3 Code](https://github.com/pingdotgg/t3code) is a desktop app that runs your AI coding agents side by side in one window. It isn't an AI assistant itself: it works with the agents you already have installed, such as OpenCode, Claude Code, Codex, Grok Build, and Pi, so install at least one of those first. T3 Code is available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI), where it's listed as "T3 Code (agent GUI)". You can then run it from the menu.

T3 Code automatically adapts to our [desktop themes](desktop-themes.md). If you pick a different theme in T3 Code's own Settings > Appearance, it keeps that choice instead. To follow your OhMyDebn theme again, select the OhMyDebn theme there.

If T3 Code shows one of your installed agents as turned off, turn it on in T3 Code's Settings > Providers.

In OhMyDebn's T3 Code, product usage data and diagnostic traces are turned off. To send them, add `export T3CODE_TELEMETRY_ENABLED=true` to `~/.profile` (or to `~/.zshrc` if you've made zsh your login shell with `chsh`), then restart T3 Code. T3 Code reads it from your login shell, which is bash unless you've changed it, even though OhMyDebn's terminals run zsh.

T3 Code also adds a `t3` command, which runs it from a terminal, and usage data is off there too. But `t3 up`, `t3 service install` and `t3 update` download T3 Code's own copy from its makers. OhMyDebn doesn't update that copy or change its settings, so it can send usage data.

## Herdr TUI

[Herdr TUI](terminal.md#herdr-tui) runs your AI coding agents' terminals in a background server, so they keep working when you close the terminal. It's in the OhMyDebn menu under Apps > AI, where it's listed as "Herdr TUI (agent terminal)", as well as under Apps > Terminals. From an existing terminal session, the `herdr` alias runs it directly, installing it first if it isn't there yet.

## Herdr App

[Herdr App](https://github.com/herdrdev/herdr-app) is a desktop app for your terminals and AI coding agents. It keeps them in spaces and tabs, shows which agents are waiting for you, and runs any agent you have installed, such as OpenCode, Claude Code, Codex, Grok Build, and Pi. It's available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI), where it's listed as "Herdr App (agent GUI)". You can then run it from the menu.

Your terminals keep running when you close Herdr App's window, and after you log out, so you can come back to them; restarting your computer ends them. (Without systemd, as on Devuan, LCOS or MX Linux started with sysvinit, they keep running when you close the window, but not after you log out.) It's a different app from [Herdr TUI](#herdr-tui), which runs in a terminal and which you can install too.

Herdr App updates come from the OhMyDebn repository whenever you update OhMyDebn. OhMyDebn builds it with its own update check and its usage reports turned off.

## Visual Studio Code with GitHub Copilot AI

[Visual Studio Code](https://code.visualstudio.com/) with [GitHub Copilot](https://github.com/features/copilot) is available as an optional installation. You can install it from the OhMyDebn menu (Apps > AI or Apps > Editors). You can run it from the menu or hotkey Ctrl + Super + S. That hotkey checks to see if it's installed first, so even on a new installation you can just press Ctrl + Super + S and it will install and then run.

OhMyDebn turns off VS Code's telemetry, which it would otherwise send to Microsoft, by setting `"telemetry.telemetryLevel": "off"` in its settings. To send it, change Telemetry Level in VS Code's Settings. OhMyDebn does this only once, so your choice stays. GitHub Copilot's own data collection follows your GitHub account's settings.

## OhMyDebn skill

OhMyDebn includes an OhMyDebn skill that most of these AI tools, including Claude Code, OpenCode, OpenCode Desktop, Codex, Crush and Pi, can use to understand more about the underlying platform:

<video src="../images/ohmydebn-opencode-skill.mp4" controls></video>

If you install Google Antigravity yourself, the next OhMyDebn update after you first run it links the skill where Antigravity looks, so it works there too.
