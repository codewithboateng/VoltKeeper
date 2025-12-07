import { Controller } from "@hotwired/stimulus"

// Auto-submits the station switcher dropdown and supports Turbo.
export default class extends Controller {
  static targets = ["select"]

  change() {
    if (this.element.tagName === "FORM") {
      this.element.requestSubmit()
    } else if (this.hasSelectTarget && this.selectTarget.form) {
      this.selectTarget.form.requestSubmit()
    }
  }
}
