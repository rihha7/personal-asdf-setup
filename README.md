# personal-asdf-setup

Script to install and update asdf plugins to latest release.

## Requirements
- **`asdf`** (plugin version manager)
    - compatible with `asdf` v0.16.0+ *and* pre-0.16.0
- **`apt`** (Ubuntu package manager)
    - may need to update code for your distro's package manager
- **`python`** and **`pip`**
    - `pip` is usually included with `python` by default. To check, run `python -m pip -V`.
- **GNU coreutils**
    - macOS & Windows users may need to install separately

## Usage
1. Add the plugins you wish to update/install to `PACKAGES` in `setup-asdf.sh`.

> Note: **Erlang** must appear in `PACKAGES` *before* **Elixir**.

2. To run the script: **`./setup-asdf.sh`** or **`bash setup-asdf.sh`**

3. If installing a **`java`** release, restart shell or reload your shell config using **`source ~/.zshrc`** (zsh users) / **`source ~/.bashrc`** (bash).

## Supported Plugins
> Note: for **`java`**, only **`openjdk-<version>`** releases are installed/ updated.

Plugins are supported when plugin name is **IDENTICAL** to name required for `command -v <plugin>`.

For example:
- **`python`**: &nbsp;`asdf plugin add python`, `command -v python` ✅
- **`erlang`**: &nbsp;`asdf plugin add erlang`, `command -v erl` ❌

Exceptions supported:
- **`erlang`**: `erl`, **`golang`**: `go`, **`rust`**: `rustc`

## Notes
- Installs `pynvim`.
- Skips confirmation prompt when upgrading `apt` packages and installing `pynvim`.
