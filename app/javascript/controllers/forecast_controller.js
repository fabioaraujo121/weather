import { Controller } from "@hotwired/stimulus"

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
    const now = new Date()
    const remaining = Math.max(0, expiresAt - now)

    if (remaining <= 0) {
      this.countdownTarget.textContent = "Cache expired"
      clearInterval(this.timer)
      return
    }

    const minutes = Math.floor(remaining / 60000)
    const seconds = Math.floor((remaining % 60000) / 1000)
    this.countdownTarget.textContent = `Expires in ${minutes}:${seconds.toString().padStart(2, "0")}`
  }
}
