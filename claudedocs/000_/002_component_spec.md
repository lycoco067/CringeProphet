# 002 Component Spec

## Atomic Design 구조

---

## 1. Atoms (원자)

### 버튼
```
Button
- variant: primary / secondary / ghost
- size: sm / md / lg
- disabled: boolean
- loading: boolean
```

### 입력
```
FileInput
- accept: image/*
- preview: boolean
- placeholder: string

Select
- options: array
- placeholder: string
- icon: boolean (국기 등)

Slider
- min: number
- max: number
- value: number
- label: string
```

### 텍스트
```
Heading
- level: h1 / h2 / h3
- align: left / center

Text
- size: sm / md / lg
- color: default / muted / accent

Label
- text: string
- required: boolean
```

### 아이콘
```
Icon
- name: string (tabler icons)
- size: sm / md / lg
- color: string
```

### 뱃지
```
Badge
- variant: grade (SSS/S/A/B/C)
- size: sm / md
```

### 프로그레스
```
ProgressBar
- value: number (0-1000)
- max: 1000
- showLabel: boolean
```

### 디바이더
```
Divider
- style: solid / dashed
```

---

## 2. Molecules (분자)

### 폼 필드
```
FormField
- label: string
- input: Atom (FileInput / Select / Slider)
- error: string
- hint: string
```

### 사진 업로더
```
PhotoUploader
- preview: Image
- placeholder: "사진을 올려주세요"
- onUpload: function
- onRemove: function
```

### 나이 선택기
```
AgeSelector
- value: number
- onChange: function
- showYear: boolean (계산된 연도 표시)
```

### 나라 선택기
```
CountrySelector
- value: string
- onChange: function
- options: [
    { code: 'kr', flag: '🇰🇷', label: '한국' },
    { code: 'us', flag: '🇺🇸', label: '미국' },
    { code: 'jp', flag: '🇯🇵', label: '일본' },
    { code: 'uk', flag: '🇬🇧', label: '영국' },
    { code: 'cn', flag: '🇨🇳', label: '중국' },
    { code: 'other', flag: '🌍', label: '기타' }
  ]
```

### 흑역사 아이템
```
CringeItem
- emoji: string (✓)
- text: string (2줄)
```

### 점수 표시
```
ScoreDisplay
- score: number
- maxScore: 1000
- grade: string (SSS/S/A/B/C)
- percentile: number
```

### 공유 버튼 그룹
```
ShareButtons
- onSave: function
- onShare: function (카카오, 인스타)
- onCopyLink: function
```

### 로딩 스피너
```
LoadingSpinner
- text: string ("예언 중...")
- messages: array (랜덤 표시용)
```

---

## 3. Organisms (유기체)

### 예측 폼
```
PredictionForm
├── PhotoUploader
├── AgeSelector
├── CountrySelector
└── Button (예언 받기)
```

### 결과 카드
```
ResultCard (1080x1920)
├── Header
│   └── "🔮 판정 결과"
├── AgeTitle
│   └── "{age}살의 당신, 우린 다 알고 있습니다."
├── CringeList
│   ├── CringeItem x 4
├── Divider
├── ScoreSection
│   ├── ScoreDisplay
│   └── Grade + Percentile
├── ClosingQuote
│   └── "뼈때리는 한마디"
└── Footer
    ├── @cringeprophet
    └── 나도 해보기 → cringeprophet.com
```

### 로딩 화면
```
LoadingScreen
├── Icon (🔮 애니메이션)
├── LoadingSpinner
└── RandomMessages
    - "과거를 들여다보는 중..."
    - "흑역사 발굴 중..."
    - "민망함 수치 측정 중..."
```

### 헤더
```
Header
├── Logo
└── Navigation (optional)
```

### 푸터
```
Footer
├── Copyright
├── Links (이용약관, 개인정보)
└── Social
```

---

## 4. Templates (템플릿)

### 기본 레이아웃
```
BaseLayout
├── Header
├── Main (slot)
└── Footer
```

### 센터 레이아웃
```
CenterLayout
└── Content (centered, max-width)
```

---

## 5. Pages (페이지)

### 랜딩 페이지 `/`
```
LandingPage
├── Hero
│   ├── Logo (🔮)
│   ├── Title ("흑역사 예언자")
│   ├── Subtitle ("과거 사진만 올리면 AI가 너의 흑역사를 예언해줄게")
│   └── Button ("시작하기")
├── Stats (optional)
│   └── "지금까지 OOO개의 흑역사가 예언되었습니다"
└── Footer
```

### 예측 페이지 `/predict`
```
PredictPage
├── Header
├── PredictionForm
│   ├── PhotoUploader
│   ├── AgeSelector
│   ├── CountrySelector
│   └── SubmitButton
└── Footer
```

### 로딩 페이지 `/predict/loading`
```
LoadingPage
└── LoadingScreen
```

### 결과 페이지 `/result/:id`
```
ResultPage
├── Header
├── ResultCard
├── ShareButtons
├── RetryButton ("다시 해보기")
└── Footer
```

---

## 컴포넌트 목록 요약

### Atoms (11개)
- Button
- FileInput
- Select
- Slider
- Heading
- Text
- Label
- Icon
- Badge
- ProgressBar
- Divider

### Molecules (8개)
- FormField
- PhotoUploader
- AgeSelector
- CountrySelector
- CringeItem
- ScoreDisplay
- ShareButtons
- LoadingSpinner

### Organisms (5개)
- PredictionForm
- ResultCard
- LoadingScreen
- Header
- Footer

### Templates (2개)
- BaseLayout
- CenterLayout

### Pages (4개)
- LandingPage
- PredictPage
- LoadingPage
- ResultPage

---

## 파일 구조 (Rails)

```
app/views/
├── layouts/
│   └── application.html.erb
├── components/
│   ├── atoms/
│   │   ├── _button.html.erb
│   │   ├── _file_input.html.erb
│   │   ├── _select.html.erb
│   │   ├── _slider.html.erb
│   │   ├── _heading.html.erb
│   │   ├── _text.html.erb
│   │   ├── _label.html.erb
│   │   ├── _icon.html.erb
│   │   ├── _badge.html.erb
│   │   ├── _progress_bar.html.erb
│   │   └── _divider.html.erb
│   ├── molecules/
│   │   ├── _form_field.html.erb
│   │   ├── _photo_uploader.html.erb
│   │   ├── _age_selector.html.erb
│   │   ├── _country_selector.html.erb
│   │   ├── _cringe_item.html.erb
│   │   ├── _score_display.html.erb
│   │   ├── _share_buttons.html.erb
│   │   └── _loading_spinner.html.erb
│   └── organisms/
│       ├── _prediction_form.html.erb
│       ├── _result_card.html.erb
│       ├── _loading_screen.html.erb
│       ├── _header.html.erb
│       └── _footer.html.erb
├── pages/
│   └── home/
│       └── index.html.erb
├── predictions/
│   ├── new.html.erb
│   ├── loading.html.erb
│   └── show.html.erb
```

---

## Stimulus Controllers

```
app/javascript/controllers/
├── photo_upload_controller.js    # 사진 업로드 + 미리보기
├── age_selector_controller.js    # 나이 선택 + 연도 계산
├── prediction_form_controller.js # 폼 제출 + 로딩
├── result_card_controller.js     # 카드 캡처 (html2canvas)
├── share_controller.js           # 공유 기능
└── loading_controller.js         # 로딩 메시지 랜덤
```
