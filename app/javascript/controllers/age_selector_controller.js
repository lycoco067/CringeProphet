import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slider", "ageInput", "yearInput"]

  connect() {
    this.currentYear = new Date().getFullYear()
    this.minAge = parseInt(this.sliderTarget?.min || 5, 10)
    this.maxAge = parseInt(this.sliderTarget?.max || 30, 10)
    this.updateDisplay()
  }

  // 슬라이더 변경 시 → 나이만 업데이트 (연도는 독립)
  updateDisplay() {
    if (!this.hasSliderTarget) return

    const age = parseInt(this.sliderTarget.value, 10)

    if (this.hasAgeInputTarget) {
      this.ageInputTarget.value = age
    }
  }

  // 나이 input 변경 시 → 슬라이더만 업데이트 (연도는 독립)
  updateFromInput() {
    if (!this.hasAgeInputTarget) return

    let age = parseInt(this.ageInputTarget.value, 10)
    if (isNaN(age)) return

    age = Math.max(this.minAge, Math.min(this.maxAge, age))

    if (this.hasSliderTarget) {
      this.sliderTarget.value = age
    }
  }

  // 연도 input 변경 시 → 아무것도 안 함 (독립적)
  updateFromYear() {
    // 연도는 독립적으로 입력 가능
  }
}
