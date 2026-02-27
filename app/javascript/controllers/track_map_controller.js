import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "svg", "car"]
  static values = { sessionId: Number }

  connect() {
    // Track map is server-rendered with initial positions.
    // Real-time updates will be added in Phase 3 via ActionCable.
  }

  // Called from ActionCable subscription in Phase 3
  updateCarPosition(data) {
    const car = this.carTargets.find(
      el => el.dataset.driverNumber === String(data.driver_number)
    )
    if (!car) return

    car.setAttribute("transform", `translate(${data.x.toFixed(1)}, ${data.y.toFixed(1)})`)
  }
}
