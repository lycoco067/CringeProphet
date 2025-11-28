# 디자인 일관성 가이드

## 원칙
1. **기존 컴포넌트 우선** - `app/views/components/` 확인
2. **디자인 토큰 필수** - `var(--color-*)`, `var(--spacing-*)` 사용
3. **하드코딩 금지** - `#1A8917` ❌ → `var(--color-green-500)` ✅

## 새 컴포넌트 생성 시
```css
/* design-tokens.css 기반으로 작성 */
color: var(--text-primary);
padding: var(--spacing-4);
border-radius: var(--radius-md);
```
