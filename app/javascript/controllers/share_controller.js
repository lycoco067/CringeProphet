import { Controller } from "@hotwired/stimulus"
import html2canvas from "html2canvas"

// Connects to data-controller="share"
export default class extends Controller {
  static targets = ["card"]
  static values = {
    url: String
  }

  connect() {
    this.shareUrl = this.element.dataset.shareUrl || window.location.href
    this.isSharing = false // 공유 진행 중 플래그
  }

  // 이미지로 저장
  async saveImage(event) {
    event.preventDefault()

    const card = this.findResultCard()
    if (!card) {
      this.showToast("결과 카드를 찾을 수 없습니다")
      return
    }

    try {
      this.showLoading(event.currentTarget)

      const canvas = await html2canvas(card, {
        scale: 2,
        useCORS: true,
        allowTaint: true,
        backgroundColor: null,
        logging: false
      })

      const link = document.createElement("a")
      link.download = `cringe-prophet-${Date.now()}.png`
      link.href = canvas.toDataURL("image/png")
      link.click()

      this.showToast("이미지가 저장되었습니다!")
    } catch (error) {
      console.error("이미지 저장 실패:", error)
      this.showToast("이미지 저장에 실패했습니다")
    } finally {
      this.hideLoading(event.currentTarget)
    }
  }

  // 카카오톡 공유
  async shareKakao(event) {
    event.preventDefault()

    // Kakao SDK 확인
    if (typeof Kakao === "undefined") {
      // 카카오 SDK 없으면 URL 공유로 대체
      this.shareViaUrl("kakao")
      return
    }

    try {
      if (!Kakao.isInitialized()) {
        // 카카오 앱키가 없으면 URL 공유로 대체
        this.shareViaUrl("kakao")
        return
      }

      // 기본 OG 이미지 URL 사용 (실제 이미지 URL이 필요)
      const defaultImageUrl = `${window.location.origin}/og-image.png`

      Kakao.Share.sendDefault({
        objectType: "feed",
        content: {
          title: "흑역사 예언자 - 나의 흑역사 예언 결과",
          description: "AI가 예측한 나의 흑역사를 확인해보세요! 당신의 과거에는 어떤 흑역사가 숨어있을까요?",
          imageUrl: defaultImageUrl,
          link: {
            mobileWebUrl: this.shareUrl,
            webUrl: this.shareUrl
          }
        },
        buttons: [
          {
            title: "나도 해보기",
            link: {
              mobileWebUrl: window.location.origin,
              webUrl: window.location.origin
            }
          }
        ]
      })

      this.showToast("카카오톡 공유창이 열립니다!")
    } catch (error) {
      console.error("카카오 공유 실패:", error)
      this.shareViaUrl("kakao")
    }
  }

  // 인스타그램 공유 (이미지 저장 후 인스타 앱 열기)
  async shareInstagram(event) {
    event.preventDefault()

    // 이미 공유 진행 중이면 무시
    if (this.isSharing) {
      this.showToast("공유가 진행 중입니다. 잠시 기다려주세요.")
      return
    }

    const card = this.findResultCard()
    if (!card) {
      this.showToast("결과 카드를 찾을 수 없습니다")
      return
    }

    try {
      this.isSharing = true
      this.showLoading(event.currentTarget)

      const canvas = await html2canvas(card, {
        scale: 2,
        useCORS: true,
        allowTaint: true,
        backgroundColor: null,
        logging: false
      })

      // 모바일에서 Web Share API 지원 시
      if (navigator.share && navigator.canShare) {
        const blob = await new Promise(resolve => canvas.toBlob(resolve, "image/png"))
        const file = new File([blob], "cringe-prophet.png", { type: "image/png" })

        if (navigator.canShare({ files: [file] })) {
          await navigator.share({
            files: [file],
            title: "흑역사 예언자",
            text: "AI가 예측한 나의 흑역사! #흑역사예언자 #CringeProphet"
          })
          return
        }
      }

      // Web Share API 미지원 시 이미지 저장
      const link = document.createElement("a")
      link.download = `cringe-prophet-${Date.now()}.png`
      link.href = canvas.toDataURL("image/png")
      link.click()

      this.showToast("이미지를 저장했습니다. 인스타그램에서 공유해주세요!")
    } catch (error) {
      // 사용자가 공유를 취소한 경우 (AbortError) 또는 이전 공유가 진행 중인 경우 (InvalidStateError)는 무시
      if (error.name === "AbortError" || error.name === "InvalidStateError") {
        return
      }
      console.error("인스타그램 공유 실패:", error)
      this.showToast("공유에 실패했습니다. 이미지를 저장 후 직접 공유해주세요.")
    } finally {
      this.isSharing = false
      this.hideLoading(event.currentTarget)
    }
  }

  // 틱톡 공유 (이미지 저장 후 틱톡 앱 열기)
  async shareTikTok(event) {
    event.preventDefault()

    // 이미 공유 진행 중이면 무시
    if (this.isSharing) {
      this.showToast("공유가 진행 중입니다. 잠시 기다려주세요.")
      return
    }

    const card = this.findResultCard()
    if (!card) {
      this.showToast("결과 카드를 찾을 수 없습니다")
      return
    }

    try {
      this.isSharing = true
      this.showLoading(event.currentTarget)

      const canvas = await html2canvas(card, {
        scale: 2,
        useCORS: true,
        allowTaint: true,
        backgroundColor: null,
        logging: false
      })

      // 모바일에서 Web Share API 지원 시
      if (navigator.share && navigator.canShare) {
        const blob = await new Promise(resolve => canvas.toBlob(resolve, "image/png"))
        const file = new File([blob], "cringe-prophet.png", { type: "image/png" })

        if (navigator.canShare({ files: [file] })) {
          await navigator.share({
            files: [file],
            title: "흑역사 예언자",
            text: "AI가 예측한 나의 흑역사! #흑역사예언자 #CringeProphet #틱톡"
          })
          return
        }
      }

      // Web Share API 미지원 시 이미지 저장
      const link = document.createElement("a")
      link.download = `cringe-prophet-${Date.now()}.png`
      link.href = canvas.toDataURL("image/png")
      link.click()

      this.showToast("이미지를 저장했습니다. 틱톡에서 공유해주세요!")
    } catch (error) {
      // 사용자가 공유를 취소한 경우 (AbortError) 또는 이전 공유가 진행 중인 경우 (InvalidStateError)는 무시
      if (error.name === "AbortError" || error.name === "InvalidStateError") {
        return
      }
      console.error("틱톡 공유 실패:", error)
      this.showToast("공유에 실패했습니다. 이미지를 저장 후 직접 공유해주세요.")
    } finally {
      this.isSharing = false
      this.hideLoading(event.currentTarget)
    }
  }

  // 링크 복사
  async copyLink(event) {
    event.preventDefault()

    try {
      await navigator.clipboard.writeText(this.shareUrl)
      this.showToast("링크가 복사되었습니다!")
    } catch (error) {
      // Fallback for older browsers
      const textarea = document.createElement("textarea")
      textarea.value = this.shareUrl
      textarea.style.position = "fixed"
      textarea.style.opacity = "0"
      document.body.appendChild(textarea)
      textarea.select()
      document.execCommand("copy")
      document.body.removeChild(textarea)
      this.showToast("링크가 복사되었습니다!")
    }
  }

  // Private methods

  findResultCard() {
    // card target이 있으면 사용
    if (this.hasCardTarget) {
      return this.cardTarget
    }
    // 없으면 .result-card 클래스로 찾기
    return document.querySelector(".result-card")
  }

  async getCardImageUrl() {
    const card = this.findResultCard()
    if (!card) return ""

    try {
      const canvas = await html2canvas(card, {
        scale: 1,
        useCORS: true,
        allowTaint: true,
        backgroundColor: null,
        logging: false
      })
      return canvas.toDataURL("image/png")
    } catch {
      return ""
    }
  }

  shareViaUrl(platform) {
    const encodedUrl = encodeURIComponent(this.shareUrl)
    const text = encodeURIComponent("AI가 예측한 나의 흑역사를 확인해보세요!")

    let shareLink = ""

    switch (platform) {
      case "kakao":
        // 카카오톡 URL 스킴
        shareLink = `https://story.kakao.com/share?url=${encodedUrl}`
        break
      case "twitter":
        shareLink = `https://twitter.com/intent/tweet?url=${encodedUrl}&text=${text}`
        break
      case "facebook":
        shareLink = `https://www.facebook.com/sharer/sharer.php?u=${encodedUrl}`
        break
      default:
        this.copyLink({ preventDefault: () => {} })
        return
    }

    window.open(shareLink, "_blank", "width=600,height=400")
  }

  showLoading(button) {
    if (!button) return
    button.dataset.originalText = button.innerHTML
    button.disabled = true
    button.innerHTML = `<span class="spinner spinner-sm"></span>`
  }

  hideLoading(button) {
    if (!button || !button.dataset.originalText) return
    button.disabled = false
    button.innerHTML = button.dataset.originalText
  }

  showToast(message) {
    // 기존 토스트 제거
    const existingToast = document.querySelector(".share-toast")
    if (existingToast) {
      existingToast.remove()
    }

    // 새 토스트 생성
    const toast = document.createElement("div")
    toast.className = "share-toast"
    toast.textContent = message
    toast.style.cssText = `
      position: fixed;
      bottom: 100px;
      left: 50%;
      transform: translateX(-50%);
      background: rgba(0, 0, 0, 0.8);
      color: white;
      padding: 12px 24px;
      border-radius: 8px;
      font-size: 14px;
      z-index: 9999;
      animation: fadeInUp 0.3s ease;
    `

    document.body.appendChild(toast)

    // 3초 후 제거
    setTimeout(() => {
      toast.style.animation = "fadeOut 0.3s ease"
      setTimeout(() => toast.remove(), 300)
    }, 3000)
  }
}
