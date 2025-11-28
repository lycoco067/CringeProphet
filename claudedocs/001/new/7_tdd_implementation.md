# 7. TDD 기반 구현 (Test-Driven Development)

## 테스트 전략 개요

```
┌─────────────────────────────────────────────────────────────┐
│                      테스트 피라미드                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│                    ▲  System Tests                          │
│                   ╱ ╲    (E2E)                              │
│                  ╱───╲   2-3개                               │
│                 ╱     ╲                                      │
│                ╱───────╲  Integration Tests                  │
│               ╱         ╲   5-10개                           │
│              ╱───────────╲                                   │
│             ╱             ╲  Unit Tests                      │
│            ╱───────────────╲  20-30개                        │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

## Unit Tests

### 1. Prediction 모델 테스트

**파일**: `test/models/prediction_test.rb`

```ruby
require "test_helper"

class PredictionTest < ActiveSupport::TestCase
  # ========================================
  # Validations
  # ========================================

  test "유효한 속성으로 생성 가능" do
    prediction = Prediction.new(
      age: 14,
      country: "korea"
    )
    prediction.image.attach(
      io: File.open(Rails.root.join("test/fixtures/files/sample.jpg")),
      filename: "sample.jpg"
    )

    assert prediction.valid?
  end

  test "age 없으면 유효하지 않음" do
    prediction = Prediction.new(country: "korea")

    assert_not prediction.valid?
    assert_includes prediction.errors[:age], "can't be blank"
  end

  test "age는 5-30 범위여야 함" do
    prediction = Prediction.new(age: 4, country: "korea")
    assert_not prediction.valid?

    prediction.age = 31
    assert_not prediction.valid?

    prediction.age = 15
    # image 첨부 필요
    prediction.image.attach(
      io: File.open(Rails.root.join("test/fixtures/files/sample.jpg")),
      filename: "sample.jpg"
    )
    assert prediction.valid?
  end

  test "country 없으면 유효하지 않음" do
    prediction = Prediction.new(age: 14)

    assert_not prediction.valid?
    assert_includes prediction.errors[:country], "can't be blank"
  end

  test "image 없으면 유효하지 않음" do
    prediction = Prediction.new(age: 14, country: "korea")

    assert_not prediction.valid?
    assert_includes prediction.errors[:image], "can't be blank"
  end

  # ========================================
  # Enums
  # ========================================

  test "status enum 정상 동작" do
    prediction = predictions(:pending)

    assert prediction.pending?

    prediction.processing!
    assert prediction.processing?

    prediction.completed!
    assert prediction.completed?
  end

  test "grade enum 정상 동작" do
    prediction = predictions(:completed)

    prediction.s_grade!
    assert prediction.s_grade?
    assert_equal "s_grade", prediction.grade
  end

  # ========================================
  # Callbacks
  # ========================================

  test "저장 시 birth_year 자동 계산" do
    prediction = Prediction.new(age: 14, country: "korea")
    prediction.image.attach(
      io: File.open(Rails.root.join("test/fixtures/files/sample.jpg")),
      filename: "sample.jpg"
    )

    freeze_time do
      prediction.save!
      expected_year = Time.current.year - 14
      assert_equal expected_year, prediction.birth_year
    end
  end

  test "cringe_score에 따라 grade 자동 계산" do
    prediction = predictions(:completed)

    # SSS: 900-1000
    prediction.update!(cringe_score: 950)
    assert prediction.sss_grade?

    # S: 800-899
    prediction.update!(cringe_score: 847)
    assert prediction.s_grade?

    # A: 700-799
    prediction.update!(cringe_score: 750)
    assert prediction.a_grade?

    # B: 600-699
    prediction.update!(cringe_score: 650)
    assert prediction.b_grade?

    # C: 0-599
    prediction.update!(cringe_score: 500)
    assert prediction.c_grade?
  end
end
```

### 2. CringePredictor 서비스 테스트

**파일**: `test/services/cringe_predictor_test.rb`

```ruby
require "test_helper"

class CringePredictorTest < ActiveSupport::TestCase
  setup do
    @prediction = predictions(:pending)
  end

  test "성공적인 API 호출 시 결과 반환" do
    mock_response = {
      "intro" => "14살의 당신, 우린 다 알고 있습니다.",
      "predictions" => [
        "첫번째 흑역사",
        "두번째 흑역사",
        "세번째 흑역사",
        "네번째 흑역사"
      ],
      "score" => 847,
      "closing" => "뼈때리는 한마디"
    }

    OpenAI::Client.any_instance.stubs(:chat).returns({
      "choices" => [{ "message" => { "content" => mock_response.to_json } }]
    })

    result = CringePredictor.new(@prediction).call

    assert_equal 847, result["score"]
    assert_equal 4, result["predictions"].length
  end

  test "API 타임아웃 시 재시도" do
    call_count = 0

    OpenAI::Client.any_instance.stubs(:chat).with do
      call_count += 1
      if call_count < 3
        raise Faraday::TimeoutError
      else
        { "choices" => [{ "message" => { "content" => '{"score": 500}' } }] }
      end
    end

    result = CringePredictor.new(@prediction).call

    assert_equal 3, call_count
    assert_equal 500, result["score"]
  end

  test "3회 재시도 후에도 실패하면 예외 발생" do
    OpenAI::Client.any_instance.stubs(:chat)
      .raises(Faraday::TimeoutError)

    assert_raises(PredictionError) do
      CringePredictor.new(@prediction).call
    end
  end

  test "잘못된 JSON 응답 시 예외 발생" do
    OpenAI::Client.any_instance.stubs(:chat).returns({
      "choices" => [{ "message" => { "content" => "invalid json" } }]
    })

    assert_raises(JSON::ParserError) do
      CringePredictor.new(@prediction).call
    end
  end
end
```

---

## Integration Tests

### 3. PredictionsController 테스트

**파일**: `test/controllers/predictions_controller_test.rb`

```ruby
require "test_helper"

class PredictionsControllerTest < ActionDispatch::IntegrationTest
  # ========================================
  # GET /predict (new)
  # ========================================

  test "GET /predict 성공" do
    get predict_path

    assert_response :success
    assert_select "form[action=?]", predict_path
  end

  # ========================================
  # POST /predict (create)
  # ========================================

  test "POST /predict 유효한 데이터로 성공" do
    assert_difference "Prediction.count" do
      post predict_path, params: {
        prediction: {
          age: 14,
          country: "korea",
          image: fixture_file_upload("sample.jpg", "image/jpeg")
        }
      }
    end

    prediction = Prediction.last
    assert_redirected_to result_path(prediction)
    assert prediction.pending?
  end

  test "POST /predict 잡 큐잉 확인" do
    assert_enqueued_with(job: PredictionJob) do
      post predict_path, params: {
        prediction: {
          age: 14,
          country: "korea",
          image: fixture_file_upload("sample.jpg", "image/jpeg")
        }
      }
    end
  end

  test "POST /predict 유효하지 않은 데이터로 실패" do
    assert_no_difference "Prediction.count" do
      post predict_path, params: {
        prediction: {
          age: nil,
          country: "korea"
        }
      }
    end

    assert_response :unprocessable_entity
  end

  # ========================================
  # GET /result/:id (show)
  # ========================================

  test "GET /result/:id 완료된 예측 표시" do
    prediction = predictions(:completed)

    get result_path(prediction)

    assert_response :success
    assert_select ".result-card"
  end

  test "GET /result/:id 처리 중인 예측 로딩 표시" do
    prediction = predictions(:processing)

    get result_path(prediction)

    assert_response :success
    assert_select ".loading-screen"
  end

  test "GET /result/:id 없는 예측은 404" do
    assert_raises(ActiveRecord::RecordNotFound) do
      get result_path(id: 99999)
    end
  end
end
```

### 4. PredictionJob 테스트

**파일**: `test/jobs/prediction_job_test.rb`

```ruby
require "test_helper"

class PredictionJobTest < ActiveJob::TestCase
  setup do
    @prediction = predictions(:pending)
  end

  test "성공적인 예측 처리" do
    mock_result = {
      "intro" => "테스트",
      "predictions" => ["a", "b", "c", "d"],
      "score" => 847,
      "closing" => "끝"
    }

    CringePredictor.any_instance.stubs(:call).returns(mock_result)

    PredictionJob.perform_now(@prediction.id)

    @prediction.reload
    assert @prediction.completed?
    assert_equal 847, @prediction.cringe_score
    assert @prediction.s_grade?
  end

  test "예측 처리 중 status 변경" do
    CringePredictor.any_instance.stubs(:call).with do
      # 호출 중에 status 확인
      @prediction.reload
      assert @prediction.processing?
      { "score" => 500 }
    end

    PredictionJob.perform_now(@prediction.id)
  end

  test "실패 시 status를 failed로 변경" do
    CringePredictor.any_instance.stubs(:call)
      .raises(PredictionError, "테스트 에러")

    assert_raises(PredictionError) do
      PredictionJob.perform_now(@prediction.id)
    end

    @prediction.reload
    assert @prediction.failed?
  end

  test "존재하지 않는 prediction_id는 무시" do
    assert_nothing_raised do
      PredictionJob.perform_now(99999)
    end
  end
end
```

---

## System Tests (E2E)

### 5. 전체 플로우 테스트

**파일**: `test/system/predictions_test.rb`

```ruby
require "application_system_test_case"

class PredictionsTest < ApplicationSystemTestCase
  test "전체 예측 플로우" do
    # 1. 랜딩 페이지 방문
    visit root_path
    assert_text "흑역사 예언자"

    # 2. 예측 시작
    click_on "예측 시작하기"
    assert_current_path predict_path

    # 3. 사진 업로드
    attach_file "prediction[image]",
                Rails.root.join("test/fixtures/files/sample.jpg"),
                make_visible: true

    # 4. 나이 선택
    find("input[type='range']").set(14)

    # 5. 나라 선택
    click_on "한국"

    # 6. 예측하기
    click_on "예측하기"

    # 7. 로딩 화면 확인
    assert_text "분석 중"

    # 8. 결과 대기 (Job 실행)
    perform_enqueued_jobs

    # 9. 결과 확인
    assert_text "판정 결과"
    assert_text "민망 포인트"
  end

  test "결과 공유 기능" do
    prediction = predictions(:completed)

    visit result_path(prediction)

    # 링크 복사
    click_on "링크 복사"

    # 클립보드 확인은 어려우므로 알림 확인
    assert_text "복사되었습니다"
  end

  test "에러 상태에서 재시도" do
    prediction = predictions(:failed)

    visit result_path(prediction)

    assert_text "예측 실패"
    click_on "다시 시도"

    assert_current_path predict_path
  end
end
```

---

## Fixtures

**파일**: `test/fixtures/predictions.yml`

```yaml
pending:
  age: 14
  country: korea
  status: 0
  locale: ko

processing:
  age: 18
  country: usa
  status: 1
  locale: en

completed:
  age: 14
  country: korea
  birth_year: 2010
  result_text: '{"intro":"테스트","predictions":["a","b","c","d"],"score":847,"closing":"끝"}'
  cringe_score: 847
  status: 2
  grade: 3
  locale: ko

failed:
  age: 20
  country: japan
  status: 3
  locale: ja
```

**파일**: `test/fixtures/files/sample.jpg`
- 테스트용 이미지 파일 (100x100px JPEG)

---

## 테스트 실행 명령어

```bash
# 전체 테스트
bin/rails test

# 모델 테스트만
bin/rails test test/models/

# 특정 테스트 파일
bin/rails test test/models/prediction_test.rb

# 특정 테스트 케이스
bin/rails test test/models/prediction_test.rb:15

# 시스템 테스트
bin/rails test:system

# 커버리지 리포트
COVERAGE=true bin/rails test
```

---

## 테스트 커버리지 목표

| 영역 | 목표 | 현재 |
|-----|-----|-----|
| Models | 95% | - |
| Controllers | 90% | - |
| Services | 95% | - |
| Jobs | 90% | - |
| System | 주요 플로우 | - |
| **전체** | **90%** | - |

---

## TDD 개발 사이클

```
RED → GREEN → REFACTOR

1. RED: 실패하는 테스트 작성
2. GREEN: 테스트 통과하는 최소 코드 작성
3. REFACTOR: 코드 정리 (테스트는 계속 통과)
```

### 예시: Prediction 모델 개발

```bash
# 1. RED - 테스트 먼저 작성
# test/models/prediction_test.rb
test "age는 5-30 범위여야 함" do
  prediction = Prediction.new(age: 4, country: "korea")
  assert_not prediction.valid?
end

# 실행 → 실패 (아직 validation 없음)
bin/rails test test/models/prediction_test.rb:XX

# 2. GREEN - 최소 코드로 통과
# app/models/prediction.rb
validates :age, inclusion: { in: 5..30 }

# 실행 → 성공
bin/rails test test/models/prediction_test.rb:XX

# 3. REFACTOR - 필요 시 정리
```
