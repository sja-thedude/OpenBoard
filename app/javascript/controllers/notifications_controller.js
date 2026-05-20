import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

// Live-updates the notification bell's unread badge over Action Cable.
export default class extends Controller {
  static targets = ["count"]

  connect() {
    this.consumer = createConsumer()
    this.subscription = this.consumer.subscriptions.create("NotificationsChannel", {
      received: (data) => this.received(data)
    })
  }

  disconnect() {
    this.subscription?.unsubscribe()
    this.consumer?.disconnect()
  }

  received(data) {
    if (!this.hasCountTarget) return

    const count = data.unread_count ?? 0
    this.countTarget.textContent = count > 99 ? "99+" : count
    this.countTarget.classList.toggle("hidden", count === 0)
  }
}
