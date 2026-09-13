# Desktop themes

Open **Desktop Appearance** in the app launcher, or press **Super + Shift + T**.
Select a palette and background, then click **Apply appearance**.
The picker rereads this directory each time it opens.

## Add a theme

1. Copy `tokyo-night/` to a new folder, e.g. `my-theme/`.
2. Edit `my-theme/theme.json`: set its display name and colors.
3. Put PNG, JPEG, WebP or SVG backgrounds in `my-theme/wallpapers/`.
4. Open Desktop Appearance. The new theme and backgrounds appear automatically.

Folder names allow letters, numbers, underscores and hyphens.
Every color is `#RRGGBB`. `terminal_palette` contains 16 ANSI colors in order.
Required color roles:

- `background`: top bar
- `panel`: popup / launcher background
- `surface`: inset cards and hover states
- `border`: subtle outlines / dividers
- `text`, `muted`, `dim`: main, secondary and subdued text
- `accent`, `violet`, `warning`: primary, secondary and alert colors
- `selection`: selected rows
- `desktop`: solid desktop background
- `terminal`: terminal background

The optional `wallpapers` list can reference theme-relative or absolute paths.
Images in the `wallpapers/` directory are also discovered automatically.
`default_wallpaper` is an image path or an empty string for a solid background.
`font` sets the shell's GUI font. Terminal fonts remain independently configured.

## Commands

```sh
~/.local/bin/desktop-theme list
~/.local/bin/desktop-theme validate my-theme
~/.local/bin/desktop-theme apply my-theme
~/.local/bin/desktop-theme wallpapers my-theme
~/.local/bin/desktop-theme apply my-theme --wallpaper wallpapers/example.jpg
~/.local/bin/desktop-theme choose
```

Applying a theme updates Quickshell, Hyprland borders/background, Dunst, Wofi,
Foot and Ghostty. Quickshell watches the palette and updates immediately; Hyprland and Dunst reload.
Open Foot windows are recolored automatically through terminal color sequences;
Ghostty reloads its configuration automatically. New windows use the saved palette.
Fonts and font sizes are preserved. Tokyo Night, Nord, and Ethereal are included.
GTK applications retain their existing system widget theme.

Generated outputs include `quickshell/mint/palette.json` and `hypr/theme.lua`.
Edit the source theme JSON rather than these generated files.
Previous generated files are backed up under
`~/.local/state/desktop-theme/backups/`; selected appearance is saved in
`~/.local/state/desktop-theme/current.json`.

## Mouse speed

The pointer uses flat acceleration and sensitivity `-0.15`. Set any value from -1 to 1:

```sh
~/.local/bin/mouse-speed -0.35
~/.local/bin/mouse-speed 0
```

Changes persist in `~/.config/hypr/hyprland.lua` and reload immediately in Hyprland.

## LazyVim

LazyVim follows the desktop palette, including editor backgrounds, syntax, popups,
status line, and terminal colors. The installed Tokyo Night integration supplies
plugin highlight groups; its colors come from the selected desktop theme, including Nord
and custom palettes. Theme changes update open editors automatically.
Restart editors that were open before installing this integration once.
The integration lives in `~/.config/nvim/lua/config/desktop_theme.lua` and
`~/.config/nvim/lua/plugins/desktop-theme.lua`.

## Authentication dialog

The standalone `mint-auth` Quickshell config provides the Polkit password prompt.
It watches the same desktop palette, so theme switches apply immediately.
Hyprland starts it automatically. The KDE agent remains installed as a fallback.

## Terminal utilities

Cava, btop, and Herdr follow the selected desktop palette automatically.
Running Cava and btop reload their colors; the active local Herdr server reloads
its configuration without stopping sessions. Other application settings are preserved.
Herdr must be installed separately; the installer includes Cava and btop.
