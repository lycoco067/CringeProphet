# 1. 워크플로우 기반 컨텍스트 확보

## 프로젝트 개요

**프로젝트명**: 흑역사 예언자 - 학교 바이럴 기능
**영감**: Gas 앱 (학교 기반 익명 칭찬 투표 앱)
**타겟**: 10-20대 (Gen Z, 밀레니얼)

---

## 현재 시스템 상태

### 기존 기술 스택
| 구분 | 기술 |
|------|------|
| Backend | Ruby 3.3.10, Rails 8.1.1 |
| Database | SQLite3 |
| Frontend | Hotwire (Turbo + Stimulus), Tailwind CSS |
| Asset Pipeline | Propshaft, Importmap |
| Background Jobs | Solid Queue |
| AI | GPT-4 Vision (OpenAI) |

### 기존 기능
- 사진 업로드 → AI 흑역사 예측 → 결과 카드 생성 → SNS 공유
- cringe_score (0-1000) 및 등급 시스템 (SSS/S/A/B/C)
- 다국어 지원 (ko, en, ja, zh)

### 기존에 없는 기능 (신규 구현 필요)
| 기능 | 상태 |
|------|------|
| User/인증 시스템 | ❌ 없음 |
| 학교 데이터 | ❌ 없음 |
| 좋아요 시스템 | ❌ 없음 |
| 댓글 시스템 | ❌ 없음 |
| 결제 시스템 | ❌ 없음 |
| 랭킹 시스템 | ❌ 없음 |

---

## 핵심 파일 위치

### Models
```
/app/models/prediction.rb          # 핵심 모델 (확장 필요)
```

### Views & Components
```
/app/views/components/atoms/       # Button, Typography, Icon 등
/app/views/components/molecules/   # FileUploader, AgeSelector 등
/app/views/components/organisms/   # HeroSection, ResultCard 등
```

### Services
```
/app/services/cringe_predictor.rb  # AI 예측 서비스
```

### Configuration
```
/config/routes.rb                  # 라우팅 (확장 필요)
/Gemfile                           # 의존성 (Devise, Stripe 추가 필요)
/db/schema.rb                      # 스키마 (신규 테이블 필요)
```

---

## 비즈니스 컨텍스트

### Gas 앱 성공 요인 분석
1. **학교 기반 네트워크 효과**: 폐쇄적 커뮤니티로 신뢰감 형성
2. **초대 코드 바이럴**: 친구 초대 필수 → FOMO 유발
3. **익명성 + 긍정적 피드백**: 칭찬 투표 → 기분 좋음 → 재방문

### 흑역사 예언자 적용 전략
1. **학교 인증 게이트**: 인증 후에만 랭킹 접근
2. **하이브리드 인증**: 초대 코드 (바이럴) + SMS (진입 장벽 낮춤)
3. **학교간 경쟁**: 좋아요 총합으로 학교 vs 학교 대결
4. **사진 블러 + 결제**: 호기심 유발 → 수익화

---

## 사용자 페르소나

### 1차 타겟: 고등학생 (16-18세)
- SNS 활동 활발
- 친구 그룹 내 바이럴 빠름
- 학교 커뮤니티 소속감 강함

### 2차 타겟: 대학생 (19-24세)
- 흑역사에 대한 향수
- 결제 능력 있음
- 동아리/학과 단위 확산 가능

---

## 성공 지표 (KPI)

| 지표 | 목표 |
|------|------|
| 바이럴 계수 (K-factor) | > 1.5 |
| 학교당 평균 가입자 | > 30명 |
| 일간 활성 사용자 (DAU) | 1,000+ |
| 사진 잠금해제 전환율 | > 5% |
| 초대 코드 사용률 | > 70% |
