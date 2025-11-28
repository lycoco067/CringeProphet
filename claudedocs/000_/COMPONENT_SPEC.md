# 컴포넌트 기획서: AI 흑역사 예언자

## 📋 개요

### 목적
16personalities.com을 레퍼런스로 한 바이럴 테스트 앱의 컴포넌트 시스템 정의

### 디자인 원칙
1. **모바일 퍼스트** - 90% 모바일 접속 가정
2. **빠른 플로우** - 3단계 이내 결과 도달
3. **공유 최적화** - 결과물이 그 자체로 콘텐츠
4. **재미있는 톤** - 진지하지 않고 장난스러운 느낌

### 컬러 시스템
```css
/* Primary */
--color-primary: #7C3AED;        /* 보라 - 신비로운 예언 느낌 */
--color-primary-light: #A78BFA;
--color-primary-dark: #5B21B6;

/* Secondary */
--color-secondary: #F59E0B;      /* 주황 - 재미, 에너지 */
--color-secondary-light: #FCD34D;

/* Neutral */
--color-bg: #0F0F1A;             /* 다크 배경 */
--color-surface: #1A1A2E;        /* 카드 배경 */
--color-text: #FFFFFF;
--color-text-muted: #9CA3AF;

/* Accent */
--color-success: #10B981;
--color-error: #EF4444;
```

### 타이포그래피
```css
/* Font Family */
--font-display: 'Pretendard', sans-serif;

/* Font Sizes */
--text-xs: 12px;
--text-sm: 14px;
--text-base: 16px;
--text-lg: 18px;
--text-xl: 20px;
--text-2xl: 24px;
--text-3xl: 30px;
--text-4xl: 36px;

/* Font Weights */
--font-normal: 400;
--font-medium: 500;
--font-semibold: 600;
--font-bold: 700;
```

### 간격 시스템
```css
--space-1: 4px;
--space-2: 8px;
--space-3: 12px;
--space-4: 16px;
--space-5: 20px;
--space-6: 24px;
--space-8: 32px;
--space-10: 40px;
--space-12: 48px;
--space-16: 64px;
```

---

## 🧱 1단계: Atoms (기본 요소)

### 1.1 Button

#### 설명
모든 클릭 액션에 사용되는 기본 버튼 컴포넌트

#### Variants
| Variant | 용도 | 스타일 |
|---------|------|--------|
| `primary` | 주요 CTA (예언받기) | 보라 배경, 흰 텍스트, 그라데이션 |
| `secondary` | 보조 액션 (다시하기) | 투명 배경, 보라 테두리 |
| `ghost` | 텍스트 액션 (공유) | 투명, 텍스트만 |
| `social` | SNS 공유 | 각 SNS 브랜드 컬러 |

#### Props
```typescript
interface ButtonProps {
  variant: 'primary' | 'secondary' | 'ghost' | 'social';
  size: 'sm' | 'md' | 'lg';
  icon?: ReactNode;
  iconPosition?: 'left' | 'right';
  loading?: boolean;
  disabled?: boolean;
  fullWidth?: boolean;
  onClick: () => void;
  children: ReactNode;
}
```

#### 크기 스펙
| Size | Height | Padding | Font Size |
|------|--------|---------|-----------|
| `sm` | 36px | 12px 16px | 14px |
| `md` | 44px | 14px 24px | 16px |
| `lg` | 52px | 16px 32px | 18px |

#### 상태
- `default`: 기본 상태
- `hover`: 밝기 110%, scale 1.02
- `active`: 밝기 90%, scale 0.98
- `disabled`: opacity 0.5, cursor not-allowed
- `loading`: 스피너 표시, 텍스트 숨김

#### 디자인 스펙
```css
/* Primary Button */
.button-primary {
  background: linear-gradient(135deg, #7C3AED 0%, #A78BFA 100%);
  color: white;
  border-radius: 12px;
  font-weight: 600;
  box-shadow: 0 4px 14px rgba(124, 58, 237, 0.4);
  transition: all 0.2s ease;
}

.button-primary:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(124, 58, 237, 0.5);
}
```

---

### 1.2 Typography

#### 설명
텍스트 렌더링을 위한 기본 컴포넌트

#### Variants
| Variant | 용도 | 스타일 |
|---------|------|--------|
| `h1` | 페이지 타이틀 | 36px, Bold |
| `h2` | 섹션 타이틀 | 24px, SemiBold |
| `h3` | 카드 타이틀 | 20px, SemiBold |
| `body` | 본문 텍스트 | 16px, Normal |
| `caption` | 부가 정보 | 14px, Normal, Muted |
| `label` | 입력 레이블 | 14px, Medium |

#### Props
```typescript
interface TypographyProps {
  variant: 'h1' | 'h2' | 'h3' | 'body' | 'caption' | 'label';
  color?: 'default' | 'muted' | 'primary' | 'secondary';
  align?: 'left' | 'center' | 'right';
  children: ReactNode;
}
```

---

### 1.3 Icon

#### 설명
앱 전체에서 사용되는 아이콘 시스템

#### 필수 아이콘 목록
| Icon | 용도 | 소스 |
|------|------|------|
| `upload` | 파일 업로드 | Lucide |
| `image` | 이미지 표시 | Lucide |
| `share` | 공유하기 | Lucide |
| `download` | 다운로드 | Lucide |
| `arrow-right` | 다음 단계 | Lucide |
| `arrow-left` | 이전 단계 | Lucide |
| `sparkles` | 예언/마법 효과 | Lucide |
| `refresh` | 다시하기 | Lucide |
| `x` | 닫기 | Lucide |
| `check` | 완료 | Lucide |

#### Props
```typescript
interface IconProps {
  name: string;
  size?: 'sm' | 'md' | 'lg' | 'xl';
  color?: string;
}
```

#### 크기 스펙
| Size | Dimension |
|------|-----------|
| `sm` | 16px |
| `md` | 20px |
| `lg` | 24px |
| `xl` | 32px |

---

### 1.4 Spinner

#### 설명
로딩 상태를 표시하는 애니메이션 컴포넌트

#### Props
```typescript
interface SpinnerProps {
  size?: 'sm' | 'md' | 'lg';
  color?: 'primary' | 'white';
}
```

#### 디자인 스펙
```css
.spinner {
  border: 3px solid rgba(124, 58, 237, 0.2);
  border-top-color: #7C3AED;
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}
```

---

### 1.5 Badge

#### 설명
상태나 카테고리를 표시하는 작은 태그

#### Variants
| Variant | 용도 | 스타일 |
|---------|------|--------|
| `default` | 일반 태그 | 회색 배경 |
| `primary` | 강조 태그 | 보라 배경 |
| `hot` | 인기 표시 | 주황 배경 |
| `new` | 신규 표시 | 초록 배경 |

#### Props
```typescript
interface BadgeProps {
  variant: 'default' | 'primary' | 'hot' | 'new';
  children: ReactNode;
}
```

#### 디자인 스펙
```css
.badge {
  display: inline-flex;
  align-items: center;
  padding: 4px 8px;
  border-radius: 9999px;
  font-size: 12px;
  font-weight: 500;
}
```

---

### 1.6 ProgressBar

#### 설명
단계 진행률을 시각적으로 표시

#### Props
```typescript
interface ProgressBarProps {
  current: number;  // 현재 단계 (1-3)
  total: number;    // 전체 단계 수
}
```

#### 디자인 스펙
```css
.progress-bar {
  height: 4px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 2px;
  overflow: hidden;
}

.progress-bar-fill {
  height: 100%;
  background: linear-gradient(90deg, #7C3AED, #A78BFA);
  transition: width 0.3s ease;
}
```

---

### 1.7 Slider

#### 설명
나이 선택을 위한 슬라이더 컴포넌트

#### Props
```typescript
interface SliderProps {
  min: number;
  max: number;
  value: number;
  onChange: (value: number) => void;
  step?: number;
}
```

#### 디자인 스펙
```css
.slider {
  -webkit-appearance: none;
  width: 100%;
  height: 8px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 4px;
}

.slider::-webkit-slider-thumb {
  -webkit-appearance: none;
  width: 24px;
  height: 24px;
  background: #7C3AED;
  border-radius: 50%;
  cursor: pointer;
  box-shadow: 0 2px 8px rgba(124, 58, 237, 0.5);
}
```

---

### 1.8 Image

#### 설명
이미지 표시를 위한 기본 컴포넌트

#### Props
```typescript
interface ImageProps {
  src: string;
  alt: string;
  size?: 'sm' | 'md' | 'lg' | 'full';
  rounded?: 'none' | 'md' | 'lg' | 'full';
  objectFit?: 'cover' | 'contain';
}
```

---

## 🔗 2단계: Molecules (조합 요소)

### 2.1 FileUploader

#### 설명
사진 업로드를 위한 드래그앤드롭 영역

#### 구성 Atoms
- Icon (upload)
- Typography (body, caption)
- Button (secondary)

#### Props
```typescript
interface FileUploaderProps {
  onFileSelect: (file: File) => void;
  accept?: string;           // "image/*"
  maxSize?: number;          // bytes
  previewUrl?: string;       // 미리보기 이미지
}
```

#### 상태
| State | 설명 | 스타일 |
|-------|------|--------|
| `idle` | 기본 상태 | 점선 테두리 |
| `dragover` | 드래그 중 | 보라 테두리, 배경 하이라이트 |
| `uploaded` | 업로드 완료 | 이미지 미리보기 표시 |
| `error` | 에러 발생 | 빨강 테두리, 에러 메시지 |

#### 디자인 스펙
```
┌─────────────────────────────────┐
│                                 │
│         📷 (아이콘)             │
│                                 │
│   사진을 여기에 드래그하거나    │
│                                 │
│      [파일 선택] (버튼)         │
│                                 │
│   JPG, PNG (최대 10MB)         │
│                                 │
└─────────────────────────────────┘

크기: width 100%, height 240px
테두리: 2px dashed rgba(255,255,255,0.2)
모서리: border-radius 16px
```

#### 코드 구조
```typescript
const FileUploader = ({ onFileSelect, previewUrl }: FileUploaderProps) => {
  return (
    <div className="file-uploader">
      {previewUrl ? (
        <div className="preview">
          <Image src={previewUrl} />
          <Button variant="ghost" icon={<X />}>변경</Button>
        </div>
      ) : (
        <div className="upload-area">
          <Icon name="upload" size="xl" />
          <Typography variant="body">사진을 여기에 드래그하거나</Typography>
          <Button variant="secondary">파일 선택</Button>
          <Typography variant="caption" color="muted">
            JPG, PNG (최대 10MB)
          </Typography>
        </div>
      )}
    </div>
  );
};
```

---

### 2.2 AgeSelector

#### 설명
나이 선택 슬라이더와 연도 표시 컴포넌트

#### 구성 Atoms
- Slider
- Typography (h3, body, caption)

#### Props
```typescript
interface AgeSelectorProps {
  value: number;
  onChange: (age: number) => void;
  minAge?: number;    // default: 5
  maxAge?: number;    // default: 30
}
```

#### 계산 로직
```typescript
// 현재 연도 기준 해당 나이였던 연도 계산
const calculateYear = (age: number): number => {
  const currentYear = new Date().getFullYear();
  const birthYear = currentYear - age;
  return birthYear + age; // 그 나이였던 연도
};

// 예: 13살 입력 → "2011년쯤" (2024 - 13 = 2011)
```

#### 디자인 스펙
```
┌─────────────────────────────────┐
│                                 │
│    이때 몇 살이었어? (타이틀)   │
│                                 │
│  ◀───────●──────────────────▶  │
│                                 │
│          13살 (강조)            │
│       (2011년쯤) (muted)        │
│                                 │
└─────────────────────────────────┘
```

---

### 2.3 SocialProof

#### 설명
총 예언 수를 표시하여 신뢰감 제공

#### 구성 Atoms
- Icon (sparkles)
- Typography (body)

#### Props
```typescript
interface SocialProofProps {
  count: number;
  animated?: boolean;   // 숫자 카운트업 애니메이션
}
```

#### 디자인 스펙
```
✨ 1,234,567명이 예언 받았어요

- 아이콘: sparkles, 보라색
- 숫자: 볼드, 1000단위 콤마
- 애니메이션: 0부터 카운트업 (2초)
```

---

### 2.4 LoadingMessage

#### 설명
로딩 중 재미있는 메시지를 롤링 표시

#### 구성 Atoms
- Spinner
- Typography (body)

#### Props
```typescript
interface LoadingMessageProps {
  messages?: string[];
  interval?: number;    // ms, default: 2000
}
```

#### 기본 메시지 목록
```typescript
const defaultMessages = [
  "과거를 들여다보는 중...",
  "흑역사 발굴 중...",
  "민망함 수치 측정 중...",
  "기억 저편을 뒤지는 중...",
  "예언 수정구슬 닦는 중...",
  "당신의 과거가 보여요...",
];
```

#### 디자인 스펙
```
┌─────────────────────────────────┐
│                                 │
│           🔮 (스피너)           │
│                                 │
│     흑역사 발굴 중... (롤링)    │
│                                 │
└─────────────────────────────────┘

- 메시지: fade in/out 전환
- 간격: 2초마다 변경
```

---

### 2.5 ResultItem

#### 설명
흑역사 예측 한 줄을 표시하는 컴포넌트

#### 구성 Atoms
- Typography (body)
- Badge (optional)

#### Props
```typescript
interface ResultItemProps {
  emoji: string;
  category: string;
  prediction: string;
}
```

#### 디자인 스펙
```
┌─────────────────────────────────┐
│ 🎵  빅뱅 "거짓말" 들으면서      │
│     운명이라 생각함              │
└─────────────────────────────────┘

- emoji: 24px
- category: hidden (emoji로 대체)
- prediction: 16px, line-height 1.5
- 배경: rgba(255,255,255,0.05)
- 모서리: 12px
- 패딩: 16px
```

---

### 2.6 ShareButtonGroup

#### 설명
공유 버튼들을 그룹화한 컴포넌트

#### 구성 Atoms
- Button (social variant) × 3

#### Props
```typescript
interface ShareButtonGroupProps {
  onSave: () => void;
  onShareKakao: () => void;
  onShareInstagram: () => void;
  onCopyLink: () => void;
}
```

#### 디자인 스펙
```
┌─────────────────────────────────┐
│                                 │
│  [💾 저장] [📱 카톡] [📸 인스타]│
│                                 │
│         [🔗 링크 복사]          │
│                                 │
└─────────────────────────────────┘

- 상단: 3개 버튼 가로 배치, gap 12px
- 하단: 링크 복사 풀 너비
- 버튼 스타일: 각 플랫폼 브랜드 컬러
```

---

### 2.7 StepIndicator

#### 설명
현재 진행 단계를 표시

#### 구성 Atoms
- ProgressBar
- Typography (caption)

#### Props
```typescript
interface StepIndicatorProps {
  current: number;
  total: number;
  labels?: string[];  // ["사진 선택", "나이 입력", "결과 확인"]
}
```

#### 디자인 스펙
```
┌─────────────────────────────────┐
│  1/3 · 사진 선택                │
│  ████████░░░░░░░░░░░░░░░░░░░░░  │
└─────────────────────────────────┘
```

---

## 🏗 3단계: Organisms (페이지 섹션)

### 3.1 HeroSection

#### 설명
랜딩 페이지의 메인 히어로 영역

#### 구성 Molecules
- SocialProof
- Typography (h1, body)
- Button (primary)
- Icon (sparkles - 장식용)

#### Props
```typescript
interface HeroSectionProps {
  totalCount: number;
  onStart: () => void;
}
```

#### 디자인 스펙
```
┌─────────────────────────────────┐
│                                 │
│         ✨ (장식)               │
│                                 │
│      🔮 흑역사 예언자           │
│                                 │
│   과거 사진만 올리면            │
│   AI가 너의 흑역사를            │
│   예언해줄게                    │
│                                 │
│      [예언 받으러 가기]         │
│                                 │
│  ✨ 1,234,567명이 예언 받았어요 │
│                                 │
└─────────────────────────────────┘

- 배경: 그라데이션 + 파티클 애니메이션
- 타이틀: 36px, Bold, 그라데이션 텍스트
- 버튼: Primary, Large
- 높이: 100vh (풀스크린)
```

#### 애니메이션
- 타이틀: fade in + slide up (0.5s)
- 설명: fade in + slide up (0.7s, delay 0.2s)
- 버튼: fade in + scale (0.5s, delay 0.4s)
- 파티클: 배경에 떠다니는 ✨ 효과

---

### 3.2 UploadForm

#### 설명
사진 업로드 + 나이 선택 폼

#### 구성 Molecules
- StepIndicator
- FileUploader
- AgeSelector
- Button (primary)

#### Props
```typescript
interface UploadFormProps {
  onSubmit: (file: File, age: number) => void;
}
```

#### 상태 관리
```typescript
const [file, setFile] = useState<File | null>(null);
const [previewUrl, setPreviewUrl] = useState<string>('');
const [age, setAge] = useState<number>(13);
const [step, setStep] = useState<1 | 2>(1);  // 1: 사진, 2: 나이
```

#### 디자인 스펙
```
┌─────────────────────────────────┐
│  ← 뒤로                         │
│                                 │
│  1/2 · 사진 선택                │
│  ████████████░░░░░░░░░░░░░░░░░  │
│                                 │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  │    📷 (업로드 영역)     │   │
│  │                         │   │
│  └─────────────────────────┘   │
│                                 │
│        [다음] (비활성)          │
│                                 │
└─────────────────────────────────┘

사진 선택 후 →

┌─────────────────────────────────┐
│  ← 뒤로                         │
│                                 │
│  2/2 · 나이 선택                │
│  ██████████████████████████░░░  │
│                                 │
│  ┌─────────────────────────┐   │
│  │  [사진 미리보기]        │   │
│  └─────────────────────────┘   │
│                                 │
│    이때 몇 살이었어?            │
│  ◀───────●──────────────────▶  │
│          13살                   │
│       (2011년쯤)                │
│                                 │
│        [예언 받기]              │
│                                 │
└─────────────────────────────────┘
```

---

### 3.3 LoadingScreen

#### 설명
AI 분석 중 표시되는 로딩 화면

#### 구성 Molecules
- LoadingMessage
- ProgressBar (불확정 애니메이션)

#### Props
```typescript
interface LoadingScreenProps {
  // 별도 props 없음, 내부 상태로 관리
}
```

#### 디자인 스펙
```
┌─────────────────────────────────┐
│                                 │
│                                 │
│                                 │
│            🔮                   │
│     (회전 + 글로우 애니메이션)  │
│                                 │
│     흑역사 발굴 중...           │
│     (메시지 롤링)               │
│                                 │
│  ░░░░░░░░░░░░░░░░░░░░░░░░░░░░  │
│     (불확정 프로그레스바)       │
│                                 │
│                                 │
└─────────────────────────────────┘

- 배경: 다크 + 미묘한 그라데이션 애니메이션
- 아이콘: 수정구슬 이미지 또는 이모지
- 애니메이션: 회전 + 펄스 + 글로우
- 시간: 최소 2초 (API 응답과 무관하게 UX용)
```

---

### 3.4 ResultCard ⭐ (핵심 컴포넌트)

#### 설명
공유용 결과 카드 이미지 - 바이럴의 핵심

#### 구성 Molecules
- Image (업로드한 사진)
- ResultItem × 5
- Typography (연도, 나이)
- 브랜드 워터마크

#### Props
```typescript
interface ResultCardProps {
  imageUrl: string;
  age: number;
  year: number;
  predictions: {
    emoji: string;
    category: string;
    text: string;
  }[];
}
```

#### 디자인 스펙 (1080x1920 - 인스타 스토리 최적화)
```
┌─────────────────────────────────┐
│                                 │
│   ┌─────────────────────────┐  │
│   │                         │  │
│   │   [업로드한 사진]       │  │
│   │   (정사각형 크롭)       │  │
│   │                         │  │
│   └─────────────────────────┘  │
│                                 │
│      2011년, 13살의 당신은     │
│           분명...               │
│                                 │
│   ┌─────────────────────────┐  │
│   │ 🎵 빅뱅 "거짓말" 들으면서│  │
│   │    운명이라 생각함       │  │
│   └─────────────────────────┘  │
│                                 │
│   ┌─────────────────────────┐  │
│   │ 💬 버디버디 상메:       │  │
│   │    "...웃는게웃는게     │  │
│   │     아니야..."          │  │
│   └─────────────────────────┘  │
│                                 │
│   ┌─────────────────────────┐  │
│   │ 📸 싸이월드 대문사진    │  │
│   │    셀카 각도 연구 중    │  │
│   └─────────────────────────┘  │
│                                 │
│   ┌─────────────────────────┐  │
│   │ ✍️ 일기장에 "난 왜 이렇게│  │
│   │    남들과 다를까" 씀    │  │
│   └─────────────────────────┘  │
│                                 │
│   ┌─────────────────────────┐  │
│   │ 🎮 메이플 닉네임:       │  │
│   │    xX흑장미기사Xx       │  │
│   └─────────────────────────┘  │
│                                 │
│                                 │
│      🔮 흑역사예언자           │
│      darkhistory.ai            │
│                                 │
└─────────────────────────────────┘

스타일:
- 배경: 그라데이션 (다크 보라 → 검정)
- 사진: 280x280, border-radius 20px, 그림자
- 타이틀: 24px, 흰색, text-shadow
- 결과 아이템: 반투명 배경 카드
- 워터마크: 하단 중앙, opacity 0.8
```

#### 이미지 생성 로직
```typescript
import html2canvas from 'html2canvas';

const generateResultImage = async (cardRef: HTMLDivElement): Promise<Blob> => {
  const canvas = await html2canvas(cardRef, {
    scale: 2,  // 고해상도
    backgroundColor: null,
    useCORS: true,
  });

  return new Promise((resolve) => {
    canvas.toBlob((blob) => resolve(blob!), 'image/png', 1.0);
  });
};
```

---

### 3.5 ShareSection

#### 설명
결과 표시 + 공유 기능 통합 섹션

#### 구성 Organisms/Molecules
- ResultCard
- ShareButtonGroup
- Button (다시하기, 친구 흑역사 보기)

#### Props
```typescript
interface ShareSectionProps {
  result: ResultData;
  onRetry: () => void;
  onInviteFriend: () => void;
}
```

#### 디자인 스펙
```
┌─────────────────────────────────┐
│                                 │
│   ┌─────────────────────────┐  │
│   │                         │  │
│   │    [결과 카드 미리보기] │  │
│   │                         │  │
│   └─────────────────────────┘  │
│                                 │
│  [💾 저장] [📱 카톡] [📸 인스타]│
│                                 │
│         [🔗 링크 복사]          │
│                                 │
│  ─────────────────────────────  │
│                                 │
│        [🔄 다시 해보기]         │
│                                 │
│     [👀 친구 흑역사도 보기]     │
│                                 │
└─────────────────────────────────┘
```

---

### 3.6 RetryPrompt

#### 설명
다시 하기 및 친구 초대 유도 섹션

#### 구성 Atoms/Molecules
- Typography
- Button

#### Props
```typescript
interface RetryPromptProps {
  onRetry: () => void;
  onInviteFriend: () => void;
  shareUrl: string;
}
```

#### 바이럴 포인트
- "친구 흑역사도 궁금하지 않아?" 카피
- 링크 공유 시 친구가 바로 시작할 수 있게
- 카카오톡 공유 템플릿에 "OO님이 흑역사 예언을 받았어요" 메시지

---

## 📱 반응형 브레이크포인트

```css
/* Mobile First */
--breakpoint-sm: 640px;   /* 큰 모바일 */
--breakpoint-md: 768px;   /* 태블릿 */
--breakpoint-lg: 1024px;  /* 데스크탑 */
```

### 모바일 (기본)
- 풀 너비 레이아웃
- 세로 스크롤 중심
- 터치 친화적 버튼 크기 (최소 44px)

### 태블릿/데스크탑
- 최대 너비 480px 컨테이너
- 중앙 정렬
- 모바일과 동일한 UX 유지 (의도적)

---

## 🎬 애니메이션 가이드

### 페이지 전환
```css
.page-enter {
  opacity: 0;
  transform: translateX(20px);
}

.page-enter-active {
  opacity: 1;
  transform: translateX(0);
  transition: all 0.3s ease-out;
}
```

### 버튼 호버
```css
.button:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(124, 58, 237, 0.4);
}
```

### 결과 아이템 등장
```css
.result-item {
  opacity: 0;
  transform: translateY(20px);
  animation: fadeInUp 0.5s ease forwards;
  animation-delay: calc(var(--index) * 0.1s);
}

@keyframes fadeInUp {
  to {
    opacity: 1;
    transform: translateY(0);
  }
}
```

### 로딩 메시지 전환
```css
.loading-message {
  animation: fadeInOut 2s ease infinite;
}

@keyframes fadeInOut {
  0%, 100% { opacity: 0; }
  20%, 80% { opacity: 1; }
}
```

---

## 📁 파일 구조

```
src/
├── components/
│   ├── atoms/
│   │   ├── Button.tsx
│   │   ├── Typography.tsx
│   │   ├── Icon.tsx
│   │   ├── Spinner.tsx
│   │   ├── Badge.tsx
│   │   ├── ProgressBar.tsx
│   │   ├── Slider.tsx
│   │   └── Image.tsx
│   │
│   ├── molecules/
│   │   ├── FileUploader.tsx
│   │   ├── AgeSelector.tsx
│   │   ├── SocialProof.tsx
│   │   ├── LoadingMessage.tsx
│   │   ├── ResultItem.tsx
│   │   ├── ShareButtonGroup.tsx
│   │   └── StepIndicator.tsx
│   │
│   └── organisms/
│       ├── HeroSection.tsx
│       ├── UploadForm.tsx
│       ├── LoadingScreen.tsx
│       ├── ResultCard.tsx
│       ├── ShareSection.tsx
│       └── RetryPrompt.tsx
│
├── styles/
│   ├── globals.css
│   ├── variables.css
│   └── animations.css
│
└── pages/
    ├── index.tsx         # 랜딩 (HeroSection)
    ├── upload.tsx        # 업로드 (UploadForm)
    ├── loading.tsx       # 로딩 (LoadingScreen)
    └── result.tsx        # 결과 (ShareSection)
```

---

## ✅ 체크리스트

### Atoms
- [ ] Button (4 variants, 3 sizes)
- [ ] Typography (6 variants)
- [ ] Icon (10개 아이콘)
- [ ] Spinner (2 sizes)
- [ ] Badge (4 variants)
- [ ] ProgressBar
- [ ] Slider
- [ ] Image

### Molecules
- [ ] FileUploader
- [ ] AgeSelector
- [ ] SocialProof
- [ ] LoadingMessage
- [ ] ResultItem
- [ ] ShareButtonGroup
- [ ] StepIndicator

### Organisms
- [ ] HeroSection
- [ ] UploadForm
- [ ] LoadingScreen
- [ ] ResultCard ⭐
- [ ] ShareSection
- [ ] RetryPrompt

### 페이지
- [ ] 랜딩 페이지
- [ ] 업로드 페이지
- [ ] 로딩 페이지
- [ ] 결과 페이지

### 기능
- [ ] 이미지 업로드
- [ ] 나이 선택 → 연도 계산
- [ ] GPT-4 API 연동
- [ ] 결과 카드 이미지 생성
- [ ] 이미지 저장
- [ ] 카카오톡 공유
- [ ] 인스타그램 공유
- [ ] 링크 복사
