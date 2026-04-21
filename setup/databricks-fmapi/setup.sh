#!/bin/bash
set -euo pipefail

# Databricks FMAPI - Claude Code & Codex CLI 설정 스크립트
#
# - Claude Code: Databricks UI에서 복사한 JSON을 .claude/settings.local.json에 저장
# - Codex CLI  : AI Gateway + Databricks OAuth (CODEX_HOME=~/.codex-databricks)

PROJECT_ROOT="$PWD"
PROJECT_CLAUDE_DIR="${PROJECT_ROOT}/.claude"
CLAUDE_SETTINGS_FILE="${PROJECT_CLAUDE_DIR}/settings.local.json"
CODEX_CONFIG_DIR="${HOME}/.codex-databricks"
CODEX_CONFIG_FILE="${CODEX_CONFIG_DIR}/config.toml"

echo "============================================"
echo "  Databricks FMAPI 코딩 에이전트 설정"
echo "============================================"

# 의존성 확인
command -v jq &>/dev/null || { echo "Error: jq가 필요합니다. 'brew install jq' 실행 후 재시도하세요."; exit 1; }

# 프로젝트 루트에서 실행되고 있는지 확인
if [[ ! -d "${PROJECT_ROOT}/.git" && ! -f "${PROJECT_ROOT}/CLAUDE.md" ]]; then
  echo "Error: 프로젝트 루트에서 실행해야 합니다. (현재: ${PROJECT_ROOT})"
  echo "       예) ./setup/databricks-fmapi/setup.sh"
  exit 1
fi

# --- Claude Code 단계 ---

read -rp $'\nClaude Code를 설정하시겠습니까? (Y/n): ' CONFIGURE_CLAUDE
CONFIGURE_CLAUDE="${CONFIGURE_CLAUDE:-Y}"

if [[ "$CONFIGURE_CLAUDE" =~ ^[Yy]$ ]]; then
  echo ""
  echo "Databricks UI에서 복사한 Claude Code config JSON을 붙여넣고, 마지막 줄에서 Ctrl+D를 누르세요."
  echo "(형식 예시: { \"env\": { \"ANTHROPIC_MODEL\": \"...\", \"ANTHROPIC_BASE_URL\": \"...\", ... } })"
  echo ""
  CLAUDE_JSON=$(cat)

  if ! echo "$CLAUDE_JSON" | jq empty 2>/dev/null; then
    echo "Error: 유효한 JSON이 아닙니다."
    exit 1
  fi

  if ! echo "$CLAUDE_JSON" | jq -e '.env.ANTHROPIC_AUTH_TOKEN' >/dev/null 2>&1; then
    echo "경고: env.ANTHROPIC_AUTH_TOKEN이 보이지 않습니다. 그대로 진행합니다."
  fi

  mkdir -p "$PROJECT_CLAUDE_DIR"

  if [[ -f "$CLAUDE_SETTINGS_FILE" ]]; then
    BACKUP="${CLAUDE_SETTINGS_FILE}.backup.$(date +%Y%m%d%H%M%S)"
    cp "$CLAUDE_SETTINGS_FILE" "$BACKUP"
    echo "  -> 기존 settings.local.json 백업: ${BACKUP}"
    # 기존 파일과 붙여넣은 JSON을 재귀 머지
    MERGED=$(jq -s '.[0] * .[1]' "$CLAUDE_SETTINGS_FILE" <(echo "$CLAUDE_JSON"))
  else
    MERGED=$(echo "$CLAUDE_JSON" | jq '.')
  fi

  echo "$MERGED" > "$CLAUDE_SETTINGS_FILE"
  echo "  -> ${CLAUDE_SETTINGS_FILE} 저장 완료"
fi

# --- Codex CLI 단계 ---

read -rp $'\nCodex CLI를 설정하시겠습니까? (Y/n): ' CONFIGURE_CODEX
CONFIGURE_CODEX="${CONFIGURE_CODEX:-Y}"

if [[ "$CONFIGURE_CODEX" =~ ^[Yy]$ ]]; then
  # Codex CLI 설치 확인
  if ! command -v codex &>/dev/null; then
    echo "  -> Codex CLI가 설치되어 있지 않습니다."
    read -rp "  지금 설치하시겠습니까? (Y/n): " INSTALL_CODEX
    INSTALL_CODEX="${INSTALL_CODEX:-Y}"
    if [[ "$INSTALL_CODEX" =~ ^[Yy]$ ]]; then
      if ! command -v npm &>/dev/null; then
        echo "Error: npm이 필요합니다. Node.js 설치 후 재시도하세요."
        exit 1
      fi
      npm install -g @openai/codex@latest
    else
      echo "  -> 건너뜀. 'npm install -g @openai/codex@latest'로 직접 설치하세요."
    fi
  else
    echo "  -> Codex CLI 설치됨: $(codex --version 2>/dev/null || echo unknown)"
  fi

  # Databricks CLI 설치 확인
  if ! command -v databricks &>/dev/null; then
    echo "Error: Databricks CLI가 필요합니다. 'brew tap databricks/tap && brew install databricks' 후 재시도."
    exit 1
  fi

  read -rp "Databricks 워크스페이스 호스트 URL (예: https://<워크스페이스 아이디>.cloud.databricks.com): " DB_HOST
  if [[ -z "$DB_HOST" || "$DB_HOST" != https://* ]]; then
    echo "Error: https:// 로 시작하는 워크스페이스 호스트 URL이 필요합니다."
    exit 1
  fi
  DB_HOST="${DB_HOST%/}"

  read -rp "AI Gateway URL (예: https://<워크스페이스 아이디>.ai-gateway.cloud.databricks.com/codex/v1): " AI_GATEWAY_URL
  if [[ -z "$AI_GATEWAY_URL" || "$AI_GATEWAY_URL" != https://* ]]; then
    echo "Error: https:// 로 시작하는 AI Gateway URL 이 필요합니다."
    exit 1
  fi
  AI_GATEWAY_URL="${AI_GATEWAY_URL%/}"

  echo ""
  echo "브라우저로 OAuth 로그인을 시작합니다 (host=${DB_HOST})..."
  if ! databricks auth login --host "$DB_HOST"; then
    echo "Error: databricks auth login 실패"
    exit 1
  fi

  if databricks auth token --host "$DB_HOST" --output json 2>/dev/null | jq -e '.access_token' >/dev/null 2>&1; then
    echo "  -> OAuth 토큰 발급 OK"
  else
    echo "  -> 경고: OAuth 토큰 발급 실패. config는 생성하지만 codex 실행 전 다시 로그인 필요."
  fi

  mkdir -p "$CODEX_CONFIG_DIR"
  if [[ -f "$CODEX_CONFIG_FILE" ]]; then
    BACKUP="${CODEX_CONFIG_FILE}.backup.$(date +%Y%m%d%H%M%S)"
    cp "$CODEX_CONFIG_FILE" "$BACKUP"
    echo "  -> 기존 config.toml 백업: ${BACKUP}"
  fi

  cat > "$CODEX_CONFIG_FILE" <<EOF
# Databricks FMAPI - Codex CLI (AI Gateway + OAuth)
profile = "default"

[profiles.default]
model_provider = "Databricks"

[model_providers.Databricks]
name = "Databricks AI Gateway"
base_url = "${AI_GATEWAY_URL}"
wire_api = "responses"

[model_providers.Databricks.auth]
command = "sh"
args = ["-c", "databricks auth token --host ${DB_HOST} --output json | jq -r '.access_token'"]
timeout_ms = 5000
refresh_interval_ms = 1800000
EOF
  echo "  -> ${CODEX_CONFIG_FILE} 저장 완료"

  # Claude Code도 같이 설정했다면 CODEX_HOME을 env에 병합
  if [[ "$CONFIGURE_CLAUDE" =~ ^[Yy]$ ]] && [[ -f "$CLAUDE_SETTINGS_FILE" ]]; then
    TMP_FILE=$(mktemp)
    jq --arg codex_home "$CODEX_CONFIG_DIR" '.env = ((.env // {}) + {CODEX_HOME: $codex_home})' \
      "$CLAUDE_SETTINGS_FILE" > "$TMP_FILE"
    mv "$TMP_FILE" "$CLAUDE_SETTINGS_FILE"
    echo "  -> CODEX_HOME=${CODEX_CONFIG_DIR}을 .claude/settings.local.json env에 병합"
  fi
fi

# --- 완료 ---

echo ""
echo "============================================"
echo "  설정 완료!"
echo "============================================"
echo ""

if [[ "$CONFIGURE_CLAUDE" =~ ^[Yy]$ ]]; then
  echo "Claude Code:"
  echo "  claude   # 프로젝트 루트에서 실행하면 .claude/settings.local.json env가 자동 로드됨"
  echo ""
fi

if [[ "$CONFIGURE_CODEX" =~ ^[Yy]$ ]]; then
  echo "Codex CLI (단독):"
  echo "  CODEX_HOME=${CODEX_CONFIG_DIR} codex \"코드를 리뷰해줘\""
  echo ""
  echo "Claude Code 안에서 codex:rescue 등 스킬 사용 시 CODEX_HOME이 자동 상속됩니다."
  echo ""
fi
