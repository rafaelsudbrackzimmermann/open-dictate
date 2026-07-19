# open-dictate 🎤

**Free voice dictation for Linux, powered by free AI APIs. Currently uses
Google Gemini's free tier, with an optional Groq fallback. More providers
can be added over time: whichever free API is worth using.**

Press a hotkey, speak, then press it again. Your speech comes back as
clean, punctuated text (filler words removed), **pasted right where your
cursor is**, copied to the clipboard, and shown in an editable review
window.

It works like [Wispr Flow](https://wisprflow.ai/), but it is open source,
runs on Linux, and costs exactly $0: the Gemini API free tier requires no
credit card, and an automatic model cascade makes the most of the free
daily quotas.

| Recording overlay | Review window |
|---|---|
| ![Recording overlay](screenshots/recording.png) | ![Review window](screenshots/review.png) |

| Connection failure with retry | API key setup (masked) |
|---|---|
| ![Failure overlay with retry](screenshots/retry.png) | ![API key setup window](screenshots/keys.png) |

## How it works

1. Press the hotkey. A small overlay appears and starts recording.
2. Speak naturally ("so, um, I think we should, like, reschedule...")
3. Press the hotkey again (or Enter, or click the overlay).
4. About 2 seconds later, *"I think we should reschedule."* is pasted at
   your cursor, copied to your clipboard, and shown in a review window.

Extras you get for free:

- **Model cascade**: tries the best Gemini model first and falls back to
  the next one when a daily quota runs out. Limits differ per account;
  the defaults give around 560 dictations per day.
- **Daily usage counter** shown on the overlay and in notifications.
- **Any language**: Gemini auto-detects the language you speak.
- **Single review window**: new dictations replace its content, so
  windows never pile up. Edit the text and re-copy it if you want.
- **Optional Groq fallback**: add a free [Groq](https://console.groq.com)
  API key and, if Gemini is ever down or exhausted, transcription falls
  back to Whisper + Llama on Groq's free tier.
- **Hallucination guard**: silent or empty audio is detected and
  discarded instead of producing invented text.
- **Retry on failure**: if the network drops or the API errors out, your
  audio is kept and the overlay shows a Retry button. Fix your connection
  and try again without losing the dictation.
- **In-app key setup**: set or change your API keys from the interface
  (discreet 🔑 icon). Keys are displayed masked, no config file editing
  is needed, and the setup window opens automatically on first run.

## Requirements

| What | Why | Package (Arch / Debian-Ubuntu / Fedora) |
|---|---|---|
| Linux with **Wayland** | clipboard and recording tools below | preinstalled |
| **Python 3.11+** | the app itself (single script) | usually preinstalled |
| **PyQt6** | the overlay and review window | `python-pyqt6` / `python3-pyqt6` / `python3-pyqt6` |
| **PipeWire** (`pw-record`) | microphone recording | `pipewire` / `pipewire-bin` / `pipewire-utils` |
| **wl-clipboard** (`wl-copy`) | clipboard | `wl-clipboard` (same on all) |
| **libnotify** (`notify-send`) | desktop notifications | `libnotify` / `libnotify-bin` / `libnotify` |
| **ydotool** *(optional)* | auto-paste at cursor (Ctrl+V injection) | `ydotool` (same on all) |
| **KDE Plasma** *(optional)* | automatic hotkey registration | preinstalled on KDE |

> **Not on KDE?** Everything works on any Wayland desktop. You just bind
> the hotkey manually (GNOME: Settings > Keyboard > Custom Shortcuts >
> command: `~/.local/bin/dictate`).

> **Windows / macOS:** not supported yet. The recording, clipboard,
> hotkey, and paste layers are Linux/Wayland specific. The core (Gemini
> cascade and prompt) is portable Python; see *Roadmap* below.

## Install

```bash
git clone https://github.com/rafaelsudbrackzimmermann/open-dictate.git
cd open-dictate
bash install.sh
```

The installer:

1. Installs the dependencies above (pacman/apt/dnf/zypper).
2. Sets up the `ydotoold` system service for auto-paste.
3. Installs the `dictate` command and a desktop entry.
4. Asks for your **free Gemini API key**. Create one at
   **https://aistudio.google.com/apikey** (Google account, no credit card).
5. On KDE, registers the global hotkey **Ctrl+Alt+D**.

**Then log out and back in.** On KDE, new app shortcuts only activate at
session start. This is the number one "it doesn't work" cause!

### Manual key setup

You can also skip this entirely: run the app without a key and the key
setup window opens by itself. Later, the small **🔑** icon in the review
window (or on the failure overlay) edits both keys at any time, with the
values masked like a password field.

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
| Finish and transcribe | hotkey again, or **Enter**, or click the overlay |
| Cancel | **Esc** on the overlay |
| Re-copy edited text | **📋 Copy** button in the review window |
| Close review window | **Esc** or **Close**, or just leave it open |
| Retry a failed transcription | **🔄 Retry** button, **Enter**, or the hotkey |
| Change API keys | small **🔑** icon (review window or failure overlay) |

## Custom writing style

You can tell the AI how you want your dictations written. Click the
**⚙️ Style** button in the review window, type your instructions, and
save:

![Writing style editor](screenshots/style.png)

Or create the file by hand; every transcription will follow it:

```bash
cat > ~/.config/open-dictate/style.txt <<'EOF'
Never use em dashes; prefer commas or separate sentences.
Write as naturally as possible, exactly expressing what was said.
EOF
```

Any instruction works: "always use formal language", "expand
abbreviations", "format lists with bullet points", and so on. Delete the
file to go back to the default behavior.

## Quotas: what does "free" actually mean?

The Gemini API free tier gives each **model** a daily request quota
(1 dictation = 1 request). Limits vary per account. Check yours at
https://aistudio.google.com/rate-limit and edit the `MODELS` table at the
top of the `dictate` script to match. Quotas reset at midnight Pacific
time. When a model's quota runs out, the cascade moves to the next one
automatically. With the Groq fallback configured you get an extra 2,000
requests per day on top.

## Troubleshooting

- **Hotkey does nothing (KDE):** log out and back in. KDE only activates
  shortcuts of newly registered apps at session start. Launching the
  "Dictation" app from the menu works immediately; only the hotkey needs
  the re-login.
- **No auto-paste:** check `systemctl status ydotoold`. Without it, the
  text still lands on the clipboard, so paste with Ctrl+V. Note that most
  terminals use Ctrl+Shift+V, so paste manually there.
- **No API key configured:** the key setup window opens automatically.
  Paste your key there, or see *Manual key setup* above.
- **Transcription failed (no internet, API down):** the overlay keeps
  your audio and shows a **🔄 Retry** button. Reconnect and retry; the
  dictation is only discarded if you press Cancel. Connectivity is
  checked before sending and every 10 seconds while transcribing, so a
  dropped connection fails fast. There is no total time limit, so long
  dictations can take as long as they need.
- **"No speech detected":** the audio was silent or unintelligible, so
  the guard against AI-invented text kicked in.
- **Recording is empty:** test your mic with
  `pw-record test.wav` (Ctrl+C to stop, `pw-play test.wav` to hear it).

## Security notes

- Your API key lives in `~/.config/open-dictate/api_key` (mode 600) and
  is **never** committed (see `.gitignore`).
- Audio is sent to Google's (or Groq's) API for transcription. Don't
  dictate secrets you wouldn't type into a cloud service.
- The `ydotoold` service exposes a keyboard-injection socket with mode
  0666, so any local user can inject keystrokes. That is fine on a
  single-user desktop; tighten the permissions in `ydotoold.service` on
  shared machines.

## Roadmap

- [ ] Windows/macOS support. The Gemini cascade is plain portable Python;
  what's needed is swapping the platform layers: `pw-record` to
  [sounddevice](https://pypi.org/project/sounddevice/), `wl-copy` to
  [pyperclip](https://pypi.org/project/pyperclip/), ydotool/KDE hotkey to
  [pynput](https://pypi.org/project/pynput/). PRs welcome!
- [ ] X11 support (`xclip`/`xdotool` variants)
- [x] Configurable writing style via config file (see *Custom writing style*)
- [ ] More free API providers (the name is *open*-dictate for a reason)

## License

[MIT](LICENSE)
