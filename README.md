# open-dictate 🎤

**Free voice dictation for Linux, powered by free AI APIs — currently
Google Gemini's free tier, with a Groq fallback. More providers may come:
whichever free API is worth using.**

Press a hotkey, speak, press it again — your speech comes back as clean,
punctuated text (filler words removed), **pasted right where your cursor is**,
copied to the clipboard, and shown in an editable review window.

Think [Wispr Flow](https://wisprflow.ai/), but open source, running on
Linux, and **costing exactly $0**: it uses the Gemini API free tier (no
credit card required) with an automatic model cascade to make the most of
the free daily quotas.

| Recording overlay | Review window |
|---|---|
| ![Recording overlay](screenshots/recording.png) | ![Review window](screenshots/review.png) |

## How it works

1. Press the hotkey → a small overlay appears and starts recording
2. Speak naturally ("so, um, I think we should, like, reschedule...")
3. Press the hotkey again (or Enter, or click the overlay)
4. ~2 seconds later: *"I think we should reschedule."* is pasted at your
   cursor, copied to your clipboard, and shown in a review window

Extras you get for free:

- **Model cascade** — tries the best Gemini model first, falls back to the
  next when a daily quota runs out (limits differ per account; the defaults
  give ~560 dictations/day)
- **Daily usage counter** shown on the overlay and in notifications
- **Any language** — Gemini auto-detects the language you speak
- **Single review window** — new dictations replace its content, no window
  clutter; edit the text and re-copy if you want
- **Optional Groq fallback** — add a free [Groq](https://console.groq.com)
  API key and, if Gemini is ever down or exhausted, transcription falls
  back to Whisper + Llama on Groq's free tier
- **Hallucination guard** — silent/empty audio is detected and discarded
  instead of producing invented text

## Requirements

| What | Why | Package (Arch / Debian-Ubuntu / Fedora) |
|---|---|---|
| Linux with **Wayland** | clipboard & recording tools below | — |
| **Python 3.11+** | the app itself (single script) | usually preinstalled |
| **PyQt6** | the overlay and review window | `python-pyqt6` / `python3-pyqt6` / `python3-pyqt6` |
| **PipeWire** (`pw-record`) | microphone recording | `pipewire` / `pipewire-bin` / `pipewire-utils` |
| **wl-clipboard** (`wl-copy`) | clipboard | `wl-clipboard` (same on all) |
| **libnotify** (`notify-send`) | desktop notifications | `libnotify` / `libnotify-bin` / `libnotify` |
| **ydotool** *(optional)* | auto-paste at cursor (Ctrl+V injection) | `ydotool` (same on all) |
| **KDE Plasma** *(optional)* | automatic hotkey registration | — |

> **Not on KDE?** Everything works on any Wayland desktop — you just bind
> the hotkey manually (GNOME: Settings → Keyboard → Custom Shortcuts →
> command: `~/.local/bin/dictate`).

> **Windows / macOS:** not supported yet — the recording, clipboard,
> hotkey, and paste layers are Linux/Wayland-specific. The core (Gemini
> cascade + prompt) is portable Python; see *Roadmap* below.

## Install

```bash
git clone https://github.com/rafaelsudbrackzimmermann/open-dictate.git
cd open-dictate
bash install.sh
```

The installer:

1. Installs the dependencies above (pacman/apt/dnf/zypper)
2. Sets up the `ydotoold` system service for auto-paste
3. Installs the `dictate` command and a desktop entry
4. Asks for your **free Gemini API key** — create one at
   **https://aistudio.google.com/apikey** (Google account, no credit card)
5. On KDE: registers the global hotkey **Ctrl+Alt+D**

**Then log out and back in** (on KDE, new app shortcuts only activate at
session start — this is the #1 "it doesn't work" cause!).

### Manual key setup

```bash
mkdir -p ~/.config/open-dictate
echo 'YOUR-GEMINI-API-KEY' > ~/.config/open-dictate/api_key
chmod 600 ~/.config/open-dictate/api_key

# optional Groq fallback:
echo 'gsk_YOUR-GROQ-KEY' > ~/.config/open-dictate/groq_key
```

## Usage

| Action | How |
|---|---|
| Start dictating | hotkey (default **Ctrl+Alt+D**) |
| Finish & transcribe | hotkey again, or **Enter**, or click the overlay |
| Cancel | **Esc** on the overlay |
| Re-copy edited text | **📋 Copy** button in the review window |
| Close review window | **Esc** or **Close** — or just leave it open |

## Quotas: what does "free" actually mean?

The Gemini API free tier gives each **model** a daily request quota
(1 dictation = 1 request). Limits vary per account — check yours at
https://aistudio.google.com/rate-limit and edit the `MODELS` table at the
top of the `dictate` script to match. Quotas reset at midnight Pacific
time. When a model's quota runs out, the cascade moves to the next one
automatically; with the Groq fallback configured you get an extra ~2,000
requests/day on top.

## Troubleshooting

- **Hotkey does nothing (KDE):** log out and back in. KDE only activates
  shortcuts of newly registered apps at session start. (Launching the
  "Dictation" app from the menu works immediately — only the hotkey needs
  the re-login.)
- **No auto-paste:** check `systemctl status ydotoold`. Without it, the
  text still lands on the clipboard — paste with Ctrl+V. Note that most
  terminals use Ctrl+Shift+V, so paste manually there.
- **"API key not found" notification:** see *Manual key setup* above.
- **"No speech detected":** the audio was silent or unintelligible — the
  guard against AI-invented text kicked in.
- **Recording is empty:** test your mic with
  `pw-record test.wav` (Ctrl+C to stop, `pw-play test.wav` to hear it).

## Security notes

- Your API key lives in `~/.config/open-dictate/api_key` (mode 600),
  and is **never** committed (see `.gitignore`).
- Audio is sent to Google's (or Groq's) API for transcription — don't
  dictate secrets you wouldn't type into a cloud service.
- The `ydotoold` service exposes a keyboard-injection socket with mode
  0666 (any local user can inject keystrokes). Fine on a single-user
  desktop; tighten the permissions in `ydotoold.service` on shared
  machines.

## Roadmap

- [ ] Windows/macOS support — the Gemini cascade is plain portable Python;
  what's needed is swapping the platform layers: `pw-record` →
  [sounddevice](https://pypi.org/project/sounddevice/), `wl-copy` →
  [pyperclip](https://pypi.org/project/pyperclip/), ydotool/KDE hotkey →
  [pynput](https://pypi.org/project/pynput/). PRs welcome!
- [ ] X11 support (`xclip`/`xdotool` variants)
- [ ] Configurable prompt/language via config file
- [ ] More free API providers (the name is *open*-dictate for a reason)

## License

[MIT](LICENSE) — built with the help of Claude (Anthropic).
