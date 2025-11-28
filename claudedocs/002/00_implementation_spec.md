# 흑역사 예언자 - 학교 바이럴 기능 구현 기획서

> **Version**: 1.0
> **Date**: 2024-01
> **Status**: Ready for Implementation

---

## 목차

1. [프로젝트 개요](#1-프로젝트-개요)
2. [핵심 요구사항](#2-핵심-요구사항)
3. [UX/UI 설계](#3-uxui-설계)
4. [기술 아키텍처](#4-기술-아키텍처)
5. [구현 로드맵](#5-구현-로드맵)
6. [데이터 흐름 & 리스크](#6-데이터-흐름--리스크)
7. [테스트 전략](#7-테스트-전략)
8. [체크리스트](#8-체크리스트)

---

## 1. 프로젝트 개요

> 📄 상세: [1_get_context.md](./1_get_context.md)

### 1.1 목표
Gas 앱에서 영감을 받은 **학교 기반 바이럴 커뮤니티** 구축. 10-20대 타겟.

### 1.2 핵심 기능 요약

| 기능 | 설명 | 바이럴 포인트 |
|------|------|--------------|
| **4탭 랭킹** | 추천/학교별/흑역사TOP/학교전 | 경쟁심리 |
| **학교 인증** | 초대코드 + SMS 하이브리드 | FOMO |
| **좋아요/댓글** | 실시간 소셜 기능 | 참여 유도 |
| **사진 블러** | $4.99 결제로 해제 | 호기심 수익화 |

### 1.3 현재 시스템 상태

```
✅ 있음: Rails 8.1, Hotwire, Tailwind, GPT-4 Vision, 컴포넌트 시스템
❌ 없음: User/인증, 학교 데이터, 좋아요, 댓글, 결제, 랭킹
```

### 1.4 성공 지표 (KPI)

| 지표 | 목표값 |
|------|--------|
| 바이럴 계수 (K-factor) | > 1.5 |
| 학교당 평균 가입자 | > 30명 |
| 초대 코드 사용률 | > 70% |
| 사진 잠금해제 전환율 | > 5% |

---

## 2. 핵심 요구사항

> 📄 상세: [2_define_requirements.md](./2_define_requirements.md)

### 2.1 기능 요구사항 (MVP)

#### P0 - 필수 (Phase 1-3)
| ID | 기능 | 설명 |
|----|------|------|
| FR-001 | Devise 인증 | 이메일/비밀번호 회원가입 |
| FR-002 | 학교 인증 | 초대코드로 학교 인증 |
| FR-003 | 4탭 랭킹 | 추천/학교별/흑역사TOP/학교전 |
| FR-004 | 좋아요 | 실시간 토글, 카운트 |
| FR-005 | 블러 처리 | 사진 "?" 표시 |

#### P1 - 중요 (Phase 4-6)
| ID | 기능 | 설명 |
|----|------|------|
| FR-006 | SMS 인증 | Twilio 연동 |
| FR-007 | 댓글 | 대댓글, 익명 옵션 |
| FR-008 | 결제 | Stripe $4.99 |
| FR-009 | 어드민 | 연예인 콘텐츠, 신고 관리 |

### 2.2 데이터 모델 요약

```
User ─┬─ belongs_to: School
      ├─ has_many: Predictions, Likes, Comments
      └─ fields: name, phone, school_verified_at, invite_code

School ─┬─ has_many: Users
        └─ fields: name, region, total_likes_count, invite_code

Prediction ─┬─ belongs_to: User (optional)
            ├─ has_many: Likes, Comments
            └─ fields: is_public, likes_count, is_celebrity

Like ─── unique: [user_id, prediction_id]

Comment ─┬─ belongs_to: parent (self-referential)
         └─ fields: content, is_anonymous
```

---

## 3. UX/UI 설계

> 📄 상세: [3_define_ux.md](./3_define_ux.md)

### 3.1 레이아웃 구조

**데스크톱 (2-Column):**
```
┌────────────────────────────────────────────────────────────┐
│  Header (로고 + 탭 + 유저)                                  │
├────────────────────────────────┬───────────────────────────┤
│   Main Content (70%)           │   Secondary Panel (30%)   │
│   - 결과 카드 피드             │   - 실시간 랭킹 TOP 5     │
│   - 무한 스크롤               │   - 학교전 현황           │
│                                │   - 오늘의 급상승         │
└────────────────────────────────┴───────────────────────────┘
```

**모바일 (1-Column):**
```
┌─────────────────────────────┐
│  Header                     │
├─────────────────────────────┤
│  Tab Navigation             │
├─────────────────────────────┤
│  Main Content               │
├─────────────────────────────┤
│  🏆 Mini Ranking Bar (고정) │
└─────────────────────────────┘
```

### 3.2 핵심 UX 플로우

#### Flow 1: 학교 인증
```
홈 → 학교별 클릭 → 인증 필요! →
지역 선택 → 학교 선택 → [초대코드/SMS] →
실명 입력 → 완료 🎉
```

#### Flow 2: 좋아요
```
❤️ 클릭 → Turbo Stream → 카운트 +1 → 하트 애니메이션
```

#### Flow 3: 사진 해제
```
블러 카드 클릭 → 상세 모달 → "$4.99로 보기" →
Stripe 결제 → 사진 공개 (영구)
```

### 3.3 핵심 컴포넌트

| 컴포넌트 | 위치 | 용도 |
|----------|------|------|
| `_tab_navigation` | organisms | 4탭 네비게이션 |
| `_ranking_item` | molecules | 랭킹 카드 (블러 포함) |
| `_secondary_panel` | organisms | 사이드바 랭킹 |
| `_blurred_photo` | molecules | 블러 이미지 + ? |
| `_mini_ranking_bar` | molecules | 모바일 하단 바 |

---

## 4. 기술 아키텍처

> 📄 상세: [4_analyze_dependencies.md](./4_analyze_dependencies.md)

### 4.1 신규 Gem 추가

```ruby
# Gemfile 추가
gem 'devise', '~> 4.9'           # 인증
gem 'twilio-ruby', '~> 6.0'      # SMS
gem 'stripe', '~> 10.0'          # 결제
gem 'counter_culture', '~> 3.5'  # 카운터 캐시
gem 'pagy', '~> 6.0'             # 페이지네이션
gem 'rack-attack', '~> 6.7'      # Rate Limiting
```

### 4.2 모델 관계도

```
User
├── belongs_to :school (optional)
├── has_many :predictions
├── has_many :likes
├── has_many :comments
└── has_many :photo_unlocks

School
├── has_many :users
└── counter_cache: total_likes_count

Prediction
├── belongs_to :user (optional)
├── has_many :likes (counter_cache)
└── has_many :comments

Like ─── validates uniqueness [user, prediction]
Comment ─── belongs_to :parent (1-depth reply)
Report ─── polymorphic: Comment/Prediction
```

### 4.3 컨트롤러 구조

```ruby
ApplicationController
├── Devise Controllers (커스텀)
├── AuthenticatedController
│   ├── SchoolVerificationsController
│   ├── LikesController
│   └── CommentsController
├── SchoolVerifiedController
│   ├── RankingsController
│   └── SchoolsController
└── Admin::BaseController
    ├── CelebritiesController
    └── ReportsController
```

### 4.4 Stimulus 컨트롤러

```
app/javascript/controllers/
├── tab_controller.js              # 탭 전환
├── like_controller.js             # 좋아요 토글
├── comment_controller.js          # 댓글 CRUD
├── school_verification_controller.js  # 인증 폼
├── infinite_scroll_controller.js  # 무한 스크롤
├── secondary_panel_controller.js  # 모바일 패널 토글
└── payment_controller.js          # Stripe Elements
```

### 4.5 마이그레이션 순서

```
1. devise_create_users
2. create_schools
3. add_school_to_users
4. add_user_fields_to_predictions
5. create_likes
6. create_comments
7. create_comment_likes
8. create_reports
9. create_photo_unlocks
10. add_school_ranking_fields
```

### 4.6 환경 변수

```bash
# .env
DEVISE_SECRET_KEY=...
TWILIO_ACCOUNT_SID=...
TWILIO_AUTH_TOKEN=...
TWILIO_PHONE_NUMBER=...
STRIPE_PUBLISHABLE_KEY=...
STRIPE_SECRET_KEY=...
STRIPE_WEBHOOK_SECRET=...
```

---

## 5. 구현 로드맵

> 📄 상세: [5_create_implementation_plan.md](./5_create_implementation_plan.md)

### 5.1 전체 타임라인

```
Phase 1 ──▶ Phase 2 ──▶ Phase 3 ──▶ Phase 4 ──▶ Phase 5 ──▶ Phase 6 ──▶ Phase 7
인증 기반    랭킹 시스템   레이아웃    소셜 기능    SMS 인증    결제 시스템   어드민
(2-3일)     (2일)        (2-3일)    (2일)       (1일)       (2일)        (1-2일)

───────────────────────────────────────────────────────────────────────────────▶
                            총 예상: 12-15일
```

### 5.2 Phase별 상세

#### Phase 1: 인증 기반 (2-3일)
```
□ Devise 설치 및 User 모델
□ 로그인/회원가입 UI (shadcn 스타일)
□ School 모델 및 시드 데이터 (50개+)
□ 학교 인증 플로우 (초대코드)
```

**핵심 코드:**
```ruby
# User 모델
class User < ApplicationRecord
  devise :database_authenticatable, :registerable
  belongs_to :school, optional: true
  before_create :generate_invite_code

  def school_verified?
    school_verified_at.present?
  end
end

# 학교 인증
class SchoolVerificationsController < ApplicationController
  def create
    if valid_invite_code?(params[:invite_code])
      current_user.update!(school: @school, school_verified_at: Time.current)
      redirect_to school_path(@school)
    end
  end
end
```

#### Phase 2: 랭킹 시스템 (2일)
```
□ Like 모델 및 counter_cache
□ Prediction 확장 (is_public, likes_count)
□ 학교별 랭킹 페이지
□ 블러 처리 컴포넌트
```

**핵심 코드:**
```ruby
# Like with counter_cache
class Like < ApplicationRecord
  belongs_to :prediction, counter_cache: true
  validates :user_id, uniqueness: { scope: :prediction_id }

  after_save :update_school_likes
end

# 블러 처리
<% if can_view_photo?(prediction) %>
  <%= image_tag prediction.image %>
<% else %>
  <div class="blur-xl">?</div>
<% end %>
```

#### Phase 3: 레이아웃 & 탭 UI (2-3일)
```
□ 2-Column 레이아웃 (데스크톱)
□ 1-Column + Mini Bar (모바일)
□ 4탭 네비게이션
□ Secondary Panel
□ 학교전 페이지 (주간/월간 리셋)
□ 흑역사 TOP (등급/기간 필터)
```

#### Phase 4: 소셜 기능 (2일)
```
□ Comment 모델 (대댓글 1-depth)
□ 댓글 UI (Turbo Stream)
□ 익명/실명 토글
□ Report 모델 (신고)
```

#### Phase 5: SMS 인증 (1일)
```
□ Twilio 연동
□ SmsVerificationService
□ 인증코드 발송/검증
```

#### Phase 6: 결제 시스템 (2일)
```
□ Stripe Elements 연동
□ PhotoUnlock 모델
□ 웹훅 처리
□ 결제 후 블러 해제
```

#### Phase 7: 어드민 (1-2일)
```
□ 연예인 콘텐츠 업로드 (is_celebrity)
□ 학교 관리 (CRUD)
□ 신고 관리 (승인/거절)
```

### 5.3 라우팅

```ruby
Rails.application.routes.draw do
  devise_for :users

  # 학교 인증
  resource :school_verification, only: [:new, :create]

  # 4탭 랭킹
  get 'recommendations', to: 'rankings#recommendations'
  get 'my_school', to: 'rankings#my_school'
  get 'cringe_top', to: 'rankings#cringe_top'
  get 'school_battle', to: 'rankings#school_battle'

  # 소셜
  resources :likes, only: [] do
    post :toggle, on: :collection
  end
  resources :comments, only: [:create, :destroy]
  resources :reports, only: [:create]

  # 결제
  resources :photo_unlocks, only: [:create]

  # 어드민
  namespace :admin do
    resources :celebrities
    resources :schools
    resources :reports
  end
end
```

---

## 6. 데이터 흐름 & 리스크

> 📄 상세: [6_define_dataflow_and_risk.md](./6_define_dataflow_and_risk.md)

### 6.1 주요 데이터 흐름

#### 학교 인증 흐름
```
User Input → 지역 필터 → 학교 선택 → 인증방식 →
초대코드 검증 or SMS 검증 → User 업데이트 → 리다이렉트
```

#### 좋아요 흐름
```
Click → POST /likes/toggle → Like create/destroy →
Counter update (Prediction + School) → Turbo Stream → UI Update
```

#### 랭킹 흐름
```
Request → Cache Check → (Miss: DB Query → Cache Set) →
Render with Data
```

### 6.2 리스크 매트릭스

| 리스크 | 확률 | 영향 | 대응 |
|--------|------|------|------|
| **동시성 이슈** | 중 | 높 | DB 레벨 `count = count + 1` |
| **N+1 쿼리** | 높 | 중 | `includes()` + Counter Cache |
| **초대코드 유출** | 높 | 중 | 사용 횟수 제한, 주기적 갱신 |
| **좋아요 어뷰징** | 높 | 중 | Rate limiting, 학교당 제한 |
| **부적절 콘텐츠** | 중 | 높 | 신고 기능, 빠른 삭제 |
| **바이럴 실패** | 중 | 높 | A/B 테스트, 공유 UX 최적화 |

### 6.3 성능 최적화

```ruby
# Counter Cache
class Like < ApplicationRecord
  belongs_to :prediction, counter_cache: true
end

# 캐싱
def school_rankings
  Rails.cache.fetch('school_rankings', expires_in: 5.minutes) do
    School.ranked.limit(10).to_a
  end
end

# Rate Limiting
Rack::Attack.throttle('likes/user', limit: 100, period: 1.hour) do |req|
  req.env['warden'].user&.id if req.path.include?('/likes')
end
```

---

## 7. 테스트 전략

> 📄 상세: [7_tdd_implementation.md](./7_tdd_implementation.md)

### 7.1 테스트 피라미드

```
          E2E (10%)
       ┌──────────────┐
       │ System Tests │
       └──────────────┘
    Integration (20%)
  ┌────────────────────────┐
  │  Controller Tests      │
  └────────────────────────┘
       Unit (70%)
┌────────────────────────────────┐
│  Model  │  Service  │  Helper  │
└────────────────────────────────┘
```

### 7.2 핵심 테스트 케이스

#### 모델 테스트
```ruby
# User
test "generates invite code on create"
test "school_verified? returns correctly"

# Like
test "prevents duplicate likes"
test "increments/decrements counter cache"
test "updates school total_likes_count"

# School
test "by_region scope filters correctly"
test "ranked scope orders by likes"
```

#### 컨트롤러 테스트
```ruby
# SchoolVerificationsController
test "creates verification with valid code"
test "rejects invalid code"

# LikesController
test "toggle creates/destroys like"
test "requires school verification"
test "returns turbo_stream"
```

#### 시스템 테스트
```ruby
test "user can navigate between tabs"
test "user can like a prediction"
test "secondary panel shows rankings"
```

### 7.3 테스트 명령어

```bash
bin/rails test                    # 전체
bin/rails test test/models/       # 모델만
bin/rails test:system             # E2E
COVERAGE=true bin/rails test      # 커버리지
```

---

## 8. 체크리스트

### Phase 1 체크리스트
- [ ] `bundle add devise`
- [ ] `rails generate devise:install`
- [ ] `rails generate devise User`
- [ ] User 커스텀 필드 마이그레이션
- [ ] School 모델 생성
- [ ] 학교 시드 데이터 (50개+)
- [ ] 로그인/회원가입 UI (shadcn)
- [ ] SchoolVerificationsController
- [ ] 학교 인증 뷰

### Phase 2 체크리스트
- [ ] Like 모델 생성
- [ ] Prediction 확장 마이그레이션
- [ ] LikesController#toggle
- [ ] `_blurred_photo` 컴포넌트
- [ ] `_ranking_item` 컴포넌트
- [ ] 학교별 랭킹 페이지

### Phase 3 체크리스트
- [ ] 2-Column 레이아웃
- [ ] `_tab_navigation` 컴포넌트
- [ ] `_secondary_panel` 컴포넌트
- [ ] 모바일 `_mini_ranking_bar`
- [ ] RankingsController (4개 액션)
- [ ] 흑역사 TOP 필터 (등급/기간)
- [ ] 학교전 페이지

### Phase 4-7 체크리스트
- [ ] Comment 모델
- [ ] 댓글 UI (Turbo Stream)
- [ ] Report 모델
- [ ] Twilio 연동
- [ ] Stripe 연동
- [ ] PhotoUnlock 모델
- [ ] Admin 컨트롤러

---

## 참조 문서

| 문서 | 내용 |
|------|------|
| [1_get_context.md](./1_get_context.md) | 프로젝트 컨텍스트, KPI |
| [2_define_requirements.md](./2_define_requirements.md) | 기능/비기능 요구사항 |
| [3_define_ux.md](./3_define_ux.md) | UX 플로우, 컴포넌트 |
| [4_analyze_dependencies.md](./4_analyze_dependencies.md) | 기술 의존성 |
| [5_create_implementation_plan.md](./5_create_implementation_plan.md) | 상세 구현 계획 |
| [6_define_dataflow_and_risk.md](./6_define_dataflow_and_risk.md) | 데이터 흐름, 리스크 |
| [7_tdd_implementation.md](./7_tdd_implementation.md) | 테스트 전략 |

---

**Ready to implement! 🚀**
