### XDG ###
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

### zsh ###
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

### mise ###
# Windows 側 mise の設定(%USERPROFILE%\.config\mise\config.toml 等)を WSL 側で読まない。
# VS Code Server は /mnt/c/Users/... 配下で起動するため、未 trust の Windows 側設定を拾うと
# shim がエラーになり、zeno がソケットを無効化して Space 入力で行が消える問題が起きる。
# config.toml の settings では設定探索時に効かず、単一ファイル指定でも無視されないため、
# 環境変数でディレクトリを指定する
export MISE_IGNORED_CONFIG_PATHS="/mnt/c/Users"
