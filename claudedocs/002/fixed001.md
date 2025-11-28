# 세션 수정 리포트 - fixed001

**날짜**: 2024-11-28

---

## 1. Solid Queue 데이터베이스 연결 오류 수정

### 문제
서버 시작 시 Worker가 `solid_queue_processes` 테이블을 찾지 못하는 오류 발생
```
ActiveRecord::StatementInvalid: Could not find table 'solid_queue_processes'
```

### 원인
- `config.solid_queue.connects_to` 설정이 `production.rb`에만 있고 `development.rb`에는 없었음
- Development 환경에서 Solid Queue가 기본 primary 데이터베이스를 사용하려 했으나, 해당 테이블은 별도의 queue 데이터베이스에만 존재

### 수정 파일
**`config/environments/development.rb`**
```ruby
# 추가된 설정
config.active_job.queue_adapter = :solid_queue
config.solid_queue.connects_to = { database: { writing: :queue } }
```

---

## 2. 서버 포트 변경

### 수정 파일
**`Procfile.dev`**
```
web: bin/rails server -p 7000
worker: bin/rails solid_queue:start
```

---

## 수정 파일 목록

| 파일 | 수정 내용 |
|------|----------|
| `config/environments/development.rb` | Solid Queue 연결 설정 추가 |
| `Procfile.dev` | 서버 포트 7000으로 변경 |

---

## 최종 상태

- 웹 서버: http://localhost:7000 ✅
- Solid Queue Worker: 실행 중 ✅
- OpenAI API: 연결 준비 완료 ✅
