import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "dropzone", "preview"]

  connect() {
    this.setupDragAndDrop()
    this.setupGlobalDropPrevention()
    // 원래 input의 name을 저장
    if (this.hasInputTarget) {
      this.inputName = this.inputTarget.name
    }
  }

  disconnect() {
    this.removeGlobalDropPrevention()
  }

  setupGlobalDropPrevention() {
    // 전체 문서 어디에 드롭해도 업로드 처리
    this.boundGlobalDrop = this.handleGlobalDrop.bind(this)
    this.boundGlobalDragOver = this.handleGlobalDragOver.bind(this)
    document.addEventListener("drop", this.boundGlobalDrop, false)
    document.addEventListener("dragover", this.boundGlobalDragOver, false)
  }

  removeGlobalDropPrevention() {
    if (this.boundGlobalDrop) {
      document.removeEventListener("drop", this.boundGlobalDrop, false)
    }
    if (this.boundGlobalDragOver) {
      document.removeEventListener("dragover", this.boundGlobalDragOver, false)
    }
  }

  handleGlobalDrop(e) {
    e.preventDefault()
    const files = e.dataTransfer.files
    if (files.length > 0) {
      this.processFile(files[0])
    }
  }

  handleGlobalDragOver(e) {
    e.preventDefault()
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
    // 파일 저장
    this.selectedFile = file

    const reader = new FileReader()
    reader.onload = (e) => {
      this.element.classList.add("file-uploader-uploaded")

      // dropzone 숨기고 프리뷰 표시
      const dropzone = this.element.querySelector('.file-uploader-dropzone')
      if (dropzone) {
        dropzone.style.display = 'none'
      }

      // 기존 프리뷰 제거
      const existingPreview = this.element.querySelector('.file-uploader-preview')
      if (existingPreview) {
        existingPreview.remove()
      }

      // 프리뷰 추가
      const preview = document.createElement('div')
      preview.className = 'file-uploader-preview'
      preview.innerHTML = `
        <img src="${e.target.result}" alt="업로드된 사진" class="file-uploader-image" />
        <button type="button" class="file-uploader-change" data-action="file-upload#clear">
          <i data-lucide="x" class="w-4 h-4"></i>
          변경
        </button>
      `
      this.element.insertBefore(preview, this.element.firstChild)

      // 파일 input에 파일 설정
      const dataTransfer = new DataTransfer()
      dataTransfer.items.add(this.selectedFile)
      if (this.hasInputTarget) {
        this.inputTarget.files = dataTransfer.files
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
    e.stopPropagation()
    this.selectedFile = null

    this.element.classList.remove("file-uploader-uploaded")

    // 프리뷰 제거
    const preview = this.element.querySelector('.file-uploader-preview')
    if (preview) {
      preview.remove()
    }

    // dropzone 다시 표시
    const dropzone = this.element.querySelector('.file-uploader-dropzone')
    if (dropzone) {
      dropzone.style.display = 'flex'
    }

    // input 초기화
    if (this.hasInputTarget) {
      this.inputTarget.value = ''
    }

    this.setupDragAndDrop()

    // Lucide 아이콘 재초기화
    if (typeof lucide !== "undefined") {
      lucide.createIcons()
    }
  }
}
