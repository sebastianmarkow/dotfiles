PWD:=$(shell pwd)

# Recipes find Homebrew even before the shell profile knows about it (fresh Mac).
export PATH:=/opt/homebrew/bin:/opt/homebrew/sbin:$(PATH)

XDG_CONFIG_HOME?=$(HOME)/.config
XDG_DATA_HOME?=$(HOME)/.local/share

FILES=\
	claude		\
	gitconfig	\
	gitignore	\
	gitmessage	\
	hammerspoon	\
	hushlogin	\
	mackup		\
	mackup.cfg	\
	rgignore	\
	ripgreprc	\
	starship.toml	\
	tmux.conf	\
	wgetrc

MAKEDIRS=\
	$(XDG_CONFIG_HOME)		\
	$(XDG_DATA_HOME)/nvim/backup	\
	$(XDG_DATA_HOME)/nvim/undo

CONFIGS=\
	atuin		\
	bat		\
	btop		\
	direnv		\
	fish		\
	ghostty		\
	harlequin	\
	k9s		\
	lazydocker	\
	lazygit		\
	navi		\
	nvim		\
	opencode	\
	posting		\
	wtf		\
	yazi		\
	zk

.DEFAULT_GOAL:=help
.PHONY: help
help:
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "%-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

dotfiles: $(MAKEDIRS) $(FILES) $(CONFIGS) ## symlink dotfiles (existing files are moved to *.bak.<time>)

.PHONY: check
check: ## lint and validate configs, test `make dotfiles` in a sandbox HOME
	@FILES="$(FILES)" CONFIGS="$(CONFIGS)" bash scripts/check.sh

.PHONY: doctor
doctor: ## report link state and Brewfile drift on this machine (read-only)
	@FILES="$(FILES)" CONFIGS="$(CONFIGS)" XDG_CONFIG_HOME="$(XDG_CONFIG_HOME)" bash scripts/doctor.sh

# link SOURCE,TARGET: replace an existing link, move a real file or directory aside
define link
	@if [ -L "$(2)" ]; then rm -f "$(2)"; \
	elif [ -e "$(2)" ]; then b="$(2).bak.$$(date +%Y%m%d-%H%M%S)"; mv "$(2)" "$$b" && echo "Backed up $(2) → $$b"; fi
	@ln -s "$(1)" "$(2)"
endef

.PHONY: $(FILES)
$(FILES):
	$(info Symlink $@ → $(HOME)/.$@)
	$(call link,$(PWD)/$@,$(HOME)/.$@)

.PHONY: $(MAKEDIRS)
$(MAKEDIRS):
	$(info Make directory $@)
	@mkdir -p $@

.PHONY: $(CONFIGS)
$(CONFIGS):
	$(info Symlink $@ → $(XDG_CONFIG_HOME)/$@)
	$(call link,$(PWD)/$@,$(XDG_CONFIG_HOME)/$@)

.PHONY: bw
bw: ## configure the Bitwarden CLI (bw) for Vaultwarden; server URL from env BW_SERVER_URL
	@if [ -z "$$BW_SERVER_URL" ]; then echo "BW_SERVER_URL not set (e.g. https://vault.example.com)"; exit 1; fi
	@if [ "$$(bw status | jq -r .status)" != unauthenticated ]; then \
		echo "bw is logged in; server: $$(bw status | jq -r .serverUrl) (bw logout first to change it)"; \
	else bw config server "$$BW_SERVER_URL" && echo "next: bw login, then bw-unlock (fish)"; fi

# brew bundle installs what a group's Brewfile lists and leaves the rest
# alone; `upgrade` (fish) does the upgrading.
BUNDLE=brew bundle install --no-upgrade --file=install/$@.Brewfile

.PHONY: brew
brew: ## install Homebrew
	@bash ./install/brew.sh

.PHONY: base
base: minimal util devops ## install base setup

.PHONY: minimal
minimal: brew dotfiles python ## install minimal setup
	@$(BUNDLE)

.PHONY: util
util: brew ## install utilities
	@$(BUNDLE)

.PHONY: qmk
qmk: brew python ## install the QMK CLI, toolchains and flash tools (upstream installer); then run `qmk setup`
	@$(BUNDLE)
	@curl -fsSL https://install.qmk.fm | SKIP_PACKAGE_MANAGER=1 SKIP_UV=1 sh

.PHONY: python
python: brew ## install uv (Python versions, tools)
	@$(BUNDLE)

.PHONY: go
go: brew ## install Go toolchain
	@$(BUNDLE)

.PHONY: rust
rust: brew ## install Rust toolchain
	@$(BUNDLE)

.PHONY: devops
devops: brew ## install devops toolchain
	@$(BUNDLE)

.PHONY: data
data: brew python ## install data science apps (uv tools)
	@$(BUNDLE)
