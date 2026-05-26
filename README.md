# project-harness-template

새 프로젝트를 시작할 때 바로 복제해 쓰는 Claude Code 하네스 템플릿입니다.

- 공통 행동 규범(`CLAUDE.md`)
- AI 에이전트용 디자인 시스템 템플릿(`DESIGN.md`)
- Databricks FMAPI로 Claude Code를 연결하는 셋업 스크립트(`setup/databricks-fmapi/`)
- LLM 지식베이스 구축 패턴 참고 문서(`docs/llm-wiki.md`)

## 디렉토리 구조

```
.
├── CLAUDE.md                       # Claude Code가 모든 세션에서 읽는 프로젝트 규범 (템플릿)
├── AGENTS.md                       # AGENTS.md 규약을 따르는 에이전트용 → CLAUDE.md 심볼릭 링크
├── DESIGN.md                       # AI 에이전트가 UI를 생성할 때 따르는 디자인 시스템 (Google Stitch 표준)
├── docs/
│   └── llm-wiki.md                 # LLM으로 누적형 위키를 만드는 패턴 레퍼런스
└── setup/
    └── databricks-fmapi/
        ├── README.md               # Claude Code를 Databricks FMAPI에 연결하는 가이드
        └── setup.sh                # 위 연결을 자동화하는 셋업 스크립트
```

## 사용법

### 1. 템플릿에서 새 프로젝트 만들기

```bash
git clone git@github.com:Aiden-Jeon/project-harness-template.git <새-프로젝트>
cd <새-프로젝트>
rm -rf .git && git init
```

### 2. `CLAUDE.md` 프로젝트에 맞게 채우기

`CLAUDE.md` 상단 placeholder(`{프로젝트 이름}`, `{프로젝트의 한 줄 설명}`)와 하단 섹션(기술 스택 / 디렉토리 구조 / 개발 명령어 / 코딩 컨벤션 / 테스트 규칙 / Git 규칙 / 운영 제약)을 프로젝트 실제 값으로 치환합니다. 상단 **행동 가이드라인**은 기본값 그대로 두는 것을 권장합니다.

`AGENTS.md`는 `CLAUDE.md`를 가리키는 심볼릭 링크이므로 `CLAUDE.md` 하나만 수정하면 `AGENTS.md` 규약을 따르는 다른 에이전트도 동일한 규범을 자동으로 로드합니다. 에이전트별로 서로 다른 지침을 주고 싶다면 심볼릭 링크를 제거하고 별도 파일로 교체하세요.

### 3. `DESIGN.md` 채우기 (UI 작업이 있는 프로젝트만)

UI 를 만드는 프로젝트라면 [`DESIGN.md`](DESIGN.md) 의 frontmatter (colors / typography / rounded / spacing / components) 와 본문 섹션 (Overview / Colors / Typography / Components / Do's·Don'ts 등) 을 채웁니다. 처음부터 작성할 필요 없이 [getdesign.md](https://getdesign.md) 에서 톤이 맞는 브랜드 (Linear, Stripe, Notion, Vercel, Claude 등 73개) 의 DESIGN.md 를 받아 시작점으로 쓰는 게 빠릅니다. AGENTS.md 가 "어떻게 만들지" 라면 DESIGN.md 는 "어떻게 보일지" 를 정의합니다.

### 4. Databricks FMAPI로 Claude Code 연결 (선택)

Anthropic API 키 없이 Databricks 워크스페이스만으로 Claude Code를 쓰려면 [`setup/databricks-fmapi/README.md`](setup/databricks-fmapi/README.md)를 참고합니다.

### 5. LLM 위키 패턴을 활용하려는 경우 (선택)

[`docs/llm-wiki.md`](docs/llm-wiki.md)를 LLM 에이전트에 복사해 넣으면, 해당 패턴에 맞는 위키 구조와 워크플로우를 에이전트와 협업해 구축할 수 있습니다.
