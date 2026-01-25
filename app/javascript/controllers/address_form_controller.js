import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "submit"]

  connect() {
    this.validate()
  }

  validate() {
    if (this.hasSubmitTarget && this.hasInputTarget) {
      const value = this.inputTarget.value.trim()
      this.submitTarget.disabled = value.length < 3
    }
  }

  setAddress(address) {
    if (this.hasInputTarget) {
      this.inputTarget.value = address
      this.validate()
      this.inputTarget.focus()
    }
  }
}
