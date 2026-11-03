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
# Notion MCP（複数ワークスペース）の登録
# ※補足
# 同じ URL のリモート MCP は Claude Code に重複登録できないため、mcp-remote 経由の stdio サーバーとして登録する
# 認証情報は MCP_REMOTE_CONFIG_DIR でワークスペースごとに保存先を分け、混ざらないようにしている
# トークンを含むため ~/.mcp-auth は dotfiles 管理外とする
# ------------------------------------------------------------------------------------------------------------------
NOTION_MCP_URL="https://mcp.notion.com/mcp"
for workspace in private work; do
  server_name="notion-$workspace"
  auth_dir="$HOME/.mcp-auth/$server_name"

  echo_info "$server_name の登録確認"
  if claude mcp get "$server_name" &>/dev/null; then
    echo_skip "$server_name は既に登録されています（スキップ）"
  else
    claude mcp add --scope user "$server_name" \
      -e MCP_REMOTE_CONFIG_DIR="$auth_dir" \
      -- npx -y mcp-remote "$NOTION_MCP_URL"
    echo_success "$server_name を登録しました"
  fi

  echo_info "$server_name の認証確認"
  if compgen -G "$auth_dir/*/*_tokens.json" >/dev/null; then
    echo_skip "$server_name は既に認証されています（スキップ）"
  else
    # WSL ではブラウザが自動で開かないことがあるため、表示される URL を手動で開く前提で案内する
    echo_info "ブラウザで認証してください。Notion の許可画面では「$workspace」ワークスペースを選択してください"
    echo_info "ブラウザが開かない場合は、下に表示される URL を開いてください"
    MCP_REMOTE_CONFIG_DIR="$auth_dir" npx -y -p mcp-remote mcp-remote-client "$NOTION_MCP_URL"
    echo_success "$server_name の認証が完了しました"
  fi
done

echo_success "セットアップが完了しました！"
