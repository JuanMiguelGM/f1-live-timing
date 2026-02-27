import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["feed", "toggleBtn", "badge"]

  toggle() {
    const isHidden = this.feedTarget.classList.toggle("hidden")
    this.toggleBtnTarget.textContent = isHidden ? "Show" : "Hide"
    if (!isHidden && this.hasBadgeTarget) this.badgeTarget.classList.add("hidden")
  }

  addRadio(radio) {
    const el = document.createElement("div")
    el.className = "flex items-center gap-2 py-1 text-xs"

    const time = radio.recorded_at ? new Date(radio.recorded_at).toLocaleTimeString("en-GB") : ""
    const color = radio.team_colour || "888"

    el.innerHTML = `
      <span class="text-gray-600 shrink-0">${time}</span>
      <span class="font-bold" style="color: #${color}">${radio.driver_acronym}</span>
      <audio controls preload="none" class="h-6 grow" style="max-width: 200px">
        <source src="${radio.recording_url}" type="audio/mpeg">
      </audio>
    `

    this.feedTarget.prepend(el)

    // Show new badge if feed is hidden
    if (this.feedTarget.classList.contains("hidden") && this.hasBadgeTarget) {
      this.badgeTarget.classList.remove("hidden")
    }

    // Keep only 20 entries
    const entries = this.feedTarget.children
    while (entries.length > 20) entries[entries.length - 1].remove()
  }
}
