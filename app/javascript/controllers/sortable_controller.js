import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

// Drag-and-drop for kanban tasks (between columns) and column reordering.
//
//   data-controller="sortable"
//   data-sortable-group-value="tasks"
//   data-sortable-kind-value="tasks" | "columns"
//   data-sortable-url-value="/columns/reorder"   (columns only)
//   data-sortable-handle-value=".js-column-handle" (optional)
export default class extends Controller {
  static values = {
    group: String,
    url: String,
    handle: String,
    kind: { type: String, default: "tasks" }
  }

  connect() {
    this.sortable = Sortable.create(this.element, {
      group: this.groupValue || "shared",
      animation: 150,
      draggable: "[data-sortable-item]",
      handle: this.hasHandleValue ? this.handleValue : undefined,
      ghostClass: "sortable-ghost",
      dragClass: "sortable-drag",
      onEnd: this.onEnd.bind(this)
    })
  }

  disconnect() {
    this.sortable?.destroy()
  }

  onEnd(event) {
    if (this.kindValue === "columns") {
      this.reorderColumns()
    } else {
      this.moveTask(event)
    }
  }

  reorderColumns() {
    const ids = Array.from(this.element.querySelectorAll("[data-column-id]"))
      .map((el) => el.dataset.columnId)
    this.patch(this.urlValue, { column_ids: ids })
  }

  moveTask(event) {
    const taskId = event.item.dataset.taskId
    const columnEl = event.to.closest("[data-column-id]")
    if (!columnEl) return

    const columnId = columnEl.dataset.columnId
    const taskIds = Array.from(event.to.querySelectorAll("[data-task-id]"))
      .map((el) => el.dataset.taskId)

    this.patch(`/tasks/${taskId}/move`, { column_id: columnId, task_ids: taskIds })
  }

  patch(url, body) {
    fetch(url, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "X-CSRF-Token": this.csrfToken
      },
      credentials: "same-origin",
      body: JSON.stringify(body)
    })
  }

  get csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content
  }
}
