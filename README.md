dotfiles
========

A heavily opinionated set of dotfiles for macOS/darwin on Apple Silicon.

Includes configs for: fish, neovim, ghostty, tmux, lazygit, yazi, starship, opencode, and more.

Requirements
------------

* `make`
* `bash`
* `git`

Homebrew is installed by `make brew` (any install target runs it first).

Usage
-----

~~~
$ git clone https://github.com/sebastianmarkow/dotfiles.git
$ cd dotfiles
$ make help
~~~

`make dotfiles` links each config into `$HOME` or `$XDG_CONFIG_HOME`. An existing link is replaced; an existing file or directory is moved to `<path>.bak.<time>` first.

Install Targets
---------------

Package lists live in `install/<target>.Brewfile` and are installed with `brew bundle install --no-upgrade`; `upgrade` in fish upgrades everything.

| Target     | Description                                                     |
|------------|-----------------------------------------------------------------|
| `dotfiles` | Symlink all dotfiles                                            |
| `brew`     | Install Homebrew                                                |
| `base`     | `minimal` + `util` + `devops`                                   |
| `minimal`  | Homebrew + dotfiles + Python + shell, editor and terminal tools |
| `util`     | Utilities and desktop apps                                      |
| `python`   | uv (Python versions, tools, project environments)               |
| `go`       | Go toolchain and tools                                          |
| `rust`     | Rust toolchain and cargo tools                                  |
| `devops`   | Kubernetes, containers and IaC tools                            |
| `data`     | Data science apps as uv tools                                   |
| `qmk`      | QMK keyboard firmware CLI (upstream installer)                  |
| `bw`       | Configure the Bitwarden CLI for Vaultwarden (then `bw login`, `bw-unlock` in fish) |

Checks
------

| Target   | Description                                                                 |
|----------|-----------------------------------------------------------------------------|
| `check`  | Lint shell and fish files, load the tmux, Ghostty and nvim configs, parse JSON/TOML/Brewfiles, test `make dotfiles` in a sandbox `$HOME`; tools that are not installed are skipped |
| `doctor` | Report link state and how installed Homebrew packages drift from the Brewfiles; changes nothing |

CI runs `make check` on macOS for every push to `main` and every pull request.
