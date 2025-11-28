import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "step", "nextBtn1", "submitBtn", "previewContainer"]

  connect() {
    this.currentStep = 1
    this.fileSelected = false
    this.updateStepVisibility()
  }

  onFileSelected(event) {
    const file = event.detail?.file
    if (file) {
      this.fileSelected = true
      this.enableNextButton()
      this.showPreview(file)
    }
  }

  enableNextButton() {
    if (this.hasNextBtn1Target) {
      this.nextBtn1Target.disabled = false
    }
  }

  showPreview(file) {
    if (this.hasPreviewContainerTarget) {
      const reader = new FileReader()
      reader.onload = (e) => {
        this.previewContainerTarget.innerHTML = `
          <div class="preview-image-wrapper">
            <img src="${e.target.result}" alt="업로드한 사진" class="preview-image" />
          </div>
        `
      }
      reader.readAsDataURL(file)
    }
  }

  nextStep() {
    if (this.currentStep === 1 && !this.fileSelected) {
      return
    }

    this.currentStep++
    this.updateStepVisibility()
    this.reinitializeIcons()
  }

  prevStep() {
    if (this.currentStep > 1) {
      this.currentStep--
      this.updateStepVisibility()
      this.reinitializeIcons()
    }
  }

  updateStepVisibility() {
    this.stepTargets.forEach((step, index) => {
      const stepNumber = index + 1
      if (stepNumber === this.currentStep) {
        step.classList.remove("hidden")
        step.classList.add("fade-in-up")
      } else {
        step.classList.add("hidden")
        step.classList.remove("fade-in-up")
      }
    })

    // Update step indicator
    this.updateStepIndicator()
  }

  updateStepIndicator() {
    const indicators = document.querySelectorAll(".step-indicator-step")
    indicators.forEach((indicator, index) => {
      const stepNumber = index + 1
      indicator.classList.remove("step-active", "step-completed")

      if (stepNumber < this.currentStep) {
        indicator.classList.add("step-completed")
      } else if (stepNumber === this.currentStep) {
        indicator.classList.add("step-active")
      }
    })
  }

  reinitializeIcons() {
    // Lucide 아이콘 재초기화
    if (typeof lucide !== "undefined") {
      lucide.createIcons()
    }
  }
}
