import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["option"]

  connect() {
    this.updateSelection()
  }

  select(event) {
    this.updateSelection()
  }

  updateSelection() {
    this.optionTargets.forEach((option) => {
      const radio = option.querySelector('input[type="radio"]')
      const card = option.querySelector(".country-card")

      if (radio && card) {
        if (radio.checked) {
          card.classList.add("country-card-selected")
        } else {
          card.classList.remove("country-card-selected")
        }
      }
    })
  }
}
