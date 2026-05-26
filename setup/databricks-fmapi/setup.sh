#!/bin/bash
set -euo pipefail

# Databricks FMAPI - Claude Code 설정 스크립트
#
# Databricks UI에서 복사한 JSON을 .claude/settings.local.json에 저장

PROJECT_ROOT="$PWD"
PROJECT_CLAUDE_DIR="${PROJECT_ROOT}/.claude"
CLAUDE_SETTINGS_FILE="${PROJECT_CLAUDE_DIR}/settings.local.json"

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
