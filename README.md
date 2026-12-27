# tmx-ui

precision workstation overhaul & developer toolkit for termux. built to transform the monotonous default terminal into a clean, responsive engineering environment without sacrificing startup speed.

## features

- **zero-bloat telemetry:** compact box-drawn system header via `fastfetch` displaying core hardware, kernel, memory, and storage metrics.
- **intelligent shell:** powered by `zsh` and `starship` with real-time syntax highlighting, command autosuggestions, git status indicators, and command execution duration timers.
- **interactive `/` command palette:** press `/` on an empty prompt to open a navigable pop-up menu of built-in developer utilities (controlled via arrow keys and enter).
- **17+ built-in developer tools:** smart gradle runner (`gbuild`), auto ndk detector (`ndk-env`), multi-language project scaffolder (`proj-init`), one-step git workflow (`gitpush`, `gitundo`, `git-sync`), apk inspector, local http server, and more.
- **workstation color profiles:** includes *obsidian pro* (amoled matte black + crimson) and *vesper carbon* (deep charcoal + warm amber & mint).
- **developer extra-keys:** pre-configured 2-row shortcut bar (`ESC`, `TAB`, `CTRL`, `ALT`, arrow keys, `HOME/END`) with full black ui.
- **safe backup & restore:** automatically backs up your original configs before applying changes, with a built-in restore option.

## quick install

run this single command inside termux:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/sennamyb/tmx-ui/main/install.sh)
```

or clone locally:

```bash
git clone https://github.com/sennamyb/tmx-ui.git
cd tmx-ui
bash install.sh
```

## built-in developer commands

press **`/`** on an empty prompt to launch the interactive palette, or type **`tmx-help`** anytime:

| command | description |
| :--- | :--- |
| `gbuild [task]` | find and run `./gradlew` from any subdirectory |
| `ndk-env` | auto-detect local android ndk and export clang/cmake path |
| `apk-info <file.apk>` | inspect apk package name, sdk versions, and native libs |
| `proj-init <lang> [name]` | scaffold a git-ready `cpp`, `py`, `node`, or `sh` project |
| `cmake-build` | configure and compile a cmake project using all cpu cores |
| `gitpush "msg"` | stage, commit, and push changes in a single command |
| `gitundo` | soft-reset the last commit while keeping changes staged |
| `git-sync` | fetch and rebase current branch with remote cleanly |
| `git-clean-branches` | prune local git branches already merged into main |
| `env-check` | audit installed developer compilers and build tools |
| `bench-cmd "<cmd>"` | measure exact command execution time in milliseconds |
| `json-fmt <file>` | validate and pretty-print json files |
| `ssh-gen [email]` | generate ed25519 ssh key and copy to android clipboard |
| `logcat-app <pkg>` | stream colorized adb logcat filtered by app package pid |
| `serve [port]` | start an instant local wi-fi http file server |
| `killport <port>` | force-stop any process occupying a local port |
| `extract / verify` | unpack archives (`tar.xz`, `zip`, `7z`) or verify sha256 |

## project structure

```text
tmx-ui/
├── install.sh              # interactive installer & restore utility
├── README.md               # documentation
├── config/
│   ├── fastfetch/          # zero-logo telemetry header config
│   ├── starship.toml       # developer prompt config
│   └── termux.properties   # extra-keys & black ui settings
├── shell/
│   ├── zshrc               # zsh config & plugin loader
│   ├── tools.zsh           # 17 built-in developer utilities
│   └── palette.zsh         # interactive '/' command palette
└── themes/                 # obsidian & vesper color profiles
```

## revert to default

run the installer again and select option **`[3] Restore Default`** to bring back your original termux setup.
