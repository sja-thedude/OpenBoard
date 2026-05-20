import { Controller } from "@hotwired/stimulus"

// Wraps modal content rendered into the #modal turbo frame.
// Closes on Escape, on backdrop click, and on the close button.
export default class extends Controller {
  connect() {
    this.boundKeydown = this.onKeydown.bind(this)
    document.addEventListener("keydown", this.boundKeydown)
    document.body.classList.add("overflow-hidden")
  }

  disconnect() {
    document.removeEventListener("keydown", this.boundKeydown)
    document.body.classList.remove("overflow-hidden")
  }

  onKeydown(event) {
    if (event.key === "Escape") this.close()
  }

  backdrop(event) {
    if (event.target === this.element) this.close()
  }

  close(event) {
    if (event) event.preventDefault()
    const frame = document.getElementById("modal")
    if (frame) frame.innerHTML = ""
  }
}
