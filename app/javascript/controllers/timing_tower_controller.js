import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "tbody"]
  static values = { sessionId: Number }

  connect() {
    // Timing tower is server-rendered on page load.
    // Real-time updates will be added in Phase 3 via ActionCable.
  }

  // Called from ActionCable subscription in Phase 3
  updateRow(data) {
    const row = this.tbodyTarget.querySelector(`tr[data-driver-number="${data.driver_number}"]`)
    if (!row) return

    this.setCellText(row, 0, data.position)
    this.setCellText(row, 2, data.interval || "")
    this.setCellText(row, 3, this.formatGap(data.gap_to_leader))
    this.setCellText(row, 4, data.last_lap_time || "")
    this.setCellText(row, 5, data.best_lap_time || "")
    this.setCellText(row, 6, data.sector_1_time || "")
    this.setCellText(row, 7, data.sector_2_time || "")
    this.setCellText(row, 8, data.sector_3_time || "")
  }

  reorderRows() {
    const rows = Array.from(this.tbodyTarget.querySelectorAll("tr"))
    rows.sort((a, b) => {
      const posA = parseInt(a.cells[0]?.textContent) || 99
      const posB = parseInt(b.cells[0]?.textContent) || 99
      return posA - posB
    })

    rows.forEach(row => this.tbodyTarget.appendChild(row))
  }

  setCellText(row, index, text) {
    const cell = row.cells[index]
    if (cell) {
      const span = cell.querySelector("span") || cell
      span.textContent = text
    }
  }

  formatGap(gap) {
    if (!gap || gap === "0.000" || gap === "0") return "LEADER"
    return gap.startsWith("+") ? gap : `+${gap}`
  }
}
