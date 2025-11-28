# 6. 워크플로우 및 리스크 분석

## 데이터 흐름 (Data Flow)

### 1. 학교 인증 플로우
```
┌──────────────────────────────────────────────────────────────┐
│                    학교 인증 데이터 흐름                      │
└──────────────────────────────────────────────────────────────┘

[User Input]
    │
    ▼
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│ 지역 선택    │ ──▶ │ 학교 필터    │ ──▶ │ 학교 선택    │
│ (Stimulus)  │     │ (JS Filter) │     │ (Select)    │
└─────────────┘     └─────────────┘     └─────────────┘
                                              │
                    ┌─────────────────────────┘
                    ▼
            ┌───────────────┐
            │ 인증방식 선택  │
            │ [초대코드/SMS]│
            └───────────────┘
                    │
        ┌───────────┴───────────┐
        ▼                       ▼
┌─────────────┐         ┌─────────────┐
│ 초대코드 검증 │         │ SMS 발송    │
│ (서버 검증)  │         │ (Twilio)   │
└─────────────┘         └─────────────┘
        │                       │
        │               ┌───────┘
        │               ▼
        │       ┌─────────────┐
        │       │ 인증코드 검증│
        │       │ (서버 검증) │
        │       └─────────────┘
        │               │
        └───────┬───────┘
                ▼
        ┌─────────────┐
        │ 실명 입력    │
        └─────────────┘
                │
                ▼
        ┌─────────────┐
        │ User 업데이트│
        │ - school_id │
        │ - name      │
        │ - verified  │
        └─────────────┘
                │
                ▼
        ┌─────────────┐
        │ 학교 페이지  │
        │ 리다이렉트   │
        └─────────────┘
```

### 2. 좋아요 데이터 흐름
```
┌──────────────────────────────────────────────────────────────┐
│                    좋아요 데이터 흐름                         │
└──────────────────────────────────────────────────────────────┘

[User Click: ❤️ Button]
    │
    ▼
┌─────────────┐     ┌─────────────┐
│ Stimulus    │ ──▶ │ POST /likes │
│ Controller  │     │ /toggle     │
└─────────────┘     └─────────────┘
                          │
                          ▼
                    ┌─────────────┐
                    │ Like Model  │
                    │ find_or_    │
                    │ create/     │
                    │ destroy     │
                    └─────────────┘
                          │
        ┌─────────────────┼─────────────────┐
        ▼                 ▼                 ▼
┌─────────────┐   ┌─────────────┐   ┌─────────────┐
│ Prediction  │   │ School      │   │ Turbo       │
│ likes_count │   │ total_likes │   │ Stream      │
│ increment   │   │ increment   │   │ Response    │
└─────────────┘   └─────────────┘   └─────────────┘
                                          │
                                          ▼
                                    ┌─────────────┐
                                    │ UI Update   │
                                    │ - 카운트    │
                                    │ - 하트 색상 │
                                    │ - 애니메이션│
                                    └─────────────┘
```

### 3. 랭킹 데이터 흐름
```
┌──────────────────────────────────────────────────────────────┐
│                    랭킹 데이터 흐름                           │
└──────────────────────────────────────────────────────────────┘

[Request: /rankings/school_battle]
    │
    ▼
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│ Controller  │ ──▶ │ Query:      │ ──▶ │ Cache Check │
│ school_    │     │ School.     │     │ (Redis/     │
│ battle     │     │ ranked      │     │ Rails.cache)│
└─────────────┘     └─────────────┘     └─────────────┘
                                              │
                    ┌─────────────────────────┘
                    ▼
            ┌───────────────┐
            │  Cache Hit?   │
            └───────────────┘
                    │
        ┌───────────┴───────────┐
        ▼ (Miss)                ▼ (Hit)
┌─────────────┐         ┌─────────────┐
│ DB Query    │         │ Return      │
│ SELECT      │         │ Cached Data │
│ FROM schools│         │             │
│ ORDER BY    │         │             │
│ total_likes │         │             │
└─────────────┘         └─────────────┘
        │                       │
        ▼                       │
┌─────────────┐                 │
│ Set Cache   │                 │
│ (5 min TTL) │                 │
└─────────────┘                 │
        │                       │
        └───────────┬───────────┘
                    ▼
            ┌─────────────┐
            │ Render View │
            │ with data   │
            └─────────────┘
```

---

## 리스크 분석 및 대응

### 기술적 리스크

| 리스크 | 확률 | 영향 | 대응 전략 |
|--------|------|------|----------|
| **R1: 동시성 이슈** | 중 | 높음 | 좋아요 카운트 경쟁 조건 |
| 대응 | | | DB 레벨 `UPDATE ... SET count = count + 1` 사용, 낙관적 락킹 |
| **R2: N+1 쿼리** | 높음 | 중 | 랭킹 페이지 성능 저하 |
| 대응 | | | `includes(:user, :school)` 적극 사용, Counter Cache |
| **R3: 무한 스크롤 메모리** | 중 | 중 | 모바일 메모리 부족 |
| 대응 | | | Virtual scrolling, 오래된 DOM 제거 |
| **R4: SMS 발송 실패** | 낮음 | 중 | Twilio 장애 시 인증 불가 |
| 대응 | | | 초대 코드 fallback, 재시도 로직 |
| **R5: Stripe 웹훅 실패** | 낮음 | 높음 | 결제 완료인데 잠금 해제 안됨 |
| 대응 | | | 웹훅 재시도, 수동 확인 어드민 기능 |

### 비즈니스 리스크

| 리스크 | 확률 | 영향 | 대응 전략 |
|--------|------|------|----------|
| **R6: 초대코드 유출** | 높음 | 중 | 비인가 사용자 접근 |
| 대응 | | | 사용 횟수 제한, 주기적 코드 갱신 |
| **R7: 부적절 콘텐츠** | 중 | 높음 | 사이버불링, 명예훼손 |
| 대응 | | | 신고 기능, 자동 필터링, 빠른 삭제 |
| **R8: 개인정보 노출** | 중 | 높음 | 실명 무단 노출 |
| 대응 | | | 같은 학교 내에서만 이름 표시, 익명 옵션 |
| **R9: 좋아요 어뷰징** | 높음 | 중 | 봇/다계정 어뷰징 |
| 대응 | | | Rate limiting, IP 제한, 학교당 일일 제한 |
| **R10: 바이럴 실패** | 중 | 높음 | K-factor < 1 |
| 대응 | | | 공유 UX 최적화, 보상 시스템, A/B 테스트 |

---

## 성능 최적화 전략

### 데이터베이스 최적화
```ruby
# Counter Cache 활용
class Like < ApplicationRecord
  belongs_to :prediction, counter_cache: true
end

# 복합 인덱스
add_index :predictions, [:is_public, :likes_count]
add_index :predictions, [:user_id, :created_at]

# 쿼리 최적화
Prediction
  .public_only
  .includes(:user, user: :school)
  .by_likes
  .limit(50)
```

### 캐싱 전략
```ruby
# Fragment Caching
<% cache [@school, 'rankings', Date.today] do %>
  <%= render @predictions %>
<% end %>

# Russian Doll Caching
<% cache prediction do %>
  <%= render 'prediction_card', prediction: prediction %>
<% end %>

# Low-level Caching
def school_rankings
  Rails.cache.fetch('school_rankings', expires_in: 5.minutes) do
    School.ranked.limit(10).to_a
  end
end
```

### Rate Limiting
```ruby
# config/initializers/rack_attack.rb
Rack::Attack.throttle('likes/ip', limit: 60, period: 1.minute) do |req|
  req.ip if req.path.include?('/likes') && req.post?
end

Rack::Attack.throttle('likes/user', limit: 100, period: 1.hour) do |req|
  req.env['warden'].user&.id if req.path.include?('/likes')
end
```

---

## 모니터링 계획

### 핵심 지표
```yaml
Performance:
  - 페이지 로드 시간 (P95 < 2s)
  - API 응답 시간 (P95 < 200ms)
  - 에러율 (< 1%)

Business:
  - 일일 활성 사용자 (DAU)
  - 학교당 평균 가입자
  - 초대 코드 전환율
  - 좋아요/댓글 수
  - 결제 전환율

Infrastructure:
  - CPU 사용률 (< 70%)
  - 메모리 사용률 (< 80%)
  - 디스크 I/O
  - 데이터베이스 커넥션
```

### 알림 설정
```yaml
Critical:
  - 5xx 에러 > 10/분
  - 응답시간 P95 > 5초
  - 결제 실패율 > 5%

Warning:
  - 4xx 에러 > 50/분
  - 응답시간 P95 > 3초
  - CPU > 80%

Info:
  - 새로운 학교 가입
  - 일일 사용자 목표 달성
```

---

## 롤백 계획

### 마이그레이션 롤백
```bash
# 특정 버전으로 롤백
rails db:migrate VERSION=20240101000000

# 직전 마이그레이션 롤백
rails db:rollback
```

### 기능 플래그
```ruby
# 위험한 기능은 플래그로 제어
if Flipper.enabled?(:school_battle, current_user)
  render 'school_battle'
else
  render 'coming_soon'
end
```

### 배포 롤백
```bash
# Kamal 롤백
kamal rollback
```
