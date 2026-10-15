# Everything PowerShell (epwsh)

A collection of small PowerShell helpers for Windows workflows. The name comes from an older Everything SDK integration; current filesystem search uses [`fd`](https://github.com/sharkdp/fd).

The scripts are standalone and can be dot-sourced individually. `Microsoft.PowerShell_profile.ps1` loads the interactive helpers when used as your PowerShell profile.

## Scripts

| Script | Commands / purpose | Requirements |
|---|---|---|
| `Scripts/Opwsh.ps1` | `open` / `o` launches an app from the Start Menu; `open -Dir` opens its containing folder. `oget` scans/refreshes the in-memory app list; `oclear` clears it. | `fd` is needed for executable fallback search when no Start Menu match is found. |
| `Scripts/EPwsh.ps1` | `es` searches for files and directories. | `fd` on `PATH`. |
| `Scripts/EnvPwsh.ps1` | `envs` lists, reads, and updates Process, User, or Machine environment variables. | Machine-scope changes may require elevation. |
| `Scripts/ImgPwsh.ps1` | `imageto` batch-converts images in a directory. | ImageMagick (`magick`) enables advanced formats; without it, the .NET fallback supports JPEG, PNG, GIF, BMP, and TIFF. |
| `Scripts/CdxPwsh.ps1` | `cdx` changes location to the topmost File Explorer folder; `-PassThru` also returns the path. | Windows desktop / Explorer. |
| `Scripts/PlayPwsh.ps1` | `play` interactively finds and plays music; supports query, `-Recursive`, `-Shuffle`, `-All`, and `-Loop`. | `ffplay` (from FFmpeg) and `fzf`. |
| `Scripts/RePwsh.ps1` | `rep` renames files or directories to snake, screaming, camel, title, kebab, Pascal, or normal case. | None. Review the current directory before renaming. |
| `Scripts/CachePwsh.ps1` | Creates and maintains a workspace file index; supports `-Init`, `-List`, `-Verify`, and indexed file moves. | None. Supports `-WhatIf`. |
| `Scripts/RecurseUnpack.ps1` | Recursively extracts ZIP, RAR, and 7z archives into sibling folders, including archives discovered in extracted folders. | 7-Zip at `C:\Program Files\7-Zip\7z.exe`. |
| `Scripts/InitPwsh.ps1` | `Init -Blend` creates a new Blender scene in the current directory. | `blender` on `PATH`. |
| `Scripts/WinApiOverride.ps1` | `context-override` and `undo-context-override` toggle the classic Windows context-menu override. | Windows registry access; affects the current user. |

## Installation

Clone the repository, then use the included profile or dot-source the scripts you need:

```pwsh
git clone https://github.com/MozzarellaARC/everything-powershell.git "$HOME/Documents/PowerShell"
```

To use the included profile, make it your active PowerShell profile or merge its contents into the profile returned by `$PROFILE`. Open a new PowerShell session, or reload the profile with:

```pwsh
. $PROFILE
```

The profile loads the interactive commands from `Scripts`. Scripts that take parameters at the script level, such as `CachePwsh.ps1`, can also be run directly from the repository. To load one helper manually:

```pwsh
. .\Scripts\EPwsh.ps1
```

## Dependencies

Install only the tools needed for the helpers you use:

```pwsh
winget install sharkdp.fd
winget install ImageMagick.ImageMagick
winget install Gyan.FFmpeg.Shared
winget install junegunn.fzf
```

`fd` is required by `es` and by `open`'s executable-search fallback. ImageMagick is optional for image formats beyond the .NET fallback. Music playback needs both `ffplay` and `fzf`. Archive extraction expects 7-Zip at the path listed above; the script does not currently discover other installation paths.

## Usage

### Launch apps and search

```pwsh
open chrome
open vsc                 # Visual Studio Code shortcut
open -Dir firefox
oget                      # Scan Start Menu shortcuts
oclear                    # Clear the in-memory app list

es build
es -Ext ps1 -Ext psd1 profile
es -Files readme
es -Dirs src
es -Path C:\Projects -Path D:\Work build
es -Limit 50 foo
```

`es` prints numbered results and does not open them. `open` prompts for a selection when multiple apps match. Its executable fallback searches common Windows application directories and uses `fd`.

### Environment variables

```pwsh
envs                         # List variables by scope
envs User                    # List User-scope variables
envs Path User               # Read User PATH
envs TOOLS_HOME User C:\Tools -Set -Refresh
envs Path User C:\ExtraBin -Append -Refresh
envs MY_TEMP Process 123
```

Options include `-New`, `-Append`, `-Set`, `-Refresh`, `-Clean`, and `-Merge`. `-Set` creates or updates a variable and adds its `%NAME%` reference to PATH. `-Refresh` updates the current process after persistent-scope changes. Use care with Machine scope; it changes system-wide settings.

### Convert images

```pwsh
imageto webp
imageto png -Recurse
imageto jpeg . -Force
```

Existing outputs are preserved by default; without `-Force`, the command uses a numbered filename instead. `-Path` selects a starting directory.

### Music playback

```pwsh
play
play "favorite song"
play -MusicFolder D:\Music -Recursive -Shuffle
play -All
```

`-All` plays all matching files sequentially. `-Loop` loops a selected track and cannot be combined with `-All`.

### Rename files or folders

```pwsh
rep snake
rep kebab
rep pascal
rep snake -Dir
rep -Help
```

By default, `rep` renames files in the current directory; `-Dir` targets directories. Check the names before running it because the operation applies to matching entries in the current directory.

### Workspace file index

Run the script directly to initialize, list, or verify the default `.workspace-index.json` for the script's directory:

```pwsh
.\Scripts\CachePwsh.ps1 -Init
.\Scripts\CachePwsh.ps1 -List
.\Scripts\CachePwsh.ps1 -Verify
.\Scripts\CachePwsh.ps1 -Source .\notes.txt -Destination .\archive\notes.txt -UpdateIndex -WhatIf
```

Remove `-WhatIf` to perform a move. `-WorkspaceRoot` and `-IndexFile` can select another workspace and index. The index tracks paths; `-Verify` checks whether indexed files still exist.

### Other Windows helpers

```pwsh
cdx -PassThru
Init -Blend -FileName MyProject
context-override
undo-context-override
```

`context-override` changes a per-user Explorer registry key. `undo-context-override` removes it. `RecurseUnpack.ps1` defines `Expand-ArchiveRecursive`, which extracts archives under the current directory (or `-Path`); inspect the target files before running it.

## License

See [LICENSE](LICENSE).
