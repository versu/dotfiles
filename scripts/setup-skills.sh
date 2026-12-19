#!/bin/bash
set -eu

source "$(dirname "$0")/common.sh"
set +x

# ------------------------------------------------------------------------------------------------------------------
# どのプロジェクトでも使うスキルを、versu/skills からユーザー単位（~/.claude/skills）に入れる
# ※補足
# - ~/.claude のシンボリックリンクが必要なため、setup-claude-code.sh の最後から呼ぶ（単独でも実行できる）
# - 増やすときは SKILLS に足して、このスクリプトを実行する
#   外したスキルは自動では消えないため、~/.claude/skills から手で削除する
# ------------------------------------------------------------------------------------------------------------------
REPOSITORY="versu/skills"
SKILLS=(
  google-workspace
  notion
  secret-get
)

# versu/skills はプライベートリポジトリのため、GitHub へのログインが必要
if ! mise exec -- gh auth status --active --hostname github.com &>/dev/null; then
  echo_info "GitHub にログインします（$REPOSITORY を読めるアカウントを使ってください）"
  mise exec -- gh auth login --hostname github.com
fi

failed=()
for skill in "${SKILLS[@]}"; do
  # --force: 導入済みのスキルも最新版で上書きするため
  if output="$(mise exec -- gh skill install "$REPOSITORY" "$skill" --agent claude-code --scope user --force 2>&1)"; then
    echo_success "スキルを入れました: $skill"
  else
    failed+=("$skill")
    echo_error "スキルを入れられませんでした: $skill"
    echo "$output" >&2
  fi
done

if [ "${#failed[@]}" -gt 0 ]; then
  echo_error "入れられなかったスキルがあります: ${failed[*]}"
  exit 1
fi

echo_info "secret-get は、PC ごとに1回だけ準備が必要です: node ~/.claude/skills/secret-get/scripts/setup.mjs"
