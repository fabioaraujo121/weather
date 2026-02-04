import { Controller } from "@hotwired/stimulus"
import { formatCountdown } from "utils/time_formatter"

export default class extends Controller {
  static targets = ["countdown"]
  static values = { expiresAt: String }

  connect() {
    if (this.hasExpiresAtValue && this.hasCountdownTarget) {
      this.startCountdown()
    }
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }

  startCountdown() {
    this.updateCountdown()
    this.timer = setInterval(() => this.updateCountdown(), 1000)
  }

  updateCountdown() {
    const expiresAt = new Date(this.expiresAtValue)
    const remaining = Math.max(0, expiresAt - new Date())
    const text = formatCountdown(remaining)

    if (text) {
      this.countdownTarget.textContent = text
    } else {
      this.countdownTarget.textContent = "Cache expired"
      clearInterval(this.timer)
    }
  }
}
