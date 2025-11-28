import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slider", "age", "year"]

  connect() {
    this.currentYear = new Date().getFullYear()
    this.updateDisplay()
  }

  updateDisplay() {
    if (!this.hasSliderTarget) return

    const age = parseInt(this.sliderTarget.value, 10)
    const year = this.currentYear - age

    if (this.hasAgeTarget) {
      this.ageTarget.textContent = `${age}살`
    }

    if (this.hasYearTarget) {
      this.yearTarget.textContent = `(${year}년쯤)`
    }
  }
}
