# ---------------------------------------------------------
# zinit
# ---------------------------------------------------------

declare -A ZINIT
ZINIT[HOME_DIR]="$XDG_DATA_HOME/zinit"
ZINIT[ZCOMPDUMP_PATH]="$XDG_STATE_HOME/zcompdump"
source "${ZINIT[HOME_DIR]}/bin/zinit.zsh"

# ---------------------------------------------------------
# history
# 既定では HISTFILE 未設定・SAVEHIST=0 のため履歴が永続化されず、
# 新しいターミナルで Ctrl+R(zeno-history-selection)の履歴が消える。
# 履歴をファイルへ保存し、複数ターミナル間で共有・重複排除する。
# ---------------------------------------------------------

export HISTFILE="$XDG_STATE_HOME/zsh/history"
export HISTSIZE=100000
export SAVEHIST=100000

# HISTFILE の保存先ディレクトリが無いと保存に失敗するため用意する
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"

setopt SHARE_HISTORY        # 並行セッション間で履歴を即時共有し、重複の蓄積を防ぐ
setopt EXTENDED_HISTORY     # タイムスタンプ付きで保存する
setopt HIST_IGNORE_ALL_DUPS # 重複コマンドは古い方を消して最新のみ残す
setopt HIST_SAVE_NO_DUPS    # 履歴ファイルへ書き出す際に重複を排除する
setopt HIST_FIND_NO_DUPS    # 履歴検索時に重複を表示しない
setopt HIST_IGNORE_SPACE    # 先頭が空白のコマンドは履歴に残さない
setopt HIST_REDUCE_BLANKS   # 余分な空白を詰めて保存する

# ---------------------------------------------------------
# path
# ---------------------------------------------------------

# Claude Code
export PATH="$HOME/.local/bin:$PATH"

# mise 管理ツール(fzf 等)を activate 前でも解決できるよう shims を先頭に追加
export PATH="$XDG_DATA_HOME/mise/shims:$PATH"

# ---------------------------------------------------------
# zinit plugins
# ---------------------------------------------------------

zinit lucid blockf light-mode for \
  atload'async_init' mafredri/zsh-async \
  zsh-users/zsh-completions

# ---------------------------------------------------------
# fzf
# ---------------------------------------------------------
[ -f "${XDG_CONFIG_HOME:-$HOME/.config}"/fzf/fzf.zsh ] && source "${XDG_CONFIG_HOME:-$HOME/.config}"/fzf/fzf.zsh

# ---------------------------------------------------------
# zsh fuzzy completion and utility plugin with Deno.
# yuki-yano/zeno.zsh(https://github.com/yuki-yano/zeno.zsh#user-configuration-file-example)
# ---------------------------------------------------------

__zeno_atload() {
  bindkey ' ' zeno-auto-snippet
  bindkey '^m' zeno-auto-snippet-and-accept-line
  bindkey '^i' zeno-completion
  bindkey '^r' zeno-history-selection
  # bindkey '^x' zeno-insert-snippet
  bindkey '^g' zeno-ghq-cd
}

export ZENO_HOME="$XDG_CONFIG_HOME/zeno"
zinit lucid light-mode for \
  atload'__zeno_atload' \
  @'yuki-yano/zeno.zsh'

# zeno サーバを事前起動し、初回操作時の deno 前景フォールバック(端末描画破壊)を回避する。
# サーバ未起動だと Space(auto-snippet)/Tab/Ctrl-R が deno を前景実行して初回だけ表示が壊れる。
(( $+functions[zeno-start-server] )) && zeno-start-server

export FZF_DEFAULT_OPTS='--reverse'

# ---------------------------------------------------------
# starship
# ---------------------------------------------------------

export STARSHIP_CONFIG="${XDG_CONFIG_HOME}"/starship/starship.toml
zinit ice as"command" from"gh-r" atload'eval "$(starship init zsh)"'
zinit light starship/starship

# ---------------------------------------------------------
# theme(lsd)
# ---------------------------------------------------------

alias ls='lsd'
alias l='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias lt='ls --tree'

zinit ice as"command" from"gh-r" pick"lsd*/lsd"
zinit light lsd-rs/lsd

# ---------------------------------------------------------
# key binds
# ---------------------------------------------------------

# bash base key bind
bindkey \^U backward-kill-line

# zsh-shift-select https://stackoverflow.com/a/30899296
r-delregion() {
  if ((REGION_ACTIVE)) then
     zle kill-region
  else
    local widget_name=$1
    shift
    zle $widget_name -- $@
  fi
}
r-deselect() {
  ((REGION_ACTIVE = 0))
  local widget_name=$1
  shift
  zle $widget_name -- $@
}
r-select() {
  ((REGION_ACTIVE)) || zle set-mark-command
  local widget_name=$1
  shift
  zle $widget_name -- $@
}
for key     kcap   seq        mode   widget (
    sleft   kLFT   $'\e[1;2D' select   backward-char
    sright  kRIT   $'\e[1;2C' select   forward-char
    sup     kri    $'\e[1;2A' select   up-line-or-history
    sdown   kind   $'\e[1;2B' select   down-line-or-history
    send    kEND   $'\E[1;2F' select   end-of-line
    send2   x      $'\E[4;2~' select   end-of-line
    shome   kHOM   $'\E[1;2H' select   beginning-of-line
    shome2  x      $'\E[1;2~' select   beginning-of-line
    left    kcub1  $'\EOD'    deselect backward-char
    right   kcuf1  $'\EOC'    deselect forward-char
    end     kend   $'\EOF'    deselect end-of-line
    end2    x      $'\E4~'    deselect end-of-line
    home    khome  $'\EOH'    deselect beginning-of-line
    home2   x      $'\E1~'    deselect beginning-of-line
    csleft  x      $'\E[1;6D' select   backward-word
    csright x      $'\E[1;6C' select   forward-word
    csend   x      $'\E[1;6F' select   end-of-line
    cshome  x      $'\E[1;6H' select   beginning-of-line
    cleft   x      $'\E[1;5D' deselect backward-word
    cright  x      $'\E[1;5C' deselect forward-word
    del     kdch1   $'\E[3~'  delregion delete-char
    bs      x       $'^?'     delregion backward-delete-char
  ) {
  eval "key-$key() {
    r-$mode $widget \$@
  }"
  zle -N key-$key
  bindkey ${terminfo[$kcap]-$seq} key-$key
}
# Fix zsh-autosuggestions https://stackoverflow.com/a/30899296
export ZSH_AUTOSUGGEST_ACCEPT_WIDGETS=(
  key-right
)
# ctrl+x,c,v https://unix.stackexchange.com/a/634916/424080
function zle-clipboard-cut {
  if ((REGION_ACTIVE)); then
    zle copy-region-as-kill
    print -rn -- $CUTBUFFER | clip.exe
    zle kill-region
  fi
}
zle -N zle-clipboard-cut
function zle-clipboard-copy {
  if ((REGION_ACTIVE)); then
    zle copy-region-as-kill
    REGION_ACTIVE=0
    print -rn -- $CUTBUFFER | clip.exe
  else
    zle send-break
  fi
}
zle -N zle-clipboard-copy
function zle-clipboard-paste {
  if ((REGION_ACTIVE)); then
    zle kill-region
  fi
  LBUFFER+="$(cat clip.exe)"
}
zle -N zle-clipboard-paste
function zle-pre-cmd {
  stty intr "^@"
}
precmd_functions=("zle-pre-cmd" ${precmd_functions[@]})
function zle-pre-exec {
  stty intr "^C"
}
preexec_functions=("zle-pre-exec" ${preexec_functions[@]})
for key     kcap    seq           widget              arg (
    cx      _       $'^X'         zle-clipboard-cut   _
    cc      _       $'^C'         zle-clipboard-copy  _
    cv      _       $'^V'         zle-clipboard-paste _
) {
  if [ "${arg}" = "_" ]; then
    eval "key-$key() {
      zle $widget
    }"
  else
    eval "key-$key() {
      zle-$widget $arg \$@
    }"
  fi
  zle -N key-$key
  bindkey ${terminfo[$kcap]-$seq} key-$key
}
# ctrl+a https://stackoverflow.com/a/68987551/13658418
function widget::select-all() {
  local buflen=$(echo -n "$BUFFER" | wc -m | bc)
  CURSOR=$buflen  
  zle set-mark-command
  while [[ $CURSOR > 0 ]]; do
    zle beginning-of-line
  done
}
zle -N widget::select-all
zle_highlight=('paste:none')

# ---------------------------------------------------------
# mise
# ---------------------------------------------------------
eval "$(mise activate zsh)"

# ---------------------------------------------------------
# 表示に関わる ZLE プラグインは初回プロンプト描画前に同期ロードする。
# turbo(wait) で初回プロンプト後にロードすると、ロード毎に zle reset-prompt が
# 走り、実端末(VS Code / Windows Terminal 等)で初回プロンプトが空欄になる問題を防ぐ。
# 先に定義した key-* ウィジェット / ZSH_AUTOSUGGEST_ACCEPT_WIDGETS を wrap するため、
# キーバインド定義より後(ここ)でロードする必要がある。
# fast-syntax-highlighting は最後にロードする。
# ---------------------------------------------------------
zinit light-mode for \
  zsh-users/zsh-autosuggestions \
  zdharma-continuum/fast-syntax-highlighting


# # bun completions
# [ -s "/home/nishitani/.local/share/bun/_bun" ] && source "/home/nishitani/.local/share/bun/_bun"
