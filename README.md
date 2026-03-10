# uninstall-claw

A Claude Code skill that helps you cleanly remove Claw-family AI assistant tools from your Mac or Linux machine.

If you've tried OpenClaw, NanoClaw, ZeroClaw, PicoClaw, or any of the other *Claw variants and want them gone — this handles the full cleanup: services, config files, binaries, Docker containers, shell profile entries, and even reminds you to revoke OAuth tokens you might forget about.

## What it covers

- **OpenClaw** — LaunchAgent/systemd service, gateway, npm/pnpm/bun global, `~/.openclaw/`
- **NanoClaw** — Docker containers and images, cloned repo, `~/.nanoclaw/`
- **ZeroClaw** — Rust binary (cargo), systemd service, `~/.zeroclaw/`, `~/.config/zeroclaw/`
- **PicoClaw** — standalone binary, Docker Compose, `~/.picoclaw/`
- **IronClaw, TinyClaw, NullClaw** — binaries, config dirs, services

## How it works

1. Runs a detection script that scans your system (read-only, safe to run)
2. Shows you exactly what it found
3. You pick what to remove — everything, specific tools, or just a dry run
4. Removes things in the right order: stop services, run built-in uninstallers, delete configs, remove binaries, clean up Docker
5. Reminds you to revoke OAuth tokens for any connected services

It always asks before deleting anything.

## Install

**Option 1: Install as a plugin (recommended)**

In Claude Code, add this repo as a marketplace and install:

```
/plugin marketplace add C0ldSmi1e/uninstall-claw-skills
/plugin install uninstall-claw@uninstall-claw-skills
```

Or just run `/plugin` and browse for it in the interactive menu.

**Option 2: Manual copy**

```bash
git clone https://github.com/C0ldSmi1e/uninstall-claw-skills.git
cp -r uninstall-claw-skills/uninstall-claw ~/.claude/skills/
```

**Option 3: Just run the detection script**

If you only want to see what's installed without removing anything:

```bash
curl -fsSL https://raw.githubusercontent.com/C0ldSmi1e/uninstall-claw-skills/main/uninstall-claw/scripts/detect-claw.sh | bash
```

## Usage

Once installed, just ask Claude Code something like:

- "help me uninstall openclaw"
- "remove all the claw tools from my system"
- "I have some nanoclaw docker containers I want to clean up"
- "how do I get rid of zeroclaw?"

The skill triggers automatically when it detects you're asking about removing claw tools.

## Supported platforms

- macOS (LaunchAgents, Homebrew, etc.)
- Linux (systemd, etc.)

## License

MIT
