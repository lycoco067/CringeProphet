# 1. 워크플로우 기반 컨텍스트 확보

## 프로젝트 개요

**프로젝트명**: 흑역사 예언자 (Cringe Prophet)
**목적**: 과거 사진 + 나이 + 나라를 입력하면 GPT-4 Vision이 그 시대/문화를 반영한 흑역사를 예측하는 바이럴 웹앱

---

## 기존 시스템 현황

### 기술 스택
| 영역 | 기술 |
|-----|-----|
| Framework | Rails 8.1.1 + Hotwire (Turbo + Stimulus) |
| Styling | Tailwind CSS v4 |
| Database | SQLite3 |
| AI | OpenAI GPT-4 Vision (ruby-openai gem) |
| Asset Pipeline | Propshaft + Importmap |
| Background Jobs | Solid Queue |
| Deployment | Kamal (Docker) |

### 디렉토리 구조
```
app/
├── views/
│   └── components/
│       ├── atoms/      # 버튼, 아이콘, 뱃지 등
│       ├── molecules/  # 파일업로더, 나이선택기 등
│       └── organisms/  # 업로드폼, 결과카드 등
├── javascript/
│   └── controllers/    # Stimulus 컨트롤러
└── assets/
    └── stylesheets/
        └── theme.css   # 디자인 토큰
```

### 기존 컴포넌트
- **Atoms**: button, icon, spinner, badge, progress_bar, slider, image, typography
- **Molecules**: social_proof, loading_message, result_item, share_button_group, step_indicator, age_selector, file_uploader
- **Organisms**: upload_form, loading_screen, share_section, result_card, retry_prompt, hero_section

---

## 핵심 워크플로우

```
[사용자 진입] → [사진 업로드] → [나이 입력] → [나라 선택]
    → [GPT-4 Vision 분석] → [흑역사 생성] → [결과 카드] → [SNS 공유]
```

### 페이지 플로우
| 경로 | 설명 | 상태 |
|-----|-----|-----|
| `/` | 랜딩 페이지 (Hero + CTA) | 구현 필요 |
| `/predict` | 입력 폼 (사진 + 나이 + 나라) | 구현 필요 |
| `/result/:id` | 결과 카드 + 공유 버튼 | 구현 필요 |
| `/styleguide` | 컴포넌트 미리보기 | 완료 |

---

## 비즈니스 컨텍스트

### 타겟 사용자
- **주요 타겟**: Gen Z, 밀레니얼
- **특성**: 자기비하 유머 즐김, SNS 공유 활발
- **사용 시나리오**: 친구들과 재미로 공유, 바이럴 콘텐츠 생성

### 핵심 가치 제안
1. **공감**: "아 맞아 ㅋㅋㅋ" 반응 유도
2. **공유성**: 인스타 스토리 최적화 결과 카드
3. **글로벌**: 나라별 시대 문화 반영

### 성공 지표
- SNS 공유율
- 재방문율
- 바이럴 계수

---

## 기술적 제약사항

1. **비로그인 서비스**: 인증 불필요, URL로 결과 공유
2. **이미지 처리**: ActiveStorage 사용, GPT-4 Vision API 호출
3. **반응형**: 모바일 퍼스트 (인스타 스토리 1080x1920)
4. **성능**: 이미지 분석 3-5초 내 완료 목표
