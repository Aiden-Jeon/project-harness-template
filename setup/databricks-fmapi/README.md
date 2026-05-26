# Databricks FMAPI로 Claude Code 연결하기

Databricks Foundation Model API(FMAPI)를 통해 Claude Code를 연결하는 데모 가이드입니다.
별도의 Anthropic API 키 없이 Databricks 워크스페이스 하나로 Claude Code를 사용할 수 있습니다.

## 왜 FMAPI를 사용하나요?

- **단일 인보이스**: Anthropic 별도 결제 없이 Databricks 워크스페이스 비용으로 통합
- **통합 거버넌스**: AI Gateway를 통한 접근 제어, rate limiting, 사용량 추적
- **프록시 불필요**: FMAPI가 Anthropic Messages API를 네이티브 지원

---

## Claude Code 연결

Databricks AI Gateway의 Anthropic 엔드포인트를 통해 Claude Code를 연결합니다. 토큰은 Databricks UI에서 발급받은 JSON을 붙여넣는 방식으로 프로젝트 로컬 설정에 저장됩니다.

### 엔드포인트 구조

```
https://<워크스페이스 아이디>.ai-gateway.cloud.databricks.com/anthropic/v1/messages
                                                       ├── /anthropic  ← ANTHROPIC_BASE_URL
                                                       └── /v1/messages ← Claude Code가 자동 추가
```

### 1. Databricks UI에서 config JSON 발급

Databricks 워크스페이스 → **Settings** → **Developer** → **Coding Agent** 페이지에서 Claude Code용 config를 생성하면 다음 형태의 JSON이 제공됩니다:

```json
{
    "env": {
        "ANTHROPIC_MODEL": "databricks-claude-opus-4-7",
        "ANTHROPIC_BASE_URL": "https://<워크스페이스 아이디>.ai-gateway.cloud.databricks.com/anthropic",
        "ANTHROPIC_AUTH_TOKEN": "<토큰이 여기에 자동 삽입됨>",
        "ANTHROPIC_CUSTOM_HEADERS": "x-databricks-use-coding-agent-mode: true",
        "CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS": "1"
    }
}
```

### 2. 프로젝트 로컬 설정 파일에 저장

위 JSON을 프로젝트 **루트**의 `.claude/settings.local.json`에 저장합니다. 이 파일은 글로벌 gitignore 규칙에 의해 커밋되지 않으므로 토큰이 저장소에 유출되지 않습니다.

수동 설정은 `.claude/settings.local.json`에 JSON 내용을 직접 써넣으면 됩니다 (기존 `permissions` 등이 있다면 재귀 머지 필요).

### 3. 실행

프로젝트 디렉토리에서 `claude`를 실행하면 `.claude/settings.local.json`의 `env`가 자동 로드되어 Databricks AI Gateway로 라우팅됩니다.

```bash
claude
```

### 연결 테스트

curl로 AI Gateway Anthropic 엔드포인트 확인:

```bash
TOKEN=$(jq -r '.env.ANTHROPIC_AUTH_TOKEN' .claude/settings.local.json)
BASE=$(jq -r '.env.ANTHROPIC_BASE_URL' .claude/settings.local.json)
MODEL=$(jq -r '.env.ANTHROPIC_MODEL' .claude/settings.local.json)

curl -X POST "${BASE}/v1/messages" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  -H "anthropic-version: 2023-06-01" \
  -H "x-databricks-use-coding-agent-mode: true" \
  -d "{
    \"model\": \"${MODEL}\",
    \"max_tokens\": 100,
    \"messages\": [{\"role\": \"user\", \"content\": \"Hello\"}]
  }"
```

정상 응답이 오면 Claude Code 연결 준비가 완료된 것입니다.

---

## 자동 설정 스크립트

`setup.sh`는 Databricks UI에서 복사한 config JSON을 `.claude/settings.local.json`에 자동으로 병합해 줍니다. **프로젝트 루트에서** 실행하세요 — `.claude/settings.local.json`은 항상 프로젝트 루트 기준으로 갱신됩니다.

```bash
chmod +x setup/databricks-fmapi/setup.sh
./setup/databricks-fmapi/setup.sh
```

**Claude Code 설정하시겠습니까? (Y/n)**
- `Y` → Databricks UI에서 복사한 config JSON을 붙여넣고 마지막 줄에 `Ctrl+D`
- 입력 JSON은 `.claude/settings.local.json`에 기존 설정과 재귀 머지됨 (permissions 등 보존)
- 이 파일은 글로벌 gitignore로 제외되므로 토큰이 커밋되지 않음

설정 완료 후 프로젝트 루트에서:
```bash
claude
```

---

## 트러블슈팅

### Claude Code가 연결되지 않는 경우

| 증상 | 원인 | 해결 |
|------|------|------|
| `401 Unauthorized` | 토큰 만료/오류 | Databricks UI에서 config JSON 재발급 후 `.claude/settings.local.json` 갱신 |
| `404 Not Found` | 잘못된 엔드포인트 URL | `ANTHROPIC_BASE_URL`에 `/v1/messages` 포함 여부 확인 (포함하면 안 됨) |
| `Model not found` | 모델명 오타 | `databricks-claude-opus-4-7` 등 정확한 모델명 확인 |
| env가 반영되지 않음 | 다른 디렉토리에서 `claude` 실행 | 프로젝트 루트에서 `claude` 실행 (또는 `--cwd` 지정) |

### 공통

- **FMAPI 활성화 확인**: Databricks 워크스페이스 → Serving 페이지에서 pay-per-token 엔드포인트가 보이는지 확인
- **리전 제한**: FMAPI는 특정 리전에서만 사용 가능. [지원 리전 확인](https://docs.databricks.com/aws/en/machine-learning/foundation-model-apis/)
- **Rate Limit**: pay-per-token 모드는 높은 처리량에 적합하지 않음. 프로덕션 용도는 provisioned throughput 고려

---

## 참고 자료

- [Databricks FMAPI 공식 문서](https://docs.databricks.com/aws/en/machine-learning/foundation-model-apis/)
- [FMAPI Anthropic Messages API 쿼리](https://docs.databricks.com/aws/en/machine-learning/model-serving/query-anthropic-messages)
- [FMAPI 지원 모델 목록](https://docs.databricks.com/aws/en/machine-learning/foundation-model-apis/supported-models)
- [Databricks 코딩 에이전트 통합 (Beta)](https://docs.databricks.com/aws/en/ai-gateway/coding-agent-integration-beta)
- [Claude Code LLM Gateway 설정](https://code.claude.com/docs/en/llm-gateway)
