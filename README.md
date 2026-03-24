# Windows Welcome Message

A text-to-speech welcome greeting for Windows that speaks a personalized message when you log in. Includes a GUI configuration tool — no coding required to customize.

## Quick Start

1. **Download** this folder to any Windows PC
2. **Double-click `Setup.bat`** (or `WelcomeConfig.hta` directly) to open the settings GUI
3. Set your name, messages, voice, speed, and volume
4. Click **"Add to Startup"** to auto-run at login
5. Click **Preview** to hear it, then **Save**

That's it. Works on any Windows 7/8/10/11 machine with no installs needed.

## Files

| File | Purpose |
|------|---------|
| `Setup.bat` | Double-click to launch the config GUI (easy entry point) |
| `Welcome.vbs` | Main script — reads `config.ini` and speaks the greeting |
| `WelcomeConfig.hta` | GUI settings editor (name, messages, voice, speed, volume, startup install) |
| `config.ini` | Configuration file (edit by hand or use the GUI) |

### Legacy Scripts (Original Versions)

| File | Description |
|------|-------------|
| `Welcome firstname.txt` | Simple single-message version |
| `Welcome Random.txt` | Random message picker version |
| `Welcomefirstname_werrorhandling.txt` | Version with error handling and voice selection |

## Configuration

### Using the GUI (`WelcomeConfig.hta`)

Double-click to open. You can:

- **Name** — Set a custom name or leave blank to auto-detect from your Windows username
- **Messages** — Add multiple messages (one per line). A random one is picked each time. Placeholders: `{name}`, `{greeting}` (time-aware), `{day}` (day of week)
- **Day-specific messages** — Prefix with `[Monday]`, `[Friday]`, etc. to make a message only play on that day
- **Voice** — Pick from any installed Windows voice (David, Zira, Mark, etc.)
- **Speed** — Adjust from -10 (very slow) to 10 (very fast)
- **Volume** — Adjust from 0 to 100
- **Preview** — Hear the message before saving
- **Add/Remove from Startup** — One-click install/uninstall

### Editing `config.ini` Directly

```ini
# Name to greet (leave blank to auto-detect from Windows username)
name=Sarah

# Voice name (partial match, e.g. "David", "Zira")
voice=Zira

# Speech rate: -10 (slowest) to 10 (fastest)
rate=0

# Volume: 0 to 100
volume=100

# Messages — placeholders: {name}, {greeting}, {day}
message={greeting}, {name}! You turn boo-boos into woo-hoos!
message=Hey there, {name}! Ready to make today great?

# Day-specific messages (only play on that day)
message=[Monday] Rise and shine, {name}! Let's conquer this week!
message=[Friday] Happy Friday, {name}! You made it!
```

## How It Works

1. `Welcome.vbs` reads settings from `config.ini` (same folder)
2. If no name is set, it grabs the Windows username and extracts the first name
3. Picks a random message from the list
4. Replaces `{name}` with the actual name
5. Uses the Windows Speech API (SAPI) to speak it aloud

## Startup Installation

### Option A: Use the GUI (Recommended)
Click **"Add to Startup"** in `WelcomeConfig.hta`. It creates a shortcut in your Startup folder.

### Option B: Manual
1. Press `Win + R`, type `shell:startup`, press Enter
2. Create a shortcut to `Welcome.vbs` in that folder

### Option C: Task Scheduler
1. Open Task Scheduler (`Win + S` → "Task Scheduler")
2. Create Basic Task → "When I log on" → Start a program → browse to `Welcome.vbs`

## Troubleshooting

- **No sound?** Check that speakers are on. Run `WelcomeConfig.hta` and click Preview to test.
- **Wrong name?** Set it explicitly in the GUI or `config.ini`.
- **Want a different voice?** Install additional voices via Windows Settings → Time & Language → Speech.

## License

Free to use and modify.
