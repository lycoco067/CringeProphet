# 5. 구현 계획 (Implementation Plan)

## 구현 단계 개요

```
Phase 1: 기반 구축     ──►  Phase 2: 핵심 기능   ──►  Phase 3: 결과 & 공유
[DB + 모델 + 라우팅]       [입력 + AI 분석]          [결과 카드 + SNS]
```

---

## Phase 1: 기반 구축

### 1.1 데이터베이스 설정

**파일**: `db/migrate/xxx_create_predictions.rb`

```ruby
class CreatePredictions < ActiveRecord::Migration[8.1]
  def change
    create_table :predictions do |t|
      t.integer :age, null: false
      t.string :country, null: false
      t.integer :birth_year
      t.text :result_text
      t.integer :cringe_score
      t.integer :status, default: 0
      t.integer :grade
      t.string :locale

      t.timestamps
    end

    add_index :predictions, :status
    add_index :predictions, :created_at
  end
end
```

### 1.2 모델 생성

**파일**: `app/models/prediction.rb`

```ruby
class Prediction < ApplicationRecord
  has_one_attached :image

  enum :status, { pending: 0, processing: 1, completed: 2, failed: 3 }
  enum :grade, { c_grade: 0, b_grade: 1, a_grade: 2, s_grade: 3, sss_grade: 4 }

  validates :age, presence: true, inclusion: { in: 5..30 }
  validates :country, presence: true
  validates :image, presence: true

  before_save :calculate_birth_year
  before_save :calculate_grade

  private

  def calculate_birth_year
    self.birth_year = Time.current.year - age
  end

  def calculate_grade
    return unless cringe_score
    self.grade = case cringe_score
                 when 900..1000 then :sss_grade
                 when 800..899 then :s_grade
                 when 700..799 then :a_grade
                 when 600..699 then :b_grade
                 else :c_grade
                 end
  end
end
```

### 1.3 라우팅 설정

**파일**: `config/routes.rb`

```ruby
Rails.application.routes.draw do
  root "home#index"

  get "predict", to: "predictions#new"
  post "predict", to: "predictions#create"
  get "result/:id", to: "predictions#show", as: :result

  get "styleguide", to: "styleguide#index"
end
```

### 1.4 컨트롤러 생성

**파일**: `app/controllers/predictions_controller.rb`

```ruby
class PredictionsController < ApplicationController
  def new
    @prediction = Prediction.new
  end

  def create
    @prediction = Prediction.new(prediction_params)

    if @prediction.save
      PredictionJob.perform_later(@prediction.id)
      redirect_to result_path(@prediction),
                  notice: "분석 중입니다..."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @prediction = Prediction.find(params[:id])
  end

  private

  def prediction_params
    params.require(:prediction).permit(:image, :age, :country)
  end
end
```

---

## Phase 2: 핵심 기능

### 2.1 OpenAI 서비스 클래스

**파일**: `app/services/cringe_predictor.rb`

```ruby
class CringePredictor
  PROMPT_TEMPLATE = <<~PROMPT
    너는 "흑역사 예언자" - 과거의 민망한 순간을 예측하는 유머러스한 AI야.

    [규칙]
    - 반말로 디스하되 공감가게
    - 너무 상처주지 말고 "아 맞아 ㅋㅋㅋ" 나오게
    - 그 나라의 그 시대 문화/유행 반영
    - 구체적이고 specific하게
    - 매번 다른 카테고리에서 4개 뽑기

    [사진 정보]
    - 나이: %{age}살
    - 연도: %{year}년
    - 나라: %{country}

    [출력 형식 - JSON으로 응답]
    {
      "intro": "%{age}살의 당신, 우린 다 알고 있습니다.",
      "predictions": [
        "첫번째 흑역사 2줄",
        "두번째 흑역사 2줄",
        "세번째 흑역사 2줄",
        "네번째 흑역사 2줄"
      ],
      "score": 0-1000 사이 숫자,
      "closing": "뼈때리는 한마디"
    }
  PROMPT

  def initialize(prediction)
    @prediction = prediction
  end

  def call
    response = client.chat(
      parameters: {
        model: "gpt-4-vision-preview",
        messages: build_messages,
        max_tokens: 1000
      }
    )

    parse_response(response)
  end

  private

  def client
    @client ||= OpenAI::Client.new
  end

  def build_messages
    [{
      role: "user",
      content: [
        { type: "text", text: formatted_prompt },
        { type: "image_url", image_url: { url: image_data_url } }
      ]
    }]
  end

  def formatted_prompt
    format(PROMPT_TEMPLATE,
           age: @prediction.age,
           year: @prediction.birth_year,
           country: @prediction.country)
  end

  def image_data_url
    blob = @prediction.image.blob
    base64 = Base64.strict_encode64(blob.download)
    "data:#{blob.content_type};base64,#{base64}"
  end

  def parse_response(response)
    content = response.dig("choices", 0, "message", "content")
    JSON.parse(content)
  end
end
```

### 2.2 백그라운드 잡

**파일**: `app/jobs/prediction_job.rb`

```ruby
class PredictionJob < ApplicationJob
  queue_as :default

  def perform(prediction_id)
    prediction = Prediction.find(prediction_id)
    prediction.processing!

    result = CringePredictor.new(prediction).call

    prediction.update!(
      result_text: result.to_json,
      cringe_score: result["score"],
      status: :completed
    )
  rescue StandardError => e
    prediction.failed!
    Rails.logger.error("Prediction failed: #{e.message}")
    raise
  end
end
```

### 2.3 입력 폼 뷰

**파일**: `app/views/predictions/new.html.erb`

```erb
<div class="min-h-screen flex flex-col items-center justify-center p-4">
  <%= form_with model: @prediction, url: predict_path,
                data: { controller: "upload" } do |f| %>

    <!-- Step Indicator -->
    <%= render "components/molecules/step_indicator",
               current: 1, total: 3 %>

    <!-- File Uploader -->
    <%= render "components/molecules/file_uploader",
               form: f, field: :image %>

    <!-- Age Selector -->
    <%= render "components/molecules/age_selector",
               form: f, field: :age %>

    <!-- Country Selector -->
    <div class="grid grid-cols-3 gap-3 mt-6">
      <% countries.each do |country| %>
        <%= render "components/atoms/button",
                   text: country[:name],
                   icon: country[:flag],
                   variant: "outline" %>
      <% end %>
    </div>

    <!-- Submit -->
    <%= render "components/atoms/button",
               text: "🔮 예측하기",
               type: "submit",
               variant: "primary",
               class: "w-full mt-8" %>
  <% end %>
</div>
```

---

## Phase 3: 결과 & 공유

### 3.1 결과 페이지 뷰

**파일**: `app/views/predictions/show.html.erb`

```erb
<div class="min-h-screen flex flex-col items-center p-4"
     data-controller="result-card">

  <% if @prediction.completed? %>
    <!-- Result Card -->
    <%= render "components/organisms/result_card",
               prediction: @prediction %>

    <!-- Share Section -->
    <%= render "components/organisms/share_section",
               prediction: @prediction %>

  <% elsif @prediction.processing? %>
    <!-- Loading Screen -->
    <%= render "components/organisms/loading_screen" %>

    <!-- Turbo Stream으로 상태 폴링 -->
    <%= turbo_stream_from @prediction %>

  <% else %>
    <!-- Error/Retry -->
    <%= render "components/organisms/retry_prompt",
               prediction: @prediction %>
  <% end %>
</div>
```

### 3.2 공유 기능 (Stimulus)

**파일**: `app/javascript/controllers/share_controller.js`

```javascript
import { Controller } from "@hotwired/stimulus"
import html2canvas from "html2canvas"

export default class extends Controller {
  static targets = ["card"]

  async download() {
    const canvas = await html2canvas(this.cardTarget)
    const link = document.createElement("a")
    link.download = "cringe-result.png"
    link.href = canvas.toDataURL()
    link.click()
  }

  async share() {
    const canvas = await html2canvas(this.cardTarget)
    const blob = await new Promise(r => canvas.toBlob(r))

    if (navigator.share) {
      await navigator.share({
        title: "흑역사 예언자 결과",
        text: "내 흑역사 점수는?",
        url: window.location.href,
        files: [new File([blob], "result.png", { type: "image/png" })]
      })
    } else {
      // 폴백: URL 복사
      await navigator.clipboard.writeText(window.location.href)
      alert("링크가 복사되었습니다!")
    }
  }

  copyLink() {
    navigator.clipboard.writeText(window.location.href)
    alert("링크가 복사되었습니다!")
  }
}
```

---

## 구현 체크리스트

### Phase 1: 기반 구축
- [ ] Prediction 모델 마이그레이션
- [ ] ActiveStorage 설정
- [ ] 라우팅 설정
- [ ] 기본 컨트롤러 생성
- [ ] 레이아웃 템플릿

### Phase 2: 핵심 기능
- [ ] ruby-openai gem 설치
- [ ] CringePredictor 서비스
- [ ] PredictionJob 백그라운드 잡
- [ ] 입력 폼 UI
- [ ] 파일 업로드 처리
- [ ] 나이/나라 선택 UI

### Phase 3: 결과 & 공유
- [ ] 결과 카드 컴포넌트
- [ ] html2canvas 연동
- [ ] SNS 공유 기능
- [ ] 로딩 화면
- [ ] 에러 처리

### Phase 4: 마무리
- [ ] 랜딩 페이지
- [ ] 반응형 테스트
- [ ] 성능 최적화
- [ ] 에러 모니터링 설정
