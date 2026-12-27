# Simple GNU/Linux offline password generator

Offline password generator for Linux, written in Bash.
Simple, fast, and based on the KISS principle.

## Features

- Configurable password length (16 characters by default)
- Lowercase, uppercase, digits, and configurable special characters
- Prefilled, editable special-character field
- Automatic clipboard copying when a clipboard tool is available
- Sober terminal colors and status messages
- Generate another password and reuse previous settings
- Multilingual interface with automatic locale detection
- Conditional reset to original defaults with target values shown
- Diversity guarantee for enabled character classes
- Estimated crack time based on the Hive Systems table, with matching colors and a horizontal severity scale
- Cryptographically secure randomness from `/dev/urandom`
- 100% offline

## Screenshots

| Screenshot 1 | Screenshot 2 |
| --- | --- |
| <img width="1294" height="714" alt="Screenshot from 2026-12-27 21-24-21" src="https://github.com/user-attachments/assets/16c33a45-f9d5-49ce-93e7-9fc607d4f7ee" /> | <img width="1294" height="714" alt="Screenshot from 2026-12-27 21-24-47" src="https://github.com/user-attachments/assets/2bb7a405-f7a1-43a5-97fb-d15c57774d2b" /> |



## Languages

The interface defaults to English and detects the system locale through `LANGUAGE`, `LC_ALL`, `LC_MESSAGES`, or `LANG`.

Supported languages:
- English (`en`)
- French (`fr`)
- Italian (`it`)
- German (`de`)
- Spanish (`es`)
- Portuguese (`pt`)

If the locale is missing or unsupported, the interface falls back to English. You can override detection for a single run, for example:

```bash
LANGUAGE=fr ./password-generator.sh
```

## Usage

```bash
chmod +x password-generator.sh
./password-generator.sh
```

The script asks:
1. Whether to use the default length of 16. The language-specific yes key or Enter keeps it; `N` requests a new length.
2. Whether to use the default special characters. The language-specific yes key or Enter keeps them; `N` opens the prefilled, editable field.
3. Whether to generate another password. The language-specific yes key or Enter accepts; `N` stops.

On subsequent generations, the script asks whether to reuse the previous length and special characters. Enter accepts the reuse; `N` opens modification of the value.

For length and special-character questions, `R` is offered only when the current value differs from the original default. The reset label shows the target value (for example, `16` for length); reset restores the original program defaults: 16 characters and `+/*-=$@!?~#|`.

## Robustness estimate

The diversity guarantee includes lowercase, uppercase, digits, and symbols when enabled, provided the length is long enough; otherwise, it is skipped.

The crack-time indicator uses the Hive Systems table (12× RTX 5090, bcrypt cost 10). Large values use scientific notation, for example `94 × 10¹⁵ years`. Lengths above 18 use the row-18 estimate prefixed by `>`.

Colors match the table:
- Purple: instantaneous
- Red: less than 2 years
- Orange: 2 years to less than 5 billion years
- Green: 5 billion years or more

The interface shows the source next to the estimate and a horizontal scale with `▶` marking the current category.

## Copying the password

The script copies the password automatically when a clipboard tool is available:
- **Wayland** (`XDG_SESSION_TYPE=wayland`): `wl-copy`
- **X11** (`XDG_SESSION_TYPE=x11`): `xclip` or `xsel`

Otherwise, select the password with the mouse and use:
- **Linux**: `Ctrl+Shift+C`
- **macOS**: `Cmd+C`

## Prerequisites

- Bash
- `head` and `tr` (standard Linux tools)
- `/dev/urandom`
- For automatic copying: `wl-clipboard` on Wayland, or `xclip`/`xsel` on X11

## Development

This project was developed with assistance from **Mistral Code**.

## License

This project is licensed under the **GNU General Public License v3.0 or later** (`GPL-3.0-or-later`). See [LICENSE](LICENSE).

The optional clipboard programs (`wl-copy`, `xclip`, and `xsel`) are external tools invoked by the script. They are not bundled with or linked to this project and remain under their own licenses.
