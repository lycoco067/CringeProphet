import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "dropzone", "preview"]

  connect() {
    this.setupDragAndDrop()
    // 원래 input의 name을 저장
    if (this.hasInputTarget) {
      this.inputName = this.inputTarget.name
    }
  }

  setupDragAndDrop() {
    if (!this.hasDropzoneTarget) return

    const dropzone = this.dropzoneTarget

    ;["dragenter", "dragover", "dragleave", "drop"].forEach((eventName) => {
      dropzone.addEventListener(eventName, this.preventDefaults.bind(this), false)
    })
    ;["dragenter", "dragover"].forEach((eventName) => {
      dropzone.addEventListener(eventName, this.highlight.bind(this), false)
    })
    ;["dragleave", "drop"].forEach((eventName) => {
      dropzone.addEventListener(eventName, this.unhighlight.bind(this), false)
    })

    dropzone.addEventListener("drop", this.handleDrop.bind(this), false)
  }

  preventDefaults(e) {
    e.preventDefault()
    e.stopPropagation()
  }

  highlight() {
    if (this.hasDropzoneTarget) {
      this.dropzoneTarget.classList.add("drag-over")
    }
  }

  unhighlight() {
    if (this.hasDropzoneTarget) {
      this.dropzoneTarget.classList.remove("drag-over")
    }
  }

  handleDrop(e) {
    const dt = e.dataTransfer
    const files = dt.files

    if (files.length > 0) {
      this.processFile(files[0])
    }
  }

  handleChange(e) {
    const files = e.target.files
    if (files.length > 0) {
      this.processFile(files[0])
    }
  }

  processFile(file) {
    // 파일 타입 체크
    if (!file.type.match(/^image\/(jpeg|png|webp)$/)) {
      alert("JPG, PNG, WEBP 이미지만 업로드할 수 있어요.")
      return
    }

    // 파일 크기 체크 (10MB)
    const maxSize = 10 * 1024 * 1024
    if (file.size > maxSize) {
      alert("파일 크기는 10MB 이하여야 해요.")
      return
    }

    // 파일 선택 이벤트 발생
    this.dispatch("selected", { detail: { file } })

    // 프리뷰 표시
    this.showPreview(file)
  }

  showPreview(file) {
    // 파일과 inputName을 먼저 저장
    this.selectedFile = file
    const inputName = this.inputName || this.inputTarget?.name || "prediction[image]"

    const reader = new FileReader()
    reader.onload = (e) => {
      this.element.classList.add("file-uploader-uploaded")
      this.element.innerHTML = `
        <div class="file-uploader-preview">
          <img src="${e.target.result}" alt="업로드된 사진" class="file-uploader-image" />
          <button type="button" class="file-uploader-change" data-action="file-upload#clear">
            <i data-lucide="x" class="w-4 h-4"></i>
            변경
          </button>
        </div>
        <input type="file" name="${inputName}"
               class="sr-only" data-file-upload-target="input"
               data-action="change->file-upload#handleChange"
               accept="image/jpeg,image/png,image/webp" />
      `

      // 파일 input에 파일 설정
      const dataTransfer = new DataTransfer()
      dataTransfer.items.add(this.selectedFile)
      const newInput = this.element.querySelector('input[type="file"]')
      if (newInput) {
        newInput.files = dataTransfer.files
      }

      // Lucide 아이콘 재초기화
      if (typeof lucide !== "undefined") {
        lucide.createIcons()
      }
    }
    reader.readAsDataURL(file)
  }

  clear(e) {
    e.preventDefault()
    this.selectedFile = null
    const inputName = this.inputName || "prediction[image]"

    this.element.classList.remove("file-uploader-uploaded")
    this.element.innerHTML = `
      <div class="file-uploader-dropzone" data-file-upload-target="dropzone">
        <i data-lucide="upload" class="w-12 h-12 text-muted"></i>
        <p class="file-uploader-text">사진을 여기에 드래그하거나</p>
        <label class="file-uploader-label">
          <button type="button" class="btn btn-secondary btn-sm">파일 선택</button>
          <input type="file" name="${inputName}"
                 accept="image/jpeg,image/png,image/webp"
                 class="file-uploader-input"
                 data-file-upload-target="input"
                 data-action="change->file-upload#handleChange" />
        </label>
        <p class="file-uploader-hint">JPG, PNG (최대 10MB)</p>
      </div>
    `

    this.setupDragAndDrop()

    // Lucide 아이콘 재초기화
    if (typeof lucide !== "undefined") {
      lucide.createIcons()
    }
  }
}
