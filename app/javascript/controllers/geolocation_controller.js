import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  detect() {
    if (!navigator.geolocation) {
      alert("Geolocation is not supported by your browser")
      return
    }

    this.element.disabled = true
    const originalHTML = this.element.innerHTML
    this.element.innerHTML = '<span class="spinner-border spinner-border-sm"></span>'

    navigator.geolocation.getCurrentPosition(
      (position) => this.success(position, originalHTML),
      (error) => this.error(error, originalHTML),
      { timeout: 10000 }
    )
  }

  async success(position, originalHTML) {
    const { latitude, longitude } = position.coords

    try {
      const response = await fetch(`/geocode/reverse?lat=${latitude}&lon=${longitude}`)

      if (!response.ok) throw new Error("Geocoding failed")

      const data = await response.json()

      const addressInput = document.querySelector('[data-address-form-target="input"]')
      if (addressInput && data.formatted_address) {
        addressInput.value = data.formatted_address
        addressInput.dispatchEvent(new Event('input', { bubbles: true }))
      }
    } catch (err) {
      console.error("Reverse geocoding failed:", err)
      alert("Could not determine your address. Please enter it manually.")
    } finally {
      this.reset(originalHTML)
    }
  }

  error(err, originalHTML) {
    let message = "Could not get your location. "
    switch (err.code) {
      case err.PERMISSION_DENIED:
        message += "Location access was denied."
        break
      case err.POSITION_UNAVAILABLE:
        message += "Location information unavailable."
        break
      case err.TIMEOUT:
        message += "Request timed out."
        break
    }
    alert(message)
    this.reset(originalHTML)
  }

  reset(originalHTML) {
    this.element.disabled = false
    this.element.innerHTML = originalHTML
  }
}
