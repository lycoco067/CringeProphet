# 7. TDD 구현 계획

## 테스트 전략 개요

```
┌─────────────────────────────────────────────────────────────┐
│                    테스트 피라미드                           │
├─────────────────────────────────────────────────────────────┤
│                      E2E Tests (10%)                        │
│                    ┌──────────────┐                         │
│                    │ System Tests │                         │
│                    │  (Capybara)  │                         │
│                    └──────────────┘                         │
│              Integration Tests (20%)                        │
│           ┌────────────────────────────┐                    │
│           │    Request/Controller      │                    │
│           │         Tests              │                    │
│           └────────────────────────────┘                    │
│                 Unit Tests (70%)                            │
│    ┌────────────────────────────────────────────────┐       │
│    │  Model Tests  │  Service Tests  │  Helper Tests │       │
│    └────────────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────────────┘
```

---

## Phase 1: 인증 시스템 테스트

### 1.1 User 모델 테스트
```ruby
# test/models/user_test.rb
require 'test_helper'

class UserTest < ActiveSupport::TestCase
  # 유효성 검증
  test "should be valid with valid attributes" do
    user = User.new(email: 'test@example.com', password: 'password123')
    assert user.valid?
  end

  test "should require email" do
    user = User.new(password: 'password123')
    assert_not user.valid?
    assert_includes user.errors[:email], "can't be blank"
  end

  test "should require unique email" do
    User.create!(email: 'test@example.com', password: 'password123')
    duplicate = User.new(email: 'test@example.com', password: 'password123')
    assert_not duplicate.valid?
  end

  # 초대 코드 생성
  test "should generate invite code on create" do
    user = User.create!(email: 'test@example.com', password: 'password123')
    assert_not_nil user.invite_code
    assert_match /^[A-Z0-9]{8}$/, user.invite_code
  end

  # 학교 인증 상태
  test "school_verified? returns false when not verified" do
    user = User.new
    assert_not user.school_verified?
  end

  test "school_verified? returns true when verified" do
    user = User.new(school_verified_at: Time.current)
    assert user.school_verified?
  end
end
```

### 1.2 School 모델 테스트
```ruby
# test/models/school_test.rb
require 'test_helper'

class SchoolTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    school = School.new(name: '서울고등학교', region: '서울', school_type: :high)
    assert school.valid?
  end

  test "should generate invite code on create" do
    school = School.create!(name: '서울고등학교', region: '서울', school_type: :high)
    assert_not_nil school.invite_code
    assert_match /^서울-[A-Z0-9]{4}$/, school.invite_code
  end

  test "by_region scope filters correctly" do
    seoul = School.create!(name: '서울고', region: '서울', school_type: :high)
    busan = School.create!(name: '부산고', region: '부산', school_type: :high)

    assert_includes School.by_region('서울'), seoul
    assert_not_includes School.by_region('서울'), busan
  end

  test "ranked scope orders by total_likes_count desc" do
    school1 = School.create!(name: '학교1', region: '서울', school_type: :high, total_likes_count: 100)
    school2 = School.create!(name: '학교2', region: '서울', school_type: :high, total_likes_count: 200)

    assert_equal [school2, school1], School.ranked.to_a
  end
end
```

### 1.3 학교 인증 컨트롤러 테스트
```ruby
# test/controllers/school_verifications_controller_test.rb
require 'test_helper'

class SchoolVerificationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:unverified_user)
    @school = schools(:seoul_high)
    sign_in @user
  end

  test "new requires authentication" do
    sign_out @user
    get new_school_verification_path
    assert_redirected_to new_user_session_path
  end

  test "new renders verification form" do
    get new_school_verification_path
    assert_response :success
    assert_select 'form'
  end

  test "create with valid school invite code" do
    post school_verification_path, params: {
      school_id: @school.id,
      invite_code: @school.invite_code,
      name: '홍길동'
    }

    assert_redirected_to school_path(@school)
    @user.reload
    assert_equal @school, @user.school
    assert_equal '홍길동', @user.name
    assert @user.school_verified?
  end

  test "create with user invite code" do
    verified_user = users(:verified_user)
    verified_user.update!(school: @school)

    post school_verification_path, params: {
      school_id: @school.id,
      invite_code: verified_user.invite_code,
      name: '김철수'
    }

    assert_redirected_to school_path(@school)
  end

  test "create with invalid invite code" do
    post school_verification_path, params: {
      school_id: @school.id,
      invite_code: 'INVALID',
      name: '홍길동'
    }

    assert_response :unprocessable_entity
    @user.reload
    assert_not @user.school_verified?
  end
end
```

---

## Phase 2: 랭킹 시스템 테스트

### 2.1 Like 모델 테스트
```ruby
# test/models/like_test.rb
require 'test_helper'

class LikeTest < ActiveSupport::TestCase
  setup do
    @user = users(:verified_user)
    @prediction = predictions(:public_prediction)
  end

  test "should be valid with user and prediction" do
    like = Like.new(user: @user, prediction: @prediction)
    assert like.valid?
  end

  test "should not allow duplicate likes" do
    Like.create!(user: @user, prediction: @prediction)
    duplicate = Like.new(user: @user, prediction: @prediction)
    assert_not duplicate.valid?
  end

  test "should increment prediction likes_count on create" do
    assert_difference '@prediction.reload.likes_count', 1 do
      Like.create!(user: @user, prediction: @prediction)
    end
  end

  test "should decrement prediction likes_count on destroy" do
    like = Like.create!(user: @user, prediction: @prediction)

    assert_difference '@prediction.reload.likes_count', -1 do
      like.destroy
    end
  end

  test "should update school total_likes_count" do
    school = @prediction.user.school
    initial_count = school.total_likes_count

    Like.create!(user: @user, prediction: @prediction)

    assert_equal initial_count + 1, school.reload.total_likes_count
  end
end
```

### 2.2 Prediction 확장 테스트
```ruby
# test/models/prediction_test.rb
require 'test_helper'

class PredictionTest < ActiveSupport::TestCase
  test "public_only scope returns only public predictions" do
    public_pred = predictions(:public_prediction)
    private_pred = predictions(:private_prediction)

    result = Prediction.public_only

    assert_includes result, public_pred
    assert_not_includes result, private_pred
  end

  test "by_school scope filters by school" do
    school = schools(:seoul_high)
    seoul_pred = predictions(:seoul_prediction)
    busan_pred = predictions(:busan_prediction)

    result = Prediction.by_school(school)

    assert_includes result, seoul_pred
    assert_not_includes result, busan_pred
  end

  test "by_likes orders by likes_count desc" do
    pred1 = predictions(:low_likes_prediction)
    pred2 = predictions(:high_likes_prediction)

    result = Prediction.by_likes.to_a

    assert_equal pred2, result.first
  end

  test "by_cringe_score orders by cringe_score desc" do
    pred1 = predictions(:low_score_prediction)
    pred2 = predictions(:high_score_prediction)

    result = Prediction.by_cringe_score.to_a

    assert_equal pred2, result.first
  end
end
```

### 2.3 좋아요 컨트롤러 테스트
```ruby
# test/controllers/likes_controller_test.rb
require 'test_helper'

class LikesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:verified_user)
    @prediction = predictions(:public_prediction)
    sign_in @user
  end

  test "toggle requires authentication" do
    sign_out @user
    post toggle_likes_path, params: { prediction_id: @prediction.id }
    assert_redirected_to new_user_session_path
  end

  test "toggle requires school verification" do
    unverified = users(:unverified_user)
    sign_in unverified

    post toggle_likes_path, params: { prediction_id: @prediction.id }
    assert_redirected_to new_school_verification_path
  end

  test "toggle creates like when not liked" do
    assert_difference 'Like.count', 1 do
      post toggle_likes_path, params: { prediction_id: @prediction.id }, as: :turbo_stream
    end

    assert_response :success
  end

  test "toggle destroys like when already liked" do
    Like.create!(user: @user, prediction: @prediction)

    assert_difference 'Like.count', -1 do
      post toggle_likes_path, params: { prediction_id: @prediction.id }, as: :turbo_stream
    end

    assert_response :success
  end

  test "toggle returns turbo stream response" do
    post toggle_likes_path, params: { prediction_id: @prediction.id }, as: :turbo_stream

    assert_response :success
    assert_match 'turbo-stream', response.content_type
  end
end
```

---

## Phase 3: 랭킹 페이지 테스트

### 3.1 Rankings 컨트롤러 테스트
```ruby
# test/controllers/rankings_controller_test.rb
require 'test_helper'

class RankingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:verified_user)
    sign_in @user
  end

  test "recommendations is public" do
    sign_out @user
    get recommendations_path
    assert_response :success
  end

  test "recommendations shows celebrity predictions" do
    get recommendations_path
    assert_select '.prediction-card', minimum: 1
  end

  test "my_school requires school verification" do
    unverified = users(:unverified_user)
    sign_in unverified

    get my_school_path
    assert_redirected_to new_school_verification_path
  end

  test "my_school shows school rankings" do
    get my_school_path
    assert_response :success
    assert_select '.ranking-item', minimum: 1
  end

  test "cringe_top shows all public predictions by score" do
    get cringe_top_path
    assert_response :success
  end

  test "school_battle shows school rankings" do
    get school_battle_path
    assert_response :success
    assert_select '.school-ranking', minimum: 1
  end
end
```

### 3.2 System 테스트 (E2E)
```ruby
# test/system/rankings_test.rb
require 'application_system_test_case'

class RankingsTest < ApplicationSystemTestCase
  setup do
    @user = users(:verified_user)
    sign_in @user
  end

  test "user can navigate between tabs" do
    visit root_path

    click_on '학교별'
    assert_current_path my_school_path

    click_on '흑역사 TOP'
    assert_current_path cringe_top_path

    click_on '학교전'
    assert_current_path school_battle_path
  end

  test "user can like a prediction" do
    visit my_school_path

    within first('.prediction-card') do
      initial_count = find('.like-count').text.to_i
      click_on '좋아요'

      assert_selector '.like-count', text: (initial_count + 1).to_s
      assert_selector '.like-btn.active'
    end
  end

  test "user can unlike a prediction" do
    prediction = predictions(:liked_by_user)
    visit my_school_path

    within "#prediction_#{prediction.id}" do
      click_on '좋아요'
      assert_no_selector '.like-btn.active'
    end
  end

  test "secondary panel shows rankings" do
    visit my_school_path

    within '.secondary-panel' do
      assert_selector '.real-time-ranking'
      assert_selector '.school-battle-status'
    end
  end
end
```

---

## Phase 4: 소셜 기능 테스트

### 4.1 Comment 모델 테스트
```ruby
# test/models/comment_test.rb
require 'test_helper'

class CommentTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    comment = Comment.new(
      user: users(:verified_user),
      prediction: predictions(:public_prediction),
      content: '재밌네요!'
    )
    assert comment.valid?
  end

  test "should require content" do
    comment = Comment.new(content: '')
    assert_not comment.valid?
    assert_includes comment.errors[:content], "can't be blank"
  end

  test "replies association returns child comments" do
    parent = comments(:parent_comment)
    reply = comments(:reply_comment)

    assert_includes parent.replies, reply
  end

  test "is_reply? returns true for child comments" do
    reply = comments(:reply_comment)
    assert reply.is_reply?
  end
end
```

### 4.2 Report 모델 테스트
```ruby
# test/models/report_test.rb
require 'test_helper'

class ReportTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    report = Report.new(
      user: users(:verified_user),
      reportable: comments(:inappropriate_comment),
      reason: :inappropriate
    )
    assert report.valid?
  end

  test "should validate reason" do
    report = Report.new(reason: :invalid_reason)
    assert_not report.valid?
  end

  test "polymorphic association works with Comment" do
    report = Report.create!(
      user: users(:verified_user),
      reportable: comments(:inappropriate_comment),
      reason: :inappropriate
    )

    assert_equal 'Comment', report.reportable_type
  end

  test "polymorphic association works with Prediction" do
    report = Report.create!(
      user: users(:verified_user),
      reportable: predictions(:inappropriate_prediction),
      reason: :inappropriate
    )

    assert_equal 'Prediction', report.reportable_type
  end
end
```

---

## 테스트 실행 명령어

```bash
# 전체 테스트
bin/rails test

# 모델 테스트만
bin/rails test test/models/

# 컨트롤러 테스트만
bin/rails test test/controllers/

# 시스템 테스트만
bin/rails test:system

# 특정 파일
bin/rails test test/models/user_test.rb

# 특정 테스트
bin/rails test test/models/user_test.rb:10

# 커버리지 포함
COVERAGE=true bin/rails test
```

---

## CI/CD 통합

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v3

      - name: Set up Ruby
        uses: ruby/setup-ruby@v1
        with:
          bundler-cache: true

      - name: Setup database
        run: bin/rails db:setup

      - name: Run tests
        run: bin/rails test

      - name: Run system tests
        run: bin/rails test:system
```
