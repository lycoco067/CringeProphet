# 4. 의존성 분석 (Dependencies)

## 외부 의존성

### Ruby Gems

| Gem | 버전 | 용도 | 상태 |
|-----|-----|-----|-----|
| `rails` | 8.1.1 | 웹 프레임워크 | ✅ 설치됨 |
| `ruby-openai` | latest | GPT-4 Vision API | 🔲 설치 필요 |
| `image_processing` | latest | 이미지 리사이징 | 🔲 확인 필요 |
| `devise` | latest | 사용자 인증 (관리자) | 🔲 설치 필요 |
| `resend` | latest | 메일 발송 | 🔲 설치 필요 |
| `exception_notification` | latest | 에러 알림 | 🔲 설치 필요 |

### JavaScript (CDN)

| 패키지 | 용도 | 로드 방식 |
|-------|-----|---------|
| `html2canvas` | 결과 카드 이미지 변환 | CDN |
| `tabler-icons` | 아이콘 | CDN |

---

## 내부 의존성

### 컴포넌트 의존성 맵

```
organisms/
├── _upload_form.html.erb
│   ├── molecules/_file_uploader.html.erb
│   ├── molecules/_age_selector.html.erb
│   ├── molecules/_step_indicator.html.erb
│   └── atoms/_button.html.erb
│
├── _loading_screen.html.erb
│   ├── molecules/_loading_message.html.erb
│   ├── atoms/_spinner.html.erb
│   └── atoms/_progress_bar.html.erb
│
├── _result_card.html.erb
│   ├── molecules/_result_item.html.erb
│   ├── atoms/_badge.html.erb
│   └── atoms/_typography.html.erb
│
├── _share_section.html.erb
│   ├── molecules/_share_button_group.html.erb
│   └── atoms/_button.html.erb
│
└── _hero_section.html.erb
    ├── molecules/_social_proof.html.erb
    └── atoms/_button.html.erb
```

### Stimulus 컨트롤러 의존성

| 컨트롤러 | 용도 | 의존성 |
|---------|-----|--------|
| `upload_controller.js` | 파일 업로드 처리 | Turbo |
| `slider_controller.js` | 나이 슬라이더 | - |
| `country_selector_controller.js` | 나라 선택 | - |
| `loading_controller.js` | 로딩 상태 관리 | - |
| `result_card_controller.js` | 결과 카드 | html2canvas |
| `share_controller.js` | SNS 공유 | html2canvas, Web Share API |

---

## 모델 의존성

### Prediction 모델

```ruby
# app/models/prediction.rb

class Prediction < ApplicationRecord
  # ActiveStorage
  has_one_attached :image

  # Validations
  validates :age, presence: true, inclusion: { in: 5..30 }
  validates :country, presence: true
  validates :image, presence: true

  # Enums (Rails 8 문법)
  enum :status, { pending: 0, processing: 1, completed: 2, failed: 3 }
  enum :grade, { c_grade: 0, b_grade: 1, a_grade: 2, s_grade: 3, sss_grade: 4 }

  # Callbacks
  after_create :enqueue_prediction_job
end
```

### 모델 관계도

```
Prediction
├── image (ActiveStorage::Attachment)
├── age (integer)
├── country (string)
├── birth_year (integer, calculated)
├── result_text (text, JSON)
├── cringe_score (integer)
├── grade (enum)
├── status (enum)
├── locale (string)
└── timestamps
```

---

## API 의존성

### OpenAI GPT-4 Vision

**엔드포인트**: `https://api.openai.com/v1/chat/completions`

**필요 설정**:
```ruby
# config/initializers/openai.rb
OpenAI.configure do |config|
  config.access_token = Rails.application.credentials.openai[:api_key]
end
```

**요청 형식**:
```json
{
  "model": "gpt-4-vision-preview",
  "messages": [
    {
      "role": "user",
      "content": [
        { "type": "text", "text": "프롬프트..." },
        { "type": "image_url", "image_url": { "url": "base64_image" } }
      ]
    }
  ],
  "max_tokens": 1000
}
```

---

## 환경 변수 의존성

| 변수명 | 용도 | 필수 |
|-------|-----|-----|
| `OPENAI_API_KEY` | GPT-4 Vision API | ✅ |
| `RESEND_API_KEY` | 이메일 발송 | ✅ |
| `RAILS_MASTER_KEY` | Credentials 복호화 | ✅ |
| `DATABASE_URL` | DB 연결 (프로덕션) | 프로덕션만 |

---

## 파일 시스템 의존성

### ActiveStorage 설정

```yaml
# config/storage.yml
local:
  service: Disk
  root: <%= Rails.root.join("storage") %>

production:
  service: Disk  # 또는 S3
  root: <%= Rails.root.join("storage") %>
```

### 필요 디렉토리

```
storage/
├── development/
├── test/
└── production/
```

---

## 빌드 의존성

### 필수 빌드 도구

| 도구 | 버전 | 용도 |
|-----|-----|-----|
| Ruby | 3.3.10 | 런타임 |
| Bundler | 2.x | Gem 관리 |
| Node.js | 20.x | Tailwind CLI |
| libvips | latest | 이미지 처리 |

### 시스템 패키지 (macOS)

```bash
brew install vips
brew install imagemagick
```

---

## 의존성 설치 순서

```bash
# 1. Ruby gems
bundle install

# 2. 환경 변수 설정
rails credentials:edit

# 3. 데이터베이스 설정
rails db:create db:migrate

# 4. Tailwind CSS 빌드
rails tailwindcss:build

# 5. 서버 실행
./bin/dev
```

---

## 위험 의존성 체크리스트

| 위험 | 영향도 | 완화 방안 |
|-----|-------|---------|
| OpenAI API 장애 | 높음 | 에러 핸들링 + 재시도 로직 |
| 이미지 처리 실패 | 중간 | 파일 타입/크기 사전 검증 |
| Tailwind 빌드 실패 | 낮음 | 사전 빌드된 CSS 폴백 |
| ActiveStorage 용량 | 중간 | 이미지 리사이징 + 주기적 정리 |
