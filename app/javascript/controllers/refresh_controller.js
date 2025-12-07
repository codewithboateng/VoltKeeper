import { Controller } from "@hotwired/stimulus"

// Triggers a Turbo Frame reload or page refresh for dashboards.
export default class extends Controller {
  static targets = ["frame"]

  refresh(event) {
    event.preventDefault()
    if (this.hasFrameTarget) {
      this.frameTarget.reload()
    } else {
      window.location.reload()
    }
  }
}
