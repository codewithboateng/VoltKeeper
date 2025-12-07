import { Controller } from "@hotwired/stimulus"

// Calculates energy (kWh) and total cost as attendants fill the form.
export default class extends Controller {
  static targets = [
    "amountGroup",
    "energyDisplay",
    "costDisplay",
    "energyField",
    "costField"
  ]

  static values = {
    rate: Number,
    capacity: Number,
    vehicleCapacities: Object
  }

  connect() {
    this.toggleMode()
    this.recalculate()
  }

  toggleMode() {
    const mode = this.mode
    if (this.hasAmountGroupTarget) {
      this.amountGroupTarget.classList.toggle("hidden", mode === "full")
    }
    this.recalculate()
  }

  recalculate() {
    const mode = this.mode
    let energy = 0
    let cost = 0

    if (mode === "amount") {
      const amount = parseFloat(this.amountValue || 0)
      energy = amount / this.rateValue
      cost = amount
    } else {
      const capacity = parseFloat(this.capacityValue || 0)
      const batteryBefore = parseFloat(this.batteryValue || 0)
      energy = capacity * ((100 - batteryBefore) / 100)
      cost = energy * this.rateValue
    }

    this.updateOutputs(energy, cost)
  }

  updateOutputs(energy, cost) {
    if (this.hasEnergyDisplayTarget) {
      this.energyDisplayTarget.textContent = energy.toFixed(1)
    }
    if (this.hasCostDisplayTarget) {
      this.costDisplayTarget.textContent = cost.toFixed(2)
    }
    if (this.hasEnergyFieldTarget) {
      this.energyFieldTarget.value = energy.toFixed(3)
    }
    if (this.hasCostFieldTarget) {
      this.costFieldTarget.value = cost.toFixed(2)
    }
  }

  get mode() {
    const selected = this.element.querySelector("input[name='charging_session[requested_mode]']:checked")
    return selected ? selected.value : "amount"
  }

  get amountValue() {
    const amountInput = this.element.querySelector("input[name='charging_session[requested_amount]']")
    return amountInput ? amountInput.value : 0
  }

  get batteryValue() {
    const batteryInput = this.element.querySelector("input[name='charging_session[battery_before]']")
    return batteryInput ? batteryInput.value : 0
  }

  updateCapacity(event) {
    const vehicleId = event.target.value
    if (vehicleId && this.hasVehicleCapacitiesValue) {
      const capacity = this.vehicleCapacitiesValue[vehicleId]
      if (capacity) {
        this.capacityValue = parseFloat(capacity)
      }
    }
    this.recalculate()
  }
}
