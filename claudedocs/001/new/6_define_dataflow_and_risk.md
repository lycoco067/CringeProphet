# 6. 데이터 플로우 및 리스크 분석

## 데이터 플로우

### 전체 흐름도

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           사용자 디바이스                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  [1. 사진 선택]     [2. 나이 입력]     [3. 나라 선택]     [4. 제출]      │
│       │                  │                  │                │          │
│       ▼                  ▼                  ▼                ▼          │
│  ┌─────────────────────────────────────────────────────────────┐        │
│  │                    FormData (multipart)                      │        │
│  │  { image: File, age: 14, country: "korea" }                 │        │
│  └─────────────────────────────────────────────────────────────┘        │
│                                    │                                     │
└────────────────────────────────────┼─────────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                           Rails Server                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  [PredictionsController#create]                                          │
│       │                                                                  │
│       ├──► [1] 이미지 검증 (타입, 크기)                                   │
│       ├──► [2] ActiveStorage에 저장                                      │
│       ├──► [3] Prediction 레코드 생성 (status: pending)                  │
│       ├──► [4] PredictionJob 큐잉                                        │
│       └──► [5] 결과 페이지로 리다이렉트                                   │
│                                                                          │
│  [PredictionJob#perform]                                                 │
│       │                                                                  │
│       ├──► [1] status: processing 업데이트                               │
│       ├──► [2] 이미지 → Base64 변환                                      │
│       ├──► [3] GPT-4 Vision API 호출                                     │
│       ├──► [4] 응답 파싱                                                 │
│       ├──► [5] result_text, cringe_score 저장                            │
│       └──► [6] status: completed 업데이트                                │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
                                     │
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                           OpenAI API                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  Request:                                                                │
│  ┌─────────────────────────────────────────────────────────────┐        │
│  │ POST /v1/chat/completions                                    │        │
│  │ {                                                            │        │
│  │   "model": "gpt-4-vision-preview",                          │        │
│  │   "messages": [{                                            │        │
│  │     "content": [                                            │        │
│  │       { "type": "text", "text": "프롬프트..." },             │        │
│  │       { "type": "image_url", "image_url": "base64..." }     │        │
│  │     ]                                                       │        │
│  │   }]                                                        │        │
│  │ }                                                           │        │
│  └─────────────────────────────────────────────────────────────┘        │
│                                                                          │
│  Response:                                                               │
│  ┌─────────────────────────────────────────────────────────────┐        │
│  │ {                                                            │        │
│  │   "intro": "14살의 당신...",                                 │        │
│  │   "predictions": ["흑역사1", "흑역사2", ...],                │        │
│  │   "score": 847,                                             │        │
│  │   "closing": "뼈때리는 한마디"                               │        │
│  │ }                                                           │        │
│  └─────────────────────────────────────────────────────────────┘        │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### 상태 전이도

```
         create
    ────────────►  PENDING
                      │
                      │ job start
                      ▼
               PROCESSING
                   │   │
        success    │   │  failure
                   ▼   ▼
             COMPLETED  FAILED
                   │      │
                   │      │ retry
                   │      └──► PENDING
                   │
                   ▼
              [결과 표시]
```

---

## 데이터 모델 상세

### Prediction 테이블

| 컬럼 | 타입 | 설명 | 제약 |
|-----|-----|-----|-----|
| id | bigint | PK | auto |
| age | integer | 사진 속 나이 | 5-30, not null |
| country | string | 나라 코드 | not null |
| birth_year | integer | 계산된 출생년도 | |
| result_text | text | GPT 응답 JSON | |
| cringe_score | integer | 민망 점수 | 0-1000 |
| status | integer | 처리 상태 | enum |
| grade | integer | 등급 | enum |
| locale | string | 언어 설정 | |
| created_at | datetime | 생성일 | |
| updated_at | datetime | 수정일 | |

### ActiveStorage 테이블

```
active_storage_blobs
├── key (업로드 파일 키)
├── filename (원본 파일명)
├── content_type (MIME 타입)
├── byte_size (파일 크기)
└── checksum (MD5)

active_storage_attachments
├── name (연결명: "image")
├── record_type ("Prediction")
├── record_id (prediction.id)
└── blob_id
```

---

## 리스크 분석

### 기술적 리스크

| 리스크 | 확률 | 영향 | 완화 방안 |
|-------|-----|-----|---------|
| **OpenAI API 장애** | 중 | 높음 | 재시도 로직 + 에러 페이지 + 사용자 알림 |
| **API 응답 지연** | 높음 | 중간 | 타임아웃 설정 (30초) + 로딩 UX 개선 |
| **API 비용 초과** | 낮음 | 높음 | 일일 사용량 모니터링 + 제한 설정 |
| **잘못된 JSON 응답** | 중 | 중간 | JSON 파싱 에러 핸들링 + 폴백 응답 |
| **이미지 처리 실패** | 낮음 | 중간 | 파일 타입/크기 사전 검증 |
| **DB 용량 초과** | 낮음 | 높음 | 오래된 이미지 자동 삭제 정책 |

### 보안 리스크

| 리스크 | 확률 | 영향 | 완화 방안 |
|-------|-----|-----|---------|
| **악성 파일 업로드** | 중 | 높음 | 파일 타입 화이트리스트 + 확장자 검증 |
| **XSS 공격** | 낮음 | 높음 | GPT 응답 이스케이프 처리 |
| **과도한 API 호출** | 중 | 중간 | Rate limiting (IP당 10회/시간) |
| **민감 정보 노출** | 낮음 | 높음 | 업로드 이미지 30일 후 자동 삭제 |

### 비즈니스 리스크

| 리스크 | 확률 | 영향 | 완화 방안 |
|-------|-----|-----|---------|
| **부적절한 콘텐츠** | 중 | 높음 | GPT 프롬프트에 가이드라인 명시 |
| **저작권 이슈** | 낮음 | 중간 | 사용자 약관에 책임 조항 |
| **사용자 불만** | 중 | 중간 | 재시도 기능 + 피드백 채널 |

---

## 에러 핸들링 전략

### API 에러

```ruby
# app/services/cringe_predictor.rb

class CringePredictor
  MAX_RETRIES = 3
  TIMEOUT = 30.seconds

  def call
    retries = 0
    begin
      response = client.chat(parameters: build_params)
      parse_response(response)
    rescue Faraday::TimeoutError, OpenAI::Error => e
      retries += 1
      if retries < MAX_RETRIES
        sleep(2 ** retries)  # 지수 백오프
        retry
      else
        raise PredictionError, "API 호출 실패: #{e.message}"
      end
    end
  end
end
```

### Job 에러

```ruby
# app/jobs/prediction_job.rb

class PredictionJob < ApplicationJob
  retry_on PredictionError, wait: :polynomially_longer, attempts: 3
  discard_on ActiveRecord::RecordNotFound

  def perform(prediction_id)
    prediction = Prediction.find(prediction_id)
    # ...
  rescue PredictionError => e
    prediction.update!(status: :failed)
    ExceptionNotifier.notify_exception(e)
    raise  # Solid Queue가 재시도
  end
end
```

### 클라이언트 에러

```javascript
// Stimulus controller

async submit(event) {
  try {
    const response = await fetch(...)
    if (!response.ok) throw new Error("서버 오류")
  } catch (error) {
    this.showError("잠시 후 다시 시도해주세요")
  }
}
```

---

## 모니터링 계획

### 핵심 메트릭

| 메트릭 | 목표 | 알림 임계값 |
|-------|-----|-----------|
| API 응답 시간 | < 5초 | > 10초 |
| 에러율 | < 1% | > 5% |
| 일일 예측 수 | - | > 1000 (비용 알림) |
| DB 용량 | - | > 80% |

### 로깅 전략

```ruby
# config/environments/production.rb

config.log_level = :info
config.log_tags = [:request_id]

# 구조화된 로깅
Rails.logger.info({
  event: "prediction_completed",
  prediction_id: prediction.id,
  duration_ms: elapsed,
  score: prediction.cringe_score
}.to_json)
```

### 알림 설정

```ruby
# config/initializers/exception_notification.rb

Rails.application.config.middleware.use ExceptionNotification::Rack,
  email: {
    email_prefix: "[Cringe Prophet Error] ",
    sender_address: %{"Error" <error@cringeprophet.com>},
    exception_recipients: %w[to.flyingmate@gmail.com]
  }
```
