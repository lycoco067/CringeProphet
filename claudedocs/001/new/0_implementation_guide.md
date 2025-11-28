# 흑역사 예언자 (Cringe Prophet) 구현 기획서

> **Version**: 1.0
> **Last Updated**: 2024
> **Status**: 구현 대기

---

## 목차

1. [프로젝트 개요](#1-프로젝트-개요)
2. [구현 범위](#2-구현-범위)
3. [기술 아키텍처](#3-기술-아키텍처)
4. [구현 로드맵](#4-구현-로드맵)
5. [상세 구현 가이드](#5-상세-구현-가이드)
6. [품질 관리](#6-품질-관리)
7. [참고 문서](#7-참고-문서)

---

## 1. 프로젝트 개요

### 1.1 서비스 정의

**흑역사 예언자**는 사용자가 과거 사진과 나이, 나라를 입력하면 GPT-4 Vision이 그 시대의 문화를 반영한 흑역사를 유머러스하게 예측해주는 바이럴 웹앱입니다.

```
[사진 업로드] → [나이 입력] → [나라 선택] → [AI 분석] → [결과 카드] → [SNS 공유]
```

### 1.2 핵심 가치

| 가치 | 설명 |
|-----|-----|
| **공감** | "아 맞아 ㅋㅋㅋ" 반응을 이끄는 흑역사 |
| **공유성** | 인스타 스토리 최적화 결과 카드 |
| **글로벌** | 나라별 시대 문화 반영 |

### 1.3 타겟 사용자

- **주 타겟**: Gen Z, 밀레니얼
- **특성**: 자기비하 유머 즐김, SNS 공유 활발
- **사용 시나리오**: 친구들과 재미로 공유, 바이럴 콘텐츠 생성

> 📎 **상세 컨텍스트**: [1_get_context.md](./1_get_context.md)

---

## 2. 구현 범위

### 2.1 기능 요구사항 요약

| ID | 기능 | 우선순위 | 상태 |
|----|-----|---------|-----|
| FR-001 | 사진 업로드 (JPEG/PNG, 10MB) | P0 | 🔲 |
| FR-002 | 나이 입력 (5~30살 슬라이더) | P0 | 🔲 |
| FR-003 | 나라 선택 (6개국 + 기타) | P0 | 🔲 |
| FR-004 | GPT-4 Vision 흑역사 생성 | P0 | 🔲 |
| FR-005 | 결과 카드 표시 (1080x1920) | P0 | 🔲 |
| FR-006 | SNS 공유 기능 | P0 | 🔲 |
| FR-007 | 비로그인 URL 공유 | P0 | 🔲 |

### 2.2 비기능 요구사항

| 항목 | 목표 |
|-----|-----|
| 이미지 업로드 | < 2초 |
| GPT 분석 응답 | < 5초 |
| 페이지 로드 (LCP) | < 1초 |
| 에러율 | < 1% |

### 2.3 제외 범위 (MVP)

- ❌ 사용자 로그인/회원가입
- ❌ 결과 히스토리 저장
- ❌ 다국어 UI (결과는 나라별로 다름)
- ❌ 관리자 대시보드 (추후 구현)

> 📎 **상세 요구사항**: [2_define_requirements.md](./2_define_requirements.md)

---

## 3. 기술 아키텍처

### 3.1 기술 스택

```
┌─────────────────────────────────────────────────────────────┐
│                        Frontend                              │
│  Hotwire (Turbo + Stimulus) │ Tailwind CSS │ html2canvas    │
├─────────────────────────────────────────────────────────────┤
│                        Backend                               │
│  Rails 8.1.1 │ Solid Queue │ ActiveStorage │ ruby-openai    │
├─────────────────────────────────────────────────────────────┤
│                       Database                               │
│  SQLite3 │ Solid Cache │ Solid Cable                        │
├─────────────────────────────────────────────────────────────┤
│                       External                               │
│  OpenAI GPT-4 Vision API │ Resend (메일)                     │
└─────────────────────────────────────────────────────────────┘
```

### 3.2 컴포넌트 구조

```
app/views/components/
├── atoms/           # 기본 UI 요소
│   ├── _button.html.erb
│   ├── _badge.html.erb
│   ├── _spinner.html.erb
│   └── _progress_bar.html.erb
│
├── molecules/       # 조합 컴포넌트
│   ├── _file_uploader.html.erb
│   ├── _age_selector.html.erb
│   ├── _step_indicator.html.erb
│   └── _share_button_group.html.erb
│
└── organisms/       # 페이지 섹션
    ├── _upload_form.html.erb
    ├── _loading_screen.html.erb
    ├── _result_card.html.erb
    └── _share_section.html.erb
```

### 3.3 데이터 모델

```ruby
Prediction
├── id: bigint (PK)
├── image: ActiveStorage::Attachment
├── age: integer (5-30)
├── country: string
├── birth_year: integer (계산됨)
├── result_text: text (JSON)
├── cringe_score: integer (0-1000)
├── status: enum (pending/processing/completed/failed)
├── grade: enum (c/b/a/s/sss)
├── locale: string
└── timestamps
```

### 3.4 페이지 라우팅

| 경로 | 컨트롤러#액션 | 설명 |
|-----|-------------|-----|
| `/` | `home#index` | 랜딩 페이지 |
| `/predict` | `predictions#new` | 입력 폼 |
| `POST /predict` | `predictions#create` | 예측 생성 |
| `/result/:id` | `predictions#show` | 결과 표시 |

> 📎 **상세 의존성**: [4_analyze_dependencies.md](./4_analyze_dependencies.md)

---

## 4. 구현 로드맵

### 4.1 Phase 개요

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Phase 1: 기반 구축          Phase 2: 핵심 기능         Phase 3: 완성
[DB/모델/라우팅]            [입력폼/AI분석]            [결과/공유]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### 4.2 Phase 1: 기반 구축

**목표**: 데이터베이스, 모델, 기본 라우팅 설정

| 작업 | 파일 | 완료 |
|-----|-----|-----|
| Prediction 마이그레이션 | `db/migrate/xxx_create_predictions.rb` | 🔲 |
| Prediction 모델 | `app/models/prediction.rb` | 🔲 |
| 라우팅 설정 | `config/routes.rb` | 🔲 |
| 기본 컨트롤러 | `app/controllers/predictions_controller.rb` | 🔲 |
| OpenAI 설정 | `config/initializers/openai.rb` | 🔲 |

**체크리스트**:
```bash
# 1. Gem 설치
bundle add ruby-openai

# 2. 마이그레이션 생성 및 실행
rails g migration CreatePredictions
rails db:migrate

# 3. 환경 변수 설정
rails credentials:edit
# openai:
#   api_key: sk-xxx
```

### 4.3 Phase 2: 핵심 기능

**목표**: 사용자 입력 → AI 분석 파이프라인 완성

| 작업 | 파일 | 완료 |
|-----|-----|-----|
| CringePredictor 서비스 | `app/services/cringe_predictor.rb` | 🔲 |
| PredictionJob | `app/jobs/prediction_job.rb` | 🔲 |
| 입력 폼 뷰 | `app/views/predictions/new.html.erb` | 🔲 |
| 파일 업로드 컨트롤러 | `app/javascript/controllers/upload_controller.js` | 🔲 |
| 나이 슬라이더 | `app/javascript/controllers/slider_controller.js` | 🔲 |

**GPT 프롬프트 핵심**:
```
[규칙]
- 반말로 디스하되 공감가게
- 너무 상처주지 말고 "아 맞아 ㅋㅋㅋ" 나오게
- 그 나라의 그 시대 문화/유행 반영
- 구체적이고 specific하게
- 매번 다른 카테고리에서 4개 뽑기
```

### 4.4 Phase 3: 결과 & 공유

**목표**: 결과 카드 렌더링 + SNS 공유 기능

| 작업 | 파일 | 완료 |
|-----|-----|-----|
| 결과 카드 컴포넌트 | `app/views/components/organisms/_result_card.html.erb` | 🔲 |
| 로딩 화면 | `app/views/components/organisms/_loading_screen.html.erb` | 🔲 |
| html2canvas 연동 | `app/javascript/controllers/share_controller.js` | 🔲 |
| SNS 공유 버튼 | `app/views/components/molecules/_share_button_group.html.erb` | 🔲 |
| 랜딩 페이지 | `app/views/home/index.html.erb` | 🔲 |

> 📎 **상세 구현 계획**: [5_create_implementation_plan.md](./5_create_implementation_plan.md)

---

## 5. 상세 구현 가이드

### 5.1 사용자 플로우

```
┌────────────────────────────────────────────────────────────────┐
│                         사용자 여정                             │
├────────────────────────────────────────────────────────────────┤
│                                                                 │
│  1. 진입           2. 입력            3. 분석         4. 결과   │
│                                                                 │
│  [랜딩] ──────► [사진 업로드] ──────► [로딩] ──────► [결과]     │
│    │             [나이 선택]           ▲              │        │
│    │             [나라 선택]           │              ▼        │
│    │                  │                │          [공유]       │
│    └──────────────────┴────────────────┘              │        │
│                                                       ▼        │
│                                                   [재방문]      │
└────────────────────────────────────────────────────────────────┘
```

### 5.2 화면별 구현 포인트

#### 랜딩 페이지 (`/`)
- Hero 섹션 + CTA 버튼
- Social proof (실시간 점수 피드)
- 모바일 풀스크린 최적화

#### 입력 폼 (`/predict`)
- Step Indicator (1/3, 2/3, 3/3)
- 드래그 앤 드롭 파일 업로드
- 슬라이더 나이 선택 (5~30)
- 나라 선택 그리드 (6개국)

#### 로딩 화면
- 프로그레스 바 + 퍼센트
- 재미있는 메시지 순환
  - "싸이월드 발자국 흔적 추적 중..."
  - "중2병 감지 스캔 중..."
  - "네이트온 대화 기록 발굴 중..."

#### 결과 카드 (`/result/:id`)
- 1080x1920 비율 (인스타 스토리)
- 흑역사 4개 + 점수 + 등급
- 워터마크 (@cringeprophet)
- CTA (나도 해보기 링크)

> 📎 **상세 UX 설계**: [3_define_ux.md](./3_define_ux.md)

### 5.3 등급 시스템

| 점수 | 등급 | 설명 | 뱃지 색상 |
|-----|-----|-----|---------|
| 900-1000 | SSS | 전설의 흑역사 | 🟣 보라 |
| 800-899 | S | 흑역사 장인 | 🔴 빨강 |
| 700-799 | A | 제법 민망함 | 🟠 주황 |
| 600-699 | B | 평범한 흑역사 | 🟡 노랑 |
| 0-599 | C | 아직 멀었음 | ⚪ 회색 |

### 5.4 데이터 플로우

```
[클라이언트]                    [서버]                      [OpenAI]
    │                            │                            │
    │  POST /predict             │                            │
    │  (image + age + country)   │                            │
    │ ─────────────────────────► │                            │
    │                            │                            │
    │                            │  ActiveStorage 저장         │
    │                            │  Prediction 생성            │
    │                            │  PredictionJob 큐잉         │
    │                            │                            │
    │  302 Redirect              │                            │
    │ ◄───────────────────────── │                            │
    │                            │                            │
    │  GET /result/:id           │                            │
    │ ─────────────────────────► │                            │
    │                            │                            │
    │  (로딩 화면)               │  [Background Job]          │
    │ ◄───────────────────────── │  status: processing        │
    │                            │                            │
    │                            │  GPT-4 Vision 호출          │
    │                            │ ─────────────────────────► │
    │                            │                            │
    │                            │  흑역사 JSON 응답           │
    │                            │ ◄───────────────────────── │
    │                            │                            │
    │                            │  status: completed         │
    │  (Turbo Stream 업데이트)    │  result_text 저장          │
    │ ◄───────────────────────── │                            │
    │                            │                            │
    │  결과 카드 표시             │                            │
    │                            │                            │
```

> 📎 **상세 데이터플로우 & 리스크**: [6_define_dataflow_and_risk.md](./6_define_dataflow_and_risk.md)

---

## 6. 품질 관리

### 6.1 테스트 전략

```
테스트 피라미드

         ▲  System Tests (E2E)
        ╱ ╲    2-3개
       ╱───╲
      ╱     ╲  Integration Tests
     ╱───────╲   5-10개
    ╱         ╲
   ╱───────────╲  Unit Tests
  ╱─────────────╲  20-30개
```

### 6.2 필수 테스트 케이스

| 영역 | 테스트 | 우선순위 |
|-----|-------|---------|
| Model | age 범위 검증 (5-30) | P0 |
| Model | grade 자동 계산 | P0 |
| Service | API 재시도 로직 | P0 |
| Controller | 유효한 데이터로 생성 | P0 |
| Job | 성공/실패 상태 전이 | P0 |
| System | 전체 예측 플로우 | P0 |

### 6.3 테스트 커버리지 목표

| 영역 | 목표 |
|-----|-----|
| Models | 95% |
| Controllers | 90% |
| Services | 95% |
| Jobs | 90% |
| **전체** | **90%** |

> 📎 **상세 TDD 가이드**: [7_tdd_implementation.md](./7_tdd_implementation.md)

### 6.4 리스크 관리

| 리스크 | 확률 | 영향 | 완화 방안 |
|-------|-----|-----|---------|
| OpenAI API 장애 | 중 | 높음 | 재시도 3회 + 에러 페이지 |
| API 응답 지연 | 높음 | 중간 | 타임아웃 30초 + 로딩 UX |
| 잘못된 JSON | 중 | 중간 | 파싱 에러 핸들링 |
| 악성 파일 업로드 | 중 | 높음 | 파일 타입 화이트리스트 |

---

## 7. 참고 문서

### 프로젝트 문서

| 문서 | 설명 | 경로 |
|-----|-----|-----|
| 컨텍스트 | 프로젝트 배경, 기술 스택, 비즈니스 컨텍스트 | [1_get_context.md](./1_get_context.md) |
| 요구사항 | FR/NFR, 등급 시스템, 카테고리 | [2_define_requirements.md](./2_define_requirements.md) |
| UX 설계 | 사용자 여정, 와이어프레임, 인터랙션 | [3_define_ux.md](./3_define_ux.md) |
| 의존성 | Gems, 컴포넌트, API, 환경 변수 | [4_analyze_dependencies.md](./4_analyze_dependencies.md) |
| 구현 계획 | Phase별 계획, 코드 예시 | [5_create_implementation_plan.md](./5_create_implementation_plan.md) |
| 데이터플로우 | 데이터 흐름, 리스크 분석 | [6_define_dataflow_and_risk.md](./6_define_dataflow_and_risk.md) |
| TDD | 테스트 전략, 테스트 코드 | [7_tdd_implementation.md](./7_tdd_implementation.md) |

### 외부 참고

| 항목 | 링크 |
|-----|-----|
| OpenAI Vision API | https://platform.openai.com/docs/guides/vision |
| ruby-openai gem | https://github.com/alexrudall/ruby-openai |
| html2canvas | https://html2canvas.hertzen.com/ |
| Rails 8 Guide | https://guides.rubyonrails.org/ |
| Hotwire | https://hotwired.dev/ |

---

## 빠른 시작

```bash
# 1. 의존성 설치
bundle install

# 2. 환경 변수 설정
rails credentials:edit
# openai:
#   api_key: sk-xxx

# 3. DB 설정
rails db:create db:migrate

# 4. 서버 실행
./bin/dev

# 5. 접속
open http://localhost:5000
```

---

## 구현 체크리스트

### MVP 완성 기준

- [ ] Phase 1: 기반 구축 완료
- [ ] Phase 2: 핵심 기능 완료
- [ ] Phase 3: 결과 & 공유 완료
- [ ] 테스트 커버리지 90% 달성
- [ ] 모바일 반응형 검증
- [ ] 성능 목표 달성 (LCP < 1초)

---

*이 문서는 7개의 상세 문서와 함께 사용됩니다. 각 섹션의 상세 내용은 참조된 문서를 확인하세요.*
