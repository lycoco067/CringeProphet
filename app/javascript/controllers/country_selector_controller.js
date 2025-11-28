import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["option", "customInput", "customInputWrapper", "hiddenInput", "searchResults", "selectedDisplay"]
  static values = {
    searchUrl: { type: String, default: "/countries/search" }
  }

  connect() {
    this.updateSelection()
    this.searchTimeout = null
  }

  disconnect() {
    if (this.searchTimeout) {
      clearTimeout(this.searchTimeout)
    }
  }

  select(event) {
    const radio = event.target
    const code = radio.value

    // "기타" 선택 시 직접 입력 모드 활성화
    if (code === "other") {
      this.showCustomInput()
    } else {
      this.hideCustomInput()
      this.setSelectedCountry(code)
    }

    this.updateSelection()
  }

  showCustomInput() {
    if (this.hasCustomInputWrapperTarget) {
      this.customInputWrapperTarget.classList.remove("hidden")
      this.customInputTarget.focus()
    }
  }

  hideCustomInput() {
    if (this.hasCustomInputWrapperTarget) {
      this.customInputWrapperTarget.classList.add("hidden")
      this.clearSearch()
    }
  }

  // 검색 입력 핸들러 (debounce 적용)
  onSearchInput(event) {
    const query = event.target.value.trim()

    if (this.searchTimeout) {
      clearTimeout(this.searchTimeout)
    }

    if (query.length === 0) {
      this.clearSearch()
      return
    }

    this.searchTimeout = setTimeout(() => {
      this.performSearch(query)
    }, 300)
  }

  async performSearch(query) {
    try {
      const response = await fetch(`${this.searchUrlValue}?q=${encodeURIComponent(query)}`)
      const countries = await response.json()
      this.renderSearchResults(countries)
    } catch (error) {
      console.error("Country search failed:", error)
    }
  }

  renderSearchResults(countries) {
    if (!this.hasSearchResultsTarget) return

    if (countries.length === 0) {
      this.searchResultsTarget.innerHTML = `
        <div class="country-search-empty">
          검색 결과가 없습니다
        </div>
      `
      this.searchResultsTarget.classList.remove("hidden")
      return
    }

    const html = countries.map(country => `
      <button type="button"
              class="country-search-item"
              data-action="click->country-selector#selectFromSearch"
              data-code="${country.code}"
              data-name="${country.name_ko}"
              data-flag="${country.flag}"
              data-locale="${country.locale}">
        <span class="country-search-flag">${country.flag}</span>
        <span class="country-search-name">${country.name_ko}</span>
        <span class="country-search-name-en">${country.name_en}</span>
      </button>
    `).join("")

    this.searchResultsTarget.innerHTML = html
    this.searchResultsTarget.classList.remove("hidden")
  }

  selectFromSearch(event) {
    const button = event.currentTarget
    const code = button.dataset.code
    const name = button.dataset.name
    const flag = button.dataset.flag

    // hidden input에 값 설정
    this.setSelectedCountry(code, name, flag)

    // 검색 결과 닫기
    this.clearSearch()

    // 선택된 국가 표시
    this.showSelectedCountry(flag, name)

    // "기타" 라디오 버튼 선택 유지
    this.uncheckAllRadios()
  }

  setSelectedCountry(code, name = null, flag = null) {
    if (this.hasHiddenInputTarget) {
      this.hiddenInputTarget.value = code
    }

    if (name && flag && this.hasSelectedDisplayTarget) {
      this.showSelectedCountry(flag, name)
    }
  }

  showSelectedCountry(flag, name) {
    if (this.hasSelectedDisplayTarget) {
      this.selectedDisplayTarget.innerHTML = `
        <span class="selected-country-flag">${flag}</span>
        <span class="selected-country-name">${name}</span>
      `
      this.selectedDisplayTarget.classList.remove("hidden")
    }
    if (this.hasCustomInputTarget) {
      this.customInputTarget.value = ""
    }
  }

  uncheckAllRadios() {
    this.optionTargets.forEach((option) => {
      const radio = option.querySelector('input[type="radio"]')
      if (radio) {
        radio.checked = false
      }
      const card = option.querySelector(".country-card")
      if (card) {
        card.classList.remove("country-card-selected")
      }
    })
  }

  clearSearch() {
    if (this.hasSearchResultsTarget) {
      this.searchResultsTarget.innerHTML = ""
      this.searchResultsTarget.classList.add("hidden")
    }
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
