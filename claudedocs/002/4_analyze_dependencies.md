# 4. 의존성(Dependency) 분석

## 외부 라이브러리 의존성

### 신규 추가 필요 Gems

```ruby
# Gemfile 추가 항목

# 인증
gem 'devise', '~> 4.9'

# SMS 인증
gem 'twilio-ruby', '~> 6.0'

# 결제
gem 'stripe', '~> 10.0'

# 카운터 캐시 (성능 최적화)
gem 'counter_culture', '~> 3.5'

# 페이지네이션
gem 'pagy', '~> 6.0'

# Rate Limiting
gem 'rack-attack', '~> 6.7'
```

### 기존 사용 중인 Gems
```ruby
# 이미 설치됨
gem 'ruby-openai'        # AI 예측
gem 'turbo-rails'        # 실시간 업데이트
gem 'stimulus-rails'     # JS 컨트롤러
gem 'tailwindcss-rails'  # CSS
gem 'solid_queue'        # 백그라운드 잡
gem 'propshaft'          # 에셋 파이프라인
```

---

## 내부 모듈 의존성

### 모델 의존성 그래프

```
User
├── belongs_to :school (optional: false after verification)
├── has_many :predictions
├── has_many :likes
├── has_many :comments
├── has_many :comment_likes
├── has_many :reports
└── has_many :photo_unlocks

School
├── has_many :users
├── has_many :predictions (through: users)
└── counter_cache: [:predictions_count, :total_likes_count]

Prediction
├── belongs_to :user (optional: true - 기존 호환)
├── has_many :likes (counter_cache: true)
├── has_many :comments
├── has_one_attached :image
└── delegate :school, to: :user

Like
├── belongs_to :user
├── belongs_to :prediction (counter_cache: true)
└── validates :user_id, uniqueness: { scope: :prediction_id }

Comment
├── belongs_to :user
├── belongs_to :prediction
├── belongs_to :parent (optional: true, class_name: 'Comment')
├── has_many :replies (class_name: 'Comment', foreign_key: 'parent_id')
└── has_many :comment_likes

CommentLike
├── belongs_to :user
└── belongs_to :comment (counter_cache: true)

Report
├── belongs_to :user
└── belongs_to :reportable (polymorphic: true)

PhotoUnlock
├── belongs_to :user
└── belongs_to :prediction
```

---

## 서비스 의존성

### External Services

```yaml
Twilio:
  purpose: SMS 인증
  dependency_type: optional (초대코드로 대체 가능)
  fallback: 초대 코드 전용 모드
  env_vars:
    - TWILIO_ACCOUNT_SID
    - TWILIO_AUTH_TOKEN
    - TWILIO_PHONE_NUMBER

Stripe:
  purpose: 결제 처리
  dependency_type: optional (MVP 후순위)
  fallback: 결제 기능 비활성화
  env_vars:
    - STRIPE_PUBLISHABLE_KEY
    - STRIPE_SECRET_KEY
    - STRIPE_WEBHOOK_SECRET

OpenAI (기존):
  purpose: AI 흑역사 예측
  dependency_type: required
  env_vars:
    - OPENAI_API_KEY
```

### Internal Services

```ruby
# 신규 서비스 클래스

app/services/
├── school_verification_service.rb
│   # 학교 인증 로직 (초대코드/SMS)
│
├── sms_verification_service.rb
│   # Twilio SMS 발송 및 검증
│
├── school_ranking_service.rb
│   # 학교별/학교전 랭킹 계산
│
├── like_service.rb
│   # 좋아요 토글 및 카운터 업데이트
│
├── payment_service.rb
│   # Stripe 결제 처리
│
└── weekly_reset_service.rb
    # 주간 랭킹 리셋 (Cron Job)
```

---

## 컨트롤러 의존성

```ruby
# 컨트롤러 상속 구조

ApplicationController
├── before_action :set_locale
└── helper_method :current_user

Devise::SessionsController
└── SessionsController (커스텀)

Devise::RegistrationsController
└── RegistrationsController (커스텀)

AuthenticatedController < ApplicationController
├── before_action :authenticate_user!
├── SchoolVerificationsController
├── LikesController
├── CommentsController
├── CommentLikesController
├── ReportsController
└── PhotoUnlocksController

SchoolVerifiedController < AuthenticatedController
├── before_action :require_school_verification!
├── SchoolsController
├── RankingsController
└── SchoolBattleController

Admin::BaseController < ApplicationController
├── before_action :require_admin!
├── Admin::CelebritiesController
├── Admin::SchoolsController
└── Admin::ReportsController
```

---

## JavaScript 의존성

### Stimulus Controllers

```javascript
// 신규 컨트롤러

app/javascript/controllers/
├── tab_controller.js
│   # 탭 네비게이션 (추천/학교별/흑역사TOP/학교전)
│
├── like_controller.js
│   # 좋아요 토글 (Turbo Stream)
│
├── comment_controller.js
│   # 댓글 작성/삭제
│
├── school_verification_controller.js
│   # 학교 인증 폼 (지역→학교→인증방식)
│
├── sms_verification_controller.js
│   # SMS 인증 코드 입력
│
├── infinite_scroll_controller.js
│   # 무한 스크롤 (IntersectionObserver)
│
├── secondary_panel_controller.js
│   # 사이드 패널 (모바일 토글)
│
└── payment_controller.js
    # Stripe Elements 결제 폼
```

### 기존 컨트롤러 (재사용)
```javascript
app/javascript/controllers/
├── file_upload_controller.js  # 파일 업로드
├── share_controller.js        # SNS 공유
└── loading_controller.js      # 로딩 상태
```

---

## 데이터베이스 의존성

### 마이그레이션 순서

```
1. devise_create_users
   └── User 기본 테이블

2. create_schools
   └── School 테이블

3. add_school_to_users
   └── users.school_id FK 추가

4. add_user_fields_to_predictions
   └── predictions.user_id, is_public, likes_count 추가

5. create_likes
   └── Like 테이블

6. create_comments
   └── Comment 테이블

7. create_comment_likes
   └── CommentLike 테이블

8. create_reports
   └── Report 테이블 (polymorphic)

9. create_photo_unlocks
   └── PhotoUnlock 테이블

10. add_school_ranking_fields
    └── schools.total_likes_count, weekly/monthly 추가
```

### 인덱스 의존성

```ruby
# 성능 최적화 인덱스

# users
add_index :users, :school_id
add_index :users, :email, unique: true

# schools
add_index :schools, :invite_code, unique: true
add_index :schools, :region
add_index :schools, :total_likes_count

# predictions
add_index :predictions, :user_id
add_index :predictions, [:user_id, :is_public]
add_index :predictions, :likes_count
add_index :predictions, :cringe_score

# likes
add_index :likes, [:user_id, :prediction_id], unique: true
add_index :likes, :prediction_id

# comments
add_index :comments, :prediction_id
add_index :comments, :parent_id
```

---

## 환경 변수 의존성

```bash
# .env.example

# 기존
OPENAI_API_KEY=sk-...

# 신규 - 인증
DEVISE_SECRET_KEY=...

# 신규 - SMS (선택)
TWILIO_ACCOUNT_SID=AC...
TWILIO_AUTH_TOKEN=...
TWILIO_PHONE_NUMBER=+1...

# 신규 - 결제 (선택)
STRIPE_PUBLISHABLE_KEY=pk_...
STRIPE_SECRET_KEY=sk_...
STRIPE_WEBHOOK_SECRET=whsec_...

# 신규 - 메일 (Resend)
RESEND_API_KEY=re_...
```

---

## 순환 의존성 방지

### 잠재적 순환 의존성
```
❌ User → Prediction → User (through: likes)
✅ 해결: Like 모델로 중간 테이블 분리

❌ Comment → Comment (self-referential)
✅ 해결: parent_id로 1depth만 허용, 재귀 방지
```

### 의존성 주입 패턴
```ruby
# 서비스 클래스에서 의존성 주입 사용
class SchoolRankingService
  def initialize(school:, period: :all)
    @school = school
    @period = period
  end
end

# 컨트롤러에서 호출
service = SchoolRankingService.new(school: @school, period: :weekly)
```
