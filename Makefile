PWD:=$(shell pwd)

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
	tmux		\
	wtf		\
	yazi		\
	zk

.DEFAULT_GOAL: help
.PHONY: help
help:
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "%-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

dotfiles: $(MAKEDIRS) $(FILES) $(DIRS) $(CONFIGS) ## symlink dotfiles

base: minimal util devops ## install base setup


.PHONY: $(FILES)
$(FILES):
	$(info Symlink $@ → $(HOME)/.$@)
	@rm -rf $(HOME)/.$@
	@ln -s $(PWD)/$@ $(HOME)/.$@

.PHONY: $(MAKEDIRS)
$(MAKEDIRS):
	$(info Make directory $@)
	@mkdir -p $@

.PHONY: $(CONFIGS)
$(CONFIGS):
	$(info Symlink $@ → $(XDG_CONFIG_HOME)/$@)
	@rm -rf $(XDG_CONFIG_HOME)/$@
	@ln -s $(PWD)/$@ $(XDG_CONFIG_HOME)/$@

.PHONY: rbw
rbw: ## configure rbw (Vaultwarden CLI); server URL from env RBW_BASE_URL
	@rbw config set email sebastian@markow.io
	@rbw config set pinentry pinentry-mac
	@if [ -n "$$RBW_BASE_URL" ]; then rbw config set base_url "$$RBW_BASE_URL"; \
	else echo "RBW_BASE_URL not set; base_url left unchanged"; fi

.PHONY: brew
brew: ## install Homebrew
	@sh ./install/brew.sh

.PHONY: base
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
