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
	kitty		\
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

.PHONY: brew
brew: ## install Homebrew
	@sh ./install/brew.sh

.PHONY: base
base: minimal util devops ## install base setup

.PHONY: minimal
minimal: brew dotfiles python ## install minimal setup
	@sh ./install/minimal.sh

.PHONY: util
util: brew ## install utilities
	@sh ./install/util.sh

.PHONY: qmk
qmk: brew ## install qmk dev chain
	@sh ./install/qmk.sh

.PHONY: python
python: brew ## install Python3 toolchain
	@sh ./install/python.sh

.PHONY: go
go: brew ## install Go toolchain
	@sh ./install/go.sh

.PHONY: rust
rust: brew ## install Rust toolchain
	@sh ./install/rust.sh

.PHONY: devops
devops: brew ## install devops toolchain
	@sh ./install/devops.sh

.PHONY: data
data: brew python ## install data science toolchain
	@sh ./install/data.sh
