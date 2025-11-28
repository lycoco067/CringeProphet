# 5. 구현 계획(Plan) 작성

## 전체 타임라인

```
Phase 1 ──▶ Phase 2 ──▶ Phase 3 ──▶ Phase 4 ──▶ Phase 5 ──▶ Phase 6 ──▶ Phase 7
인증 기반    랭킹 시스템   레이아웃    소셜 기능    SMS 인증    결제 시스템   어드민
(2-3일)     (2일)        (2-3일)    (2일)       (1일)       (2일)        (1-2일)

총 예상: 12-15일
```

---

## Phase 1: 인증 기반 (2-3일)

### 1.1 Devise 설치 및 설정
```bash
# 설치
bundle add devise
rails generate devise:install
rails generate devise User

# 커스텀 필드 마이그레이션
rails generate migration AddFieldsToUsers name:string phone:string school_id:references school_verified_at:datetime verification_method:integer invite_code:string
```

### 1.2 User 모델
```ruby
# app/models/user.rb
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :school, optional: true
  has_many :predictions
  has_many :likes
  has_many :comments

  enum :verification_method, { invite_code: 0, sms: 1 }

  before_create :generate_invite_code

  def school_verified?
    school_verified_at.present?
  end

  private

  def generate_invite_code
    self.invite_code = SecureRandom.alphanumeric(8).upcase
  end
end
```

### 1.3 로그인/회원가입 UI
- Devise 뷰 생성: `rails generate devise:views`
- shadcn 스타일 적용
- 파일 위치: `app/views/devise/`

### 1.4 School 모델 및 시드 데이터
```ruby
# app/models/school.rb
class School < ApplicationRecord
  has_many :users
  has_many :predictions, through: :users

  enum :school_type, { middle: 0, high: 1, university: 2 }

  before_create :generate_invite_code

  scope :by_region, ->(region) { where(region: region) }
  scope :ranked, -> { order(total_likes_count: :desc) }

  private

  def generate_invite_code
    self.invite_code = "#{region.first(2).upcase}-#{SecureRandom.alphanumeric(4).upcase}"
  end
end
```

```ruby
# db/seeds/schools.rb
schools_data = [
  { name: '서울고등학교', region: '서울', school_type: :high },
  { name: '경기고등학교', region: '서울', school_type: :high },
  { name: '부산고등학교', region: '부산', school_type: :high },
  # ... 50개+ 학교
]

schools_data.each do |data|
  School.find_or_create_by!(name: data[:name]) do |school|
    school.assign_attributes(data)
  end
end
```

### 1.5 학교 인증 플로우
```ruby
# app/controllers/school_verifications_controller.rb
class SchoolVerificationsController < ApplicationController
  before_action :authenticate_user!

  def new
    @regions = School.distinct.pluck(:region).sort
    @schools = School.all.order(:name)
  end

  def create
    school = School.find(params[:school_id])

    if valid_verification?(school)
      current_user.update!(
        school: school,
        name: params[:name],
        school_verified_at: Time.current,
        verification_method: :invite_code
      )
      redirect_to school_path(school), notice: '학교 인증이 완료되었습니다!'
    else
      flash.now[:alert] = '초대 코드가 올바르지 않습니다'
      render :new, status: :unprocessable_entity
    end
  end

  private

  def valid_verification?(school)
    params[:invite_code] == school.invite_code ||
    User.exists?(school: school, invite_code: params[:invite_code])
  end
end
```

---

## Phase 2: 랭킹 시스템 (2일)

### 2.1 Like 모델
```ruby
# app/models/like.rb
class Like < ApplicationRecord
  belongs_to :user
  belongs_to :prediction, counter_cache: true

  validates :user_id, uniqueness: { scope: :prediction_id }

  after_create :update_school_likes
  after_destroy :update_school_likes

  private

  def update_school_likes
    return unless prediction.user&.school

    prediction.user.school.increment!(:total_likes_count, saved_change_to_id? ? 1 : -1)
  end
end
```

### 2.2 Prediction 확장
```ruby
# 마이그레이션
add_reference :predictions, :user, foreign_key: true, null: true
add_column :predictions, :is_public, :boolean, default: false
add_column :predictions, :likes_count, :integer, default: 0
add_column :predictions, :is_celebrity, :boolean, default: false

# app/models/prediction.rb 확장
class Prediction < ApplicationRecord
  belongs_to :user, optional: true
  has_many :likes, dependent: :destroy
  has_many :likers, through: :likes, source: :user

  scope :public_only, -> { where(is_public: true) }
  scope :by_school, ->(school) { joins(:user).where(users: { school_id: school.id }) }
  scope :by_likes, -> { order(likes_count: :desc) }
  scope :by_cringe_score, -> { order(cringe_score: :desc) }
  scope :celebrities, -> { where(is_celebrity: true) }
end
```

### 2.3 좋아요 토글 API
```ruby
# app/controllers/likes_controller.rb
class LikesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_school_verification!

  def toggle
    @prediction = Prediction.find(params[:prediction_id])
    @like = current_user.likes.find_by(prediction: @prediction)

    if @like
      @like.destroy
      @liked = false
    else
      current_user.likes.create!(prediction: @prediction)
      @liked = true
    end

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back(fallback_location: root_path) }
    end
  end
end
```

### 2.4 블러 처리 컴포넌트
```erb
<%# app/views/components/molecules/_blurred_photo.html.erb %>
<div class="relative overflow-hidden rounded-lg">
  <% if can_view_photo?(prediction, current_user) %>
    <%= image_tag prediction.image, class: "w-full h-48 object-cover" %>
  <% else %>
    <div class="relative">
      <%= image_tag prediction.image, class: "w-full h-48 object-cover blur-xl" %>
      <div class="absolute inset-0 flex items-center justify-center bg-black/30">
        <span class="text-6xl text-white">?</span>
      </div>
    </div>
  <% end %>
</div>
```

---

## Phase 3: 레이아웃 & 탭 UI (2-3일)

### 3.1 메인 레이아웃
```erb
<%# app/views/layouts/ranking.html.erb %>
<div class="min-h-screen bg-gray-50">
  <%= render 'shared/header' %>

  <div class="container mx-auto px-4 py-6">
    <%= render 'components/organisms/tab_navigation', active: @active_tab %>

    <div class="flex gap-6 mt-6">
      <!-- Main Content -->
      <main class="flex-1">
        <%= yield %>
      </main>

      <!-- Secondary Panel (데스크톱만) -->
      <aside class="hidden lg:block w-80">
        <%= render 'components/organisms/secondary_panel' %>
      </aside>
    </div>
  </div>

  <!-- Mobile Ranking Bar -->
  <div class="lg:hidden fixed bottom-0 left-0 right-0">
    <%= render 'components/molecules/mini_ranking_bar' %>
  </div>
</div>
```

### 3.2 탭 네비게이션
```erb
<%# app/views/components/organisms/_tab_navigation.html.erb %>
<nav class="flex border-b border-gray-200" data-controller="tab">
  <%= link_to '추천', recommendations_path,
      class: "tab-item #{active == :recommendations ? 'active' : ''}" %>
  <%= link_to '학교별', my_school_rankings_path,
      class: "tab-item #{active == :school ? 'active' : ''}" %>
  <%= link_to '흑역사 TOP', cringe_rankings_path,
      class: "tab-item #{active == :cringe_top ? 'active' : ''}" %>
  <%= link_to '학교전', school_battle_path,
      class: "tab-item #{active == :school_battle ? 'active' : ''}" %>
</nav>
```

### 3.3 Secondary Panel
```erb
<%# app/views/components/organisms/_secondary_panel.html.erb %>
<div class="space-y-6">
  <!-- 실시간 랭킹 -->
  <section class="bg-white rounded-lg p-4 shadow-sm">
    <h3 class="font-bold text-lg mb-3">📊 실시간 랭킹</h3>
    <ol class="space-y-2">
      <% @top_rankings.each_with_index do |prediction, index| %>
        <li class="flex items-center gap-2">
          <span class="font-bold text-gray-500"><%= index + 1 %>.</span>
          <span><%= prediction.user.name.first %>OO</span>
          <span class="text-sm text-gray-400">(<%= prediction.user.school.name %>)</span>
        </li>
      <% end %>
    </ol>
  </section>

  <!-- 학교전 현황 -->
  <section class="bg-white rounded-lg p-4 shadow-sm">
    <h3 class="font-bold text-lg mb-3">🏆 학교전 현황</h3>
    <ol class="space-y-2">
      <% @school_rankings.each_with_index do |school, index| %>
        <li class="flex justify-between">
          <span><%= index + 1 %>위: <%= school.name %></span>
          <span class="text-red-500"><%= number_with_delimiter(school.total_likes_count) %></span>
        </li>
      <% end %>
    </ol>
  </section>
</div>
```

---

## Phase 4-7: 후속 Phase

### Phase 4: 소셜 기능 (2일)
- Comment 모델 및 CRUD
- 대댓글 (1depth)
- 익명/실명 토글
- 신고 기능

### Phase 5: SMS 인증 (1일)
- Twilio 연동
- SMS 발송/검증 서비스

### Phase 6: 결제 시스템 (2일)
- Stripe Elements 연동
- PhotoUnlock 모델
- 결제 웹훅 처리

### Phase 7: 어드민 (1-2일)
- 연예인 콘텐츠 업로드
- 학교 관리
- 신고 관리

---

## 라우팅 설계

```ruby
# config/routes.rb
Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: 'registrations',
    sessions: 'sessions'
  }

  # 학교 인증
  resource :school_verification, only: [:new, :create]

  # 랭킹 탭
  get 'recommendations', to: 'rankings#recommendations'
  get 'my_school', to: 'rankings#my_school'
  get 'cringe_top', to: 'rankings#cringe_top'
  get 'school_battle', to: 'rankings#school_battle'

  # 학교 상세
  resources :schools, only: [:show]

  # 소셜 기능
  resources :likes, only: [] do
    post :toggle, on: :collection
  end

  resources :comments, only: [:create, :destroy] do
    resources :replies, only: [:create], controller: 'comments'
    resource :like, only: [:create, :destroy], controller: 'comment_likes'
  end

  resources :reports, only: [:create]

  # 결제
  resources :photo_unlocks, only: [:create]
  post 'stripe/webhook', to: 'stripe#webhook'

  # 어드민
  namespace :admin do
    resources :celebrities
    resources :schools
    resources :reports, only: [:index, :update]
  end

  root 'home#index'
end
```
