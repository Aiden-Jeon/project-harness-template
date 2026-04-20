# Databricks FMAPI로 Claude Code & Codex CLI 연결하기

Databricks Foundation Model API(FMAPI)를 통해 Claude Code와 Codex CLI를 연결하는 데모 가이드입니다.
별도의 Anthropic/OpenAI API 키 없이 Databricks 워크스페이스 하나로 두 코딩 에이전트를 모두 사용할 수 있습니다.

## 왜 FMAPI를 사용하나요?

- **단일 인보이스**: Anthropic, OpenAI 별도 결제 없이 Databricks 워크스페이스 비용으로 통합
- **통합 거버넌스**: AI Gateway를 통한 접근 제어, rate limiting, 사용량 추적
- **프록시 불필요**: FMAPI가 Anthropic Messages API와 OpenAI Compatible API를 네이티브 지원

---

## Part 1: Claude Code 연결

Databricks AI Gateway의 Anthropic 엔드포인트를 통해 Claude Code를 연결합니다. 토큰은 Databricks UI에서 발급받은 JSON을 붙여넣는 방식으로 프로젝트 로컬 설정에 저장됩니다.

### 엔드포인트 구조

```
https://<workspace-id>.ai-gateway.cloud.databricks.com/anthropic/v1/messages
                                                       ├── /anthropic  ← ANTHROPIC_BASE_URL
                                                       └── /v1/messages ← Claude Code가 자동 추가
```

### 1-1. Databricks UI에서 config JSON 발급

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

### 1-2. 프로젝트 로컬 설정 파일에 저장

위 JSON을 프로젝트 **루트**의 `.claude/settings.local.json`에 저장합니다. 이 파일은 글로벌 gitignore 규칙에 의해 커밋되지 않으므로 토큰이 저장소에 유출되지 않습니다.

수동 설정은 `.claude/settings.local.json`에 JSON 내용을 직접 써넣으면 됩니다 (기존 `permissions` 등이 있다면 재귀 머지 필요).

### 1-3. 실행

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

## Part 2: `/codex:review` 로 코드 리뷰

Claude Code 안에서 `/codex:review` 스킬을 사용하면 Codex가 현재 git 상태를 기반으로 코드 리뷰를 수행합니다.
FMAPI를 통해 Codex 모델에 접근하므로 별도의 OpenAI API 키나 `codex login`이 필요 없습니다.

### 구조

```
Claude Code (FMAPI → Claude 모델)
    ↓ /codex:review
Codex CLI app-server (FMAPI → GPT Codex 모델)
    ↓
코드 리뷰 결과 반환
```

### 개인 Codex 구독과 분리하기 (`CODEX_HOME`)

Codex CLI는 기본적으로 `~/.codex/config.toml`을 읽습니다. 이미 개인 ChatGPT 로그인으로 Codex를 쓰고 있다면 이 파일을 덮어쓰면 안 됩니다.
대신 `CODEX_HOME` 환경변수로 **별도 config 디렉토리**를 지정해 두 용도를 완전히 격리합니다.

| 경로 | 용도 | 인증 |
|------|------|------|
| `~/.codex/` | 개인 구독 (기본값) | ChatGPT 로그인 (`codex login`) |
| `~/.codex-databricks/` | Databricks AI Gateway | Databricks CLI OAuth (`databricks auth login`) |

이 문서의 모든 Codex 설정은 `~/.codex-databricks/`에 작성합니다. `setup.sh`가 `.claude/settings.local.json`의 `env`에 `CODEX_HOME`을 자동 병합해 주므로 프로젝트에서 `claude`를 실행하면 `/codex:review`나 `/codex:rescue`가 자연스럽게 Databricks로 라우팅됩니다. 다른 셸/디렉토리에서 실행한 `codex`는 기본 `~/.codex`(개인 구독)로 돌아갑니다.

### 2-1. Codex CLI 설치 (0.118 이상)

```bash
npm install -g @openai/codex@latest
```

설치 확인:

```bash
codex --version
```

### 2-2. Databricks CLI 설치 및 OAuth 로그인

```bash
# Databricks CLI (미설치 시)
brew tap databricks/tap && brew install databricks

# 워크스페이스에 OAuth 로그인 (최초 1회, 브라우저 인증)
databricks auth login --profile e2-demo-field-eng
```

> `--profile` 이름은 `~/.databrickscfg`에 등록된 프로파일명을 쓰세요.
> 같은 host를 가진 프로파일이 여러 개면 `--host` 대신 반드시 `--profile`을 사용해야 ambiguous 에러를 피할 수 있습니다.

### 2-3. config.toml 설정

`~/.codex-databricks/config.toml` 파일을 생성합니다 (개인 `~/.codex/config.toml`은 건드리지 않습니다):

```toml
profile = "default"

[profiles.default]
model_provider = "Databricks"

[model_providers.Databricks]
name = "Databricks AI Gateway"
base_url = "https://<워크스페이스 아이디>.ai-gateway.cloud.databricks.com/codex/v1"
wire_api = "responses"

[model_providers.Databricks.auth]
command = "sh"
args = ["-c", "databricks auth token --profile e2-demo-field-eng --output json | jq -r '.access_token'"]
timeout_ms = 5000
refresh_interval_ms = 1800000
```

> **핵심 포인트**
> - `base_url`의 `<워크스페이스 아이디>` 부분은 자신의 Databricks 워크스페이스 ID로 교체하세요. Databricks UI URL 또는 AI Gateway URL에서 확인할 수 있습니다.
> - `auth.command`가 매 호출마다 OAuth 토큰을 새로 발급받기 때문에 `codex login`이나 `DATABRICKS_TOKEN` 환경변수가 필요 없습니다.
> - `refresh_interval_ms = 1800000`(30분) 주기로 토큰을 재발급합니다.

### 2-4. `CODEX_HOME` 주입

Claude Code에서 `/codex:*` 스킬이 Databricks로 라우팅되려면 `CODEX_HOME`이 env에 있어야 합니다. `setup.sh`를 쓰면 `.claude/settings.local.json`의 `env`에 자동으로 다음이 추가됩니다:

```json
{
  "env": {
    "CODEX_HOME": "/Users/<user>/.codex-databricks"
  }
}
```

셸에서 단독으로 `codex`를 쓸 경우에만 직접 export하면 됩니다:

```bash
export CODEX_HOME="$HOME/.codex-databricks"
```

### 2-5. 설정 확인

Claude Code 안에서 `/codex:setup`을 실행하면 Codex CLI 상태를 확인할 수 있습니다:

```
/codex:setup
```

정상이면 다음과 같은 출력이 나옵니다:
- Codex CLI: installed
- Provider: Databricks FMAPI (does not require OpenAI authentication)

### 2-6. `/codex:review` 사용법

Claude Code 안에서 다음 명령을 입력합니다:

```
/codex:review
```

**옵션:**

| 플래그 | 설명 |
|--------|------|
| `--wait` | 결과를 기다림 (foreground) |
| `--background` | 백그라운드 실행 후 `/codex:status`로 확인 |
| `--base <ref>` | 특정 브랜치/커밋 대비 리뷰 (예: `--base main`) |
| `--scope auto\|working-tree\|branch` | 리뷰 범위 지정 |

**예시:**

```
# 현재 working tree 변경사항 리뷰 (결과 대기)
/codex:review --wait

# main 브랜치 대비 전체 변경사항 리뷰
/codex:review --wait --base main

# 백그라운드로 리뷰 실행
/codex:review --background
```

### 2-7. 리뷰 결과 형식

Codex는 구조화된 리뷰 결과를 반환합니다:

- **verdict**: `approve` 또는 `needs-attention`
- **summary**: 전체 요약
- **findings**: 발견 사항 목록 (severity, file, line, recommendation)
- **next_steps**: 다음 조치 제안

리뷰 결과가 반환된 후, 수정이 필요하면 사용자가 명시적으로 요청해야 합니다.
`/codex:review`는 리뷰만 수행하고, 자동으로 코드를 수정하지 않습니다.

### 2-8. 추가 명령어

| 명령 | 설명 |
|------|------|
| `/codex:status` | 실행 중인 Codex 작업 상태 확인 |
| `/codex:result` | 완료된 작업의 결과 조회 |
| `/codex:adversarial-review` | 더 엄격한 리뷰 (설계 결함, 실패 시나리오 집중) |
| `/codex:rescue` | 막힌 작업을 Codex 에게 위임해 다른 관점으로 해결 시도 |
| `/codex:cancel` | 실행 중인 작업 취소 |

### 2-9. `codex exec`로 단독 실행 / 라우팅 확인

Claude Code를 거치지 않고 셸에서 Codex를 한 번만 돌릴 때 `codex exec`가 가장 빠릅니다. 출력 헤더에 `provider`와 `model`이 찍혀 Databricks로 라우팅되는지 한눈에 확인할 수 있습니다.

```bash
CODEX_HOME=~/.codex-databricks codex exec --skip-git-repo-check "respond with ONE word: ok"
```

정상 출력 예시:

```
OpenAI Codex v0.121.0 (research preview)
--------
workdir: /Users/<user>/workspace/...
model: gpt-5.3-codex
provider: Databricks      ← AI Gateway 경유 확정
approval: never
sandbox: read-only
--------
user
respond with ONE word: ok
codex
ok
```

`provider: Databricks`가 뜨지 않고 `openai` 등으로 나오면 `CODEX_HOME`이 `~/.codex-databricks`를 가리키지 않는 것이므로 env를 다시 확인하세요.

**자주 쓰는 옵션:**

| 플래그 | 설명 |
|--------|------|
| `--skip-git-repo-check` | git 저장소가 아닌 디렉토리에서도 실행 |
| `--model <id>` | 이 실행만 다른 모델로 (예: `--model gpt-5.2-codex`) |
| `-C <dir>` | 작업 디렉토리 지정 |

### 연결 테스트

OAuth 토큰이 정상 발급되는지 확인:

```bash
databricks auth token --profile e2-demo-field-eng --output json | jq -r '.access_token' | head -c 20
echo
```

Codex 자체 실행으로 엔드포인트 검증:

```bash
CODEX_HOME=~/.codex-databricks codex "hello, respond with a single word"
```

모델 변경이 필요하면 Codex 실행 중 `/model` 커맨드로 교체합니다.

---

## 자동 설정 스크립트

`setup.sh`는 두 단계로 물어봅니다. 필요한 단계만 `Y`로 진행하세요. **프로젝트 루트에서** 실행하세요 — `.claude/settings.local.json`은 항상 프로젝트 루트 기준으로 갱신됩니다.

```bash
chmod +x setup/databricks-fmapi/setup.sh
./setup/databricks-fmapi/setup.sh
```

**Step 1. Claude Code 설정하시겠습니까? (Y/n)**
- `Y` → Databricks UI에서 복사한 config JSON을 붙여넣고 마지막 줄에 `Ctrl+D`
- 입력 JSON은 `.claude/settings.local.json`에 기존 설정과 재귀 머지됨 (permissions 등 보존)
- 이 파일은 글로벌 gitignore로 제외되므로 토큰이 커밋되지 않음

**Step 2. Codex CLI 설정하시겠습니까? (Y/n)**
- `Y` → Databricks CLI 프로파일명(기본 `e2-demo-field-eng`)과 AI Gateway URL 입력
- 스크립트가 `databricks auth login --profile <name>`을 실행해 브라우저 OAuth 수행
- `~/.codex-databricks/config.toml`을 생성 (개인 `~/.codex`는 그대로 유지)
- Step 1도 `Y`였다면 `.claude/settings.local.json`의 `env`에 `CODEX_HOME` 자동 병합

설정 완료 후 프로젝트 루트에서:
```bash
claude
# Claude Code 안에서:
# /codex:setup     ← 설정 확인
# /codex:review    ← 코드 리뷰 실행
# /codex:rescue    ← Codex에게 작업 위임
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

### `/codex:review`가 동작하지 않는 경우

| 증상 | 원인 | 해결 |
|------|------|------|
| `Codex CLI is not installed` | Codex 미설치 | `npm install -g @openai/codex` 실행 |
| `advanced runtime unavailable` | Codex 버전 낮음 | `npm install -g @openai/codex@latest`로 업데이트 |
| `requires OpenAI authentication` | `CODEX_HOME` 미설정으로 개인 config가 로드됨 | `export CODEX_HOME="$HOME/.codex-databricks"` 후 재실행 |
| `refresh token is invalid` | OAuth 세션 만료 | `databricks auth login --profile <name>` 재실행 |
| `matches ... Use --profile` | `~/.databrickscfg`에 같은 host 프로파일 중복 | `--host` 대신 `--profile <name>` 사용 |
| `Provider not found` | config.toml 오류 | `~/.codex-databricks/config.toml` 파일 존재 및 TOML 문법 확인 |
| `Connection refused` | 워크스페이스 URL 오류 | URL에 `https://` 포함, 끝에 `/` 없는지 확인 |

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
- [Codex CLI 설정 레퍼런스](https://developers.openai.com/codex/config-reference)
- [Codex CLI Advanced Configuration](https://developers.openai.com/codex/config-advanced)
