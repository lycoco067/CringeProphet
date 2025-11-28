# 2. 요구사항(Requirement) 정의

## 기능 요구사항 (Functional Requirements)

### FR-001: 사용자 인증 시스템
| ID | 요구사항 | 우선순위 |
|----|----------|----------|
| FR-001-1 | 이메일/비밀번호로 회원가입 가능 | P0 |
| FR-001-2 | 소셜 로그인 (카카오/구글) | P2 |
| FR-001-3 | 비밀번호 재설정 기능 | P1 |
| FR-001-4 | 로그아웃 기능 | P0 |

### FR-002: 학교 인증 시스템
| ID | 요구사항 | 우선순위 |
|----|----------|----------|
| FR-002-1 | 지역 선택 UI | P0 |
| FR-002-2 | 학교 선택 UI (지역별 필터) | P0 |
| FR-002-3 | 초대 코드로 인증 | P0 |
| FR-002-4 | SMS로 인증 (Twilio) | P1 |
| FR-002-5 | 실명 입력 | P0 |
| FR-002-6 | 인증 완료 후 학교별 메뉴 접근 | P0 |

### FR-003: 랭킹 시스템
| ID | 요구사항 | 우선순위 |
|----|----------|----------|
| FR-003-1 | 추천 탭 (연예인 콘텐츠) | P1 |
| FR-003-2 | 학교별 탭 (내 학교 랭킹) | P0 |
| FR-003-3 | 흑역사 TOP 탭 (전체 cringe_score 순) | P0 |
| FR-003-4 | 학교전 탭 (학교간 좋아요 경쟁) | P0 |
| FR-003-5 | 등급별 필터 (SSS/S/A/B/C) | P1 |
| FR-003-6 | 기간 필터 (주간/월간/전체) | P1 |

### FR-004: 좋아요 시스템
| ID | 요구사항 | 우선순위 |
|----|----------|----------|
| FR-004-1 | 공개된 카드에 좋아요 토글 | P0 |
| FR-004-2 | 실시간 좋아요 카운트 업데이트 | P0 |
| FR-004-3 | 중복 좋아요 방지 | P0 |
| FR-004-4 | 학교 인증 유저만 좋아요 가능 | P0 |

### FR-005: 댓글 시스템
| ID | 요구사항 | 우선순위 |
|----|----------|----------|
| FR-005-1 | 공개된 카드에 댓글 작성 | P1 |
| FR-005-2 | 대댓글 지원 (1depth) | P1 |
| FR-005-3 | 익명/실명 선택 | P1 |
| FR-005-4 | 댓글 좋아요 | P2 |
| FR-005-5 | 댓글 신고 기능 | P1 |

### FR-006: 결제 시스템
| ID | 요구사항 | 우선순위 |
|----|----------|----------|
| FR-006-1 | 블러된 사진 $4.99 결제로 해제 | P1 |
| FR-006-2 | Stripe 결제 연동 | P1 |
| FR-006-3 | 결제 내역 조회 | P2 |

### FR-007: 어드민 기능
| ID | 요구사항 | 우선순위 |
|----|----------|----------|
| FR-007-1 | 연예인 콘텐츠 업로드 | P1 |
| FR-007-2 | 학교 데이터 관리 | P1 |
| FR-007-3 | 신고 내역 관리 | P1 |
| FR-007-4 | 유저 제보 승인/거절 | P2 |

---

## 비기능 요구사항 (Non-Functional Requirements)

### NFR-001: 성능
| ID | 요구사항 | 기준 |
|----|----------|------|
| NFR-001-1 | 페이지 로드 시간 | < 2초 |
| NFR-001-2 | 좋아요 응답 시간 | < 200ms |
| NFR-001-3 | 무한 스크롤 로딩 | < 500ms |

### NFR-002: 보안
| ID | 요구사항 | 기준 |
|----|----------|------|
| NFR-002-1 | HTTPS 필수 | 전체 |
| NFR-002-2 | 비밀번호 암호화 | bcrypt |
| NFR-002-3 | CSRF 보호 | 활성화 |
| NFR-002-4 | Rate Limiting | 100req/min |

### NFR-003: 확장성
| ID | 요구사항 | 기준 |
|----|----------|------|
| NFR-003-1 | 동시 접속자 | 1,000+ |
| NFR-003-2 | 일일 트랜잭션 | 100,000+ |

### NFR-004: 접근성
| ID | 요구사항 | 기준 |
|----|----------|------|
| NFR-004-1 | 모바일 반응형 | 필수 |
| NFR-004-2 | 최소 지원 브라우저 | Chrome 90+, Safari 14+ |

---

## 데이터 요구사항

### User 데이터
```ruby
{
  email: String,           # 필수, 유니크
  password: String,        # 암호화
  name: String,            # 실명
  phone: String,           # SMS 인증용
  school_id: FK,           # 학교 연결
  school_verified_at: DateTime,
  verification_method: Enum, # invite_code | sms
  invite_code: String      # 본인 초대코드
}
```

### School 데이터
```ruby
{
  name: String,            # 학교명
  region: String,          # 지역
  school_type: Enum,       # middle | high | university
  predictions_count: Integer,
  total_likes_count: Integer,
  weekly_likes_count: Integer,
  monthly_likes_count: Integer,
  invite_code: String      # 학교 초대코드
}
```

### Prediction 확장
```ruby
{
  user_id: FK,             # nullable (기존 호환)
  is_public: Boolean,      # 학교 공개 여부
  likes_count: Integer,    # 좋아요 수
  is_celebrity: Boolean    # 연예인 콘텐츠 여부
}
```

---

## 인터페이스 요구사항

### 외부 API 연동
| 서비스 | 용도 | 우선순위 |
|--------|------|----------|
| Twilio | SMS 인증 | P1 |
| Stripe | 결제 처리 | P1 |
| OpenAI | AI 예측 (기존) | P0 |

### 내부 API
| Endpoint | Method | 설명 |
|----------|--------|------|
| `/api/likes/:id/toggle` | POST | 좋아요 토글 |
| `/api/comments` | POST | 댓글 작성 |
| `/api/schools/:id/rankings` | GET | 학교별 랭킹 |
| `/api/school_battle` | GET | 학교전 랭킹 |

---

## 우선순위 정의

| 레벨 | 설명 | 배포 시점 |
|------|------|----------|
| P0 | 필수 (MVP) | Phase 1-3 |
| P1 | 중요 | Phase 4-6 |
| P2 | 선택 | 추후 |
