---
version: alpha
name: {프로젝트}-design-analysis
description: "{이 디자인 시스템의 전반적 분위기·톤·시각적 정체성을 한두 문단으로. 어떤 색이 주연인지, 어떤 서체를 쓰는지, 어떤 정서를 만드는지, 페이지 리듬은 어떤지. 빈 채로 두지 말고 한 문장이라도 채울 것 — 이 텍스트가 LLM 의 첫 컨텍스트가 된다.}"

colors:
  # Brand & Accent
  primary: "#"
  on-primary: "#"
  primary-hover: "#"
  primary-focus: "#"

  # Text (ink)
  ink: "#"            # 본문·헤드라인
  ink-muted: "#"      # 보조 텍스트
  ink-subtle: "#"     # 3차 텍스트 (캡션·푸터)
  ink-tertiary: "#"   # 비활성·footnote

  # Surface
  canvas: "#"         # 페이지 배경
  surface-1: "#"      # 카드·패널 (canvas 한 단계 위)
  surface-2: "#"      # 강조 카드·hover
  surface-3: "#"      # 서브 메뉴
  hairline: "#"       # 1px border
  hairline-strong: "#"

  # Semantic
  semantic-success: "#"
  semantic-warning: "#"
  semantic-error: "#"
  semantic-info: "#"

typography:
  display-xl:
    fontFamily: ""
    fontSize: 80px
    fontWeight: 600
    lineHeight: 1.05
    letterSpacing: -3.0px
  display-lg:
    fontFamily: ""
    fontSize: 56px
    fontWeight: 600
    lineHeight: 1.10
    letterSpacing: -1.8px
  display-md:
    fontFamily: ""
    fontSize: 40px
    fontWeight: 600
    lineHeight: 1.15
    letterSpacing: -1.0px
  headline:
    fontFamily: ""
    fontSize: 28px
    fontWeight: 600
    lineHeight: 1.20
    letterSpacing: -0.6px
  card-title:
    fontFamily: ""
    fontSize: 22px
    fontWeight: 500
    lineHeight: 1.25
    letterSpacing: -0.4px
  subhead:
    fontFamily: ""
    fontSize: 20px
    fontWeight: 400
    lineHeight: 1.40
    letterSpacing: -0.2px
  body-lg:
    fontFamily: ""
    fontSize: 18px
    fontWeight: 400
    lineHeight: 1.50
    letterSpacing: -0.1px
  body:
    fontFamily: ""
    fontSize: 16px
    fontWeight: 400
    lineHeight: 1.50
    letterSpacing: -0.05px
  body-sm:
    fontFamily: ""
    fontSize: 14px
    fontWeight: 400
    lineHeight: 1.50
    letterSpacing: 0
  caption:
    fontFamily: ""
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.40
    letterSpacing: 0
  button:
    fontFamily: ""
    fontSize: 14px
    fontWeight: 500
    lineHeight: 1.20
    letterSpacing: 0
  eyebrow:
    fontFamily: ""
    fontSize: 13px
    fontWeight: 500
    lineHeight: 1.30
    letterSpacing: 0.4px
  mono:
    fontFamily: ""
    fontSize: 13px
    fontWeight: 400
    lineHeight: 1.50
    letterSpacing: 0

rounded:
  xs: 4px
  sm: 6px
  md: 8px
  lg: 12px
  xl: 16px
  xxl: 24px
  pill: 9999px
  full: 9999px

spacing:
  xxs: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  xxl: 48px
  section: 96px

components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
    padding: 8px 14px
  button-primary-hover:
    backgroundColor: "{colors.primary-hover}"
    textColor: "{colors.on-primary}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
  button-secondary:
    backgroundColor: "{colors.surface-1}"
    textColor: "{colors.ink}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
    padding: 8px 14px
  button-tertiary:
    backgroundColor: "{colors.canvas}"
    textColor: "{colors.ink}"
    typography: "{typography.button}"
    rounded: "{rounded.md}"
    padding: 8px 14px
  feature-card:
    backgroundColor: "{colors.surface-1}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.lg}"
    padding: 24px
  testimonial-card:
    backgroundColor: "{colors.surface-1}"
    textColor: "{colors.ink}"
    typography: "{typography.body-lg}"
    rounded: "{rounded.lg}"
    padding: 32px
  cta-banner:
    backgroundColor: "{colors.surface-1}"
    textColor: "{colors.ink}"
    typography: "{typography.headline}"
    rounded: "{rounded.lg}"
    padding: 48px
  text-input:
    backgroundColor: "{colors.surface-1}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
    padding: 8px 12px
  status-badge:
    backgroundColor: "{colors.surface-2}"
    textColor: "{colors.ink-muted}"
    typography: "{typography.caption}"
    rounded: "{rounded.pill}"
    padding: 2px 8px
  top-nav:
    backgroundColor: "{colors.canvas}"
    textColor: "{colors.ink}"
    typography: "{typography.body-sm}"
    rounded: "{rounded.xs}"
    height: 56px
  footer:
    backgroundColor: "{colors.canvas}"
    textColor: "{colors.ink-subtle}"
    typography: "{typography.caption}"
    rounded: "{rounded.xs}"
    padding: 64px 32px
---

## Overview

{이 시스템의 한 단락 요약 — frontmatter 의 description 을 풀어 쓴다. 어떤 색이 주연이고, 어떤 색이 절제되어야 하는지. 어떤 서체가 어떤 사이즈에서 어떻게 트랙킹을 잡는지. 페이지 리듬을 무엇이 끌고 가는지 (스크린샷·일러스트·타이포·여백 중).}

**Key Characteristics:**
- {핵심 특성 한 줄 — 예: "Dark-canvas marketing system, `{colors.canvas}` 가 anchor"}
- {핵심 특성 한 줄}
- {핵심 특성 한 줄}

## Colors

> Source pages: {참조한 페이지 경로들}

### Brand & Accent
- **{이름}** (`{colors.primary}`): {언제 쓰는지 — CTA·brand mark·focus 등}
- **{이름}** (`{colors.primary-hover}`): {hover 상태}

### Surface
- **Canvas** (`{colors.canvas}`): {기본 배경의 정체성}
- **Surface 1** (`{colors.surface-1}`): {한 단계 lift — 카드·패널}
- **Surface 2** (`{colors.surface-2}`): {두 단계 lift — featured 카드·hover}
- **Hairline** (`{colors.hairline}`): {1px border 의 톤}

### Text
- **Ink** (`{colors.ink}`): 본문·헤드라인
- **Ink Muted** (`{colors.ink-muted}`): 보조
- **Ink Subtle** (`{colors.ink-subtle}`): 3차

### Semantic
- **Success** (`{colors.semantic-success}`): {언제 쓰는지}
- **Error** (`{colors.semantic-error}`): {언제 쓰는지}

## Typography

### Font Family
- **{이름}** — {역할: display 전용 / body / mono}. Fallback: `{대체 스택}`.
- **{이름}** — {역할}. Fallback: `{대체 스택}`.

### Hierarchy

| Token | Size | Weight | Line Height | Letter Spacing | Use |
|---|---|---|---|---|---|
| `{typography.display-xl}` | 80px | 600 | 1.05 | -3.0px | {용도} |
| `{typography.headline}` | 28px | 600 | 1.20 | -0.6px | {용도} |
| `{typography.body}` | 16px | 400 | 1.50 | -0.05px | 기본 본문 |
| `{typography.caption}` | 12px | 400 | 1.40 | 0 | 캡션·메타 |
| `{typography.button}` | 14px | 500 | 1.20 | 0 | 버튼 라벨 |

### Principles
- {원칙 — 예: "Display 에 공격적 네거티브 트랙킹, -3.0px at 80px"}
- {원칙}

## Layout

### Spacing System
- **Base unit**: {4px 또는 8px}.
- 카드 내부 padding: `{spacing.lg}` 24px (피처·프라이싱), `{spacing.xl}` 32px (testimonial), `{spacing.xxl}` 48px (CTA 배너).
- 버튼 padding: 8px · 14px.

### Grid & Container
- Max content width: ~1280px.
- 카드 그리드: 데스크탑 3-up, 태블릿 2-up, 모바일 1-up.

### Whitespace Philosophy
{여백 철학 — 예: "다크 캔버스 자체가 여백. 섹션은 surface lift 로 분리한다."}

## Elevation & Depth

| Level | Treatment | Use |
|---|---|---|
| 0 (flat) | 그림자 없음 | 본문·푸터 |
| 1 (lift) | `{colors.surface-1}` + 1px `{colors.hairline}` | 기본 카드 |
| 2 (lift) | `{colors.surface-2}` + 1px `{colors.hairline-strong}` | featured·hover |
| 3 (focus) | 2px `{colors.primary-focus}` outline | focused input·button |

{Decorative depth 노트 — 그라데이션·spotlight·shadow 의 허용 여부.}

## Shapes

### Border Radius Scale

| Token | Value | Use |
|---|---|---|
| `{rounded.xs}` | 4px | chips·status badge |
| `{rounded.md}` | 8px | 버튼·입력 |
| `{rounded.lg}` | 12px | 카드 |
| `{rounded.xl}` | 16px | 큰 패널·스크린샷 프레임 |
| `{rounded.pill}` | 9999px | 토글·status pill |

## Components

### Buttons
**`button-primary`** — {언제 쓰는 CTA 인지}.
- Background `{colors.primary}`, text `{colors.on-primary}`, type `{typography.button}`, padding 8px 14px, rounded `{rounded.md}`.

**`button-secondary`** — {언제 쓰는지}.
- Background `{colors.surface-1}`, text `{colors.ink}`, 1px `{colors.hairline}` border.

### Cards
**`feature-card`** / **`testimonial-card`** / **`cta-banner`** — 각 사용처와 surface lift 결정 근거.

### Inputs
**`text-input`** — focus 시 처리 방식.

### Navigation
**`top-nav`**, **`footer`** — 높이·정렬·내부 컴포넌트 구성.

## Do's and Don'ts

### Do
- 모든 색·간격은 frontmatter 토큰을 참조한다. 본문 산문에서도 `{colors.canvas}` 식 보간을 그대로 쓴다.
- {프로젝트 고유의 DO — 예: "Primary 색은 CTA·brand mark·focus 에만 사용"}
- {프로젝트 고유의 DO}

### Don't
- 보라색 그라데이션, 카드 중첩, Inter 남용 등 흔한 AI 슬롭 패턴을 만들지 않는다.
- frontmatter 에 없는 임의의 값을 코드에 직접 박지 않는다.
- {프로젝트 고유의 DON'T — 예: "두 번째 chromatic accent 를 도입하지 않는다"}

## Responsive Behavior

### Breakpoints

| Name | Width | Key Changes |
|---|---|---|
| Desktop | 1280px | 기본 |
| Tablet | 1024px | 카드 3-up → 2-up |
| Mobile | 768px | 카드 1-up, nav hamburger |

### Touch Targets
- CTA: ≥40px tap height.
- Input: ≥44px tap target on touch.

### Collapsing Strategy
- {모바일에서 무엇이 어떻게 축약되는지}

## Iteration Guide

1. 한 번에 하나의 컴포넌트에만 집중하고 `components:` 토큰 이름으로 참조한다.
2. 새 섹션을 만들 때 어떤 surface lift 에 올릴지부터 결정한다.
3. 본문 기본은 `{typography.body}` 400.
4. 새 변형은 별도 component 엔트리로 추가한다.
5. Primary 컬러는 희소 자원처럼 다룬다 — brand mark·primary CTA·focus·link 강조에만.

## Known Gaps

- {아직 정의되지 않은 영역 — 예: "form-field error 상태", "light mode 미지원", "차트·데이터시각화 컬러 팔레트"}
- {결정 보류된 항목}

---

## 작성 가이드

이 파일을 채우는 방법:

1. **레퍼런스를 가져와 시작한다**: https://getdesign.md 에서 톤이 맞는 브랜드의 DESIGN.md 를 받아 frontmatter 만 교체하는 게 가장 빠르다 (Linear·Stripe·Notion·Vercel·Claude 등 73개).
2. **임의 사이트에서 추출한다**: LLM 에 URL 을 주고 "이 사이트의 디자인 시스템을 DESIGN.md 형식으로 추출해줘 (frontmatter: colors/typography/rounded/spacing/components, body: Overview/Colors/Typography/Layout/Components/Do's·Don'ts)" 라고 요청한다.
3. **시안을 먼저 본다**: 코드 전에 imagegen-frontend-web 같은 시안 생성 스킬로 방향을 확인한 다음 image-to-code 로 구현한다.
4. **리서치 MCP 를 붙인다**: Lazyweb (https://lazyweb.com) 또는 Mobbin (https://mobbin.com/settings/mcp) 를 코딩 에이전트에 연결하면 토큰을 채우기 전에 실제 앱 화면 레퍼런스를 본다.
5. **검수한다**: https://impeccable.style 의 `/audit` 로 AI 슬롭 패턴 (보라 그라데이션·카드 중첩·Inter 남용 등 24가지) 을 탐지, `/critique` 로 Nielsen 휴리스틱 UX 평가.

## 참고

- 표준 출처: Google Stitch DESIGN.md (https://stitch.withgoogle.com/docs/design-md/overview/)
- 큐레이션: VoltAgent awesome-design-md (https://github.com/VoltAgent/awesome-design-md)
- 카탈로그·검색: https://getdesign.md , https://styles.refero.design
- AGENTS.md ↔ DESIGN.md 비유: "어떻게 만들지" ↔ "어떻게 보일지"
