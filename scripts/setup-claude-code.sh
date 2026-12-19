#!/bin/bash
set -eu

source "$(dirname "$0")/common.sh"

# Claude Codeのインストール
echo_info "Claude Codeのインストール確認"
if ! type claude &>/dev/null; then
  echo_info "Claude Codeをインストールします..."
  curl -fsSL https://claude.ai/install.sh | bash
  echo_success "Claude Codeのインストールが完了しました"
else
  echo_skip "Claude Codeは既にインストールされています（スキップ）"
fi

# ------------------------------------------------------------------------------------------------------------------
# 各種設定ファイルへのシンボリックリンクの作成
# ※補足
# シンボリックリンクの作成は claude コマンド実行前に行う必要がある
# claude コマンドを実行すると ~/.claude ディレクトリが自動で作成される
# この状態でシンボリックリンクを作成すると、パーミッションの関係で ~/.claude ではなく ~/.claude/claude にリンクが作成されてしまうため
# ------------------------------------------------------------------------------------------------------------------
echo_info "シンボリックリンクの作成"
# -n: 再実行時に既存のリンク先ディレクトリ内へリンクを作らず、リンク自体を置き換えるため
ln -sfvn "$REPO_DIR/config/claude" "$HOME/.claude"

# ------------------------------------------------------------------------------------------------------------------
# Executor（Hosted）の MCP 登録
# ※補足
# Notion（個人用・仕事用ワークスペース）などの外部サービスは Executor 側のアプリとして接続し、
# Claude Code には Executor だけを登録する。サービスの認証情報は Executor 側で保持される
# Executor 側の設定（https://app.executor.sh）:
#   - notion-private: https://mcp.notion.com/mcp をアカウント「Personal」（private ワークスペース）で接続
#   - notion-work   : https://mcp.notion.com/mcp をアカウント「Work」（work ワークスペース）で接続
# ------------------------------------------------------------------------------------------------------------------
EXECUTOR_SERVER_NAME="executor"
EXECUTOR_MCP_URL="https://mcp.executor.sh/mcp"

echo_info "$EXECUTOR_SERVER_NAME の登録確認"
if claude mcp get "$EXECUTOR_SERVER_NAME" &>/dev/null; then
  echo_skip "$EXECUTOR_SERVER_NAME は既に登録されています（スキップ）"
else
  claude mcp add --transport http --scope user "$EXECUTOR_SERVER_NAME" "$EXECUTOR_MCP_URL"
  echo_success "$EXECUTOR_SERVER_NAME を登録しました"
fi

# Executor へのサインインは CLI から行えないため、手順を案内する
echo_info "Executor に未サインインの場合は、Claude Code で /mcp → executor → Authenticate を実行してください"

# ユーザー単位のスキルの導入
/bin/bash "$CUR_DIR/setup-skills.sh"

echo_success "セットアップが完了しました！"
