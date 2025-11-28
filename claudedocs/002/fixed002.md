# Fixed002 - 흑역사 예언 기능 수정 리포트

## 날짜: 2025-11-28

---

## 1. 이미지 업로드 후 결과가 안 나오는 문제

### 원인
1. **Active Storage 테이블 누락** - 이미지 저장 테이블 없음
2. **Solid Queue 미실행** - Procfile.dev에 worker 없음
3. **form_with 설정 오류** - `local: true`가 Rails 8에서 작동 안 함
4. **파일 input 유실** - JS에서 innerHTML 교체 시 파일 데이터 손실

### 수정 내용
```bash
# Active Storage 설치
bin/rails active_storage:install
bin/rails db:migrate
```

```ruby
# Procfile.dev - worker 추가
web: bin/rails server -p 7000
worker: bin/rails solid_queue:start
```

```erb
# predictions/new.html.erb - form 설정 수정
<%= form_with model: @prediction, url: predictions_path, method: :post,
    data: { 'prediction-form-target': 'form', turbo: false },
    html: { class: 'prediction-form-content', multipart: true } do |f| %>
```

---

## 2. GPT 응답 속도 개선

### 원인
- `gpt-4o` 모델 사용 (느림)
- 원본 이미지 그대로 전송 (용량 큼)
- 페이지 3초마다 새로고침 (비효율)

### 수정 내용

| 항목 | Before | After |
|------|--------|-------|
| GPT 모델 | `gpt-4o` | `gpt-4o-mini` |
| 이미지 크기 | 원본 | 512px 리사이즈 |
| 페이지 갱신 | meta refresh 3초 | Turbo Stream만 |

```ruby
# cringe_predictor.rb
model: "gpt-4o-mini"  # 5-10배 빠름
max_tokens: 1500

# 이미지 리사이즈
variant = @prediction.image.variant(resize_to_limit: [512, 512])
```

```erb
# _result.html.erb - meta refresh 제거
# <meta http-equiv="refresh" content="3"> 삭제
```

---

## 3. 파일 업로드 UX 개선

### 원인
- 업로드 영역이 작음 (240px)
- 버튼만 클릭 가능
- 터치/클릭 반응 불안정

### 수정 내용

| 항목 | Before | After |
|------|--------|-------|
| 클릭 영역 | 버튼만 | 전체 영역 (label) |
| 높이 | 240px | 50vh |
| 버튼 | 작은 회색 | 큰 보라색 |

```erb
# _file_uploader.html.erb
# div → label로 변경 (전체 클릭 가능)
<label class="file-uploader">
  ...
  <input type="file" class="file-uploader-input" />
</label>
```

```css
/* application.css */
.file-uploader {
  min-height: 50vh;  /* 화면 절반 */
  cursor: pointer;
}

.file-uploader-btn {
  background: var(--color-primary-500);
  padding: var(--spacing-3) var(--spacing-6);
}
```

---

## 수정된 파일 목록

1. `app/controllers/predictions_controller.rb`
2. `app/views/predictions/new.html.erb`
3. `app/views/predictions/_result.html.erb`
4. `app/views/components/molecules/_file_uploader.html.erb`
5. `app/javascript/controllers/file_upload_controller.js`
6. `app/services/cringe_predictor.rb`
7. `app/assets/tailwind/application.css`
8. `Procfile.dev`
9. `db/migrate/*_create_active_storage_tables.rb` (신규)
