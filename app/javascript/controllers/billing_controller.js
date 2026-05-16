// app/javascript/controllers/billing_controller.js
//
// Handles all real-time billing calculations in the invoice form.
// Listens for changes to quantity / rate / discount / amount-paid
// and instantly updates all totals without a page refresh.

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "rowsContainer", "row", "emptyMsg",
    "productSelect", "quantity", "sellingPrice",
    "costPrice", "rowSubtotal", "unitLabel",
    "subtotalDisplay", "discountDisplay",
    "totalDisplay", "paidDisplay", "balanceDisplay",
    "profitDisplay",
    "discount", "amountPaid", "paymentType",
    "submitBtn"
  ]

  connect() {
    this.rowIndex = this.rowTargets.length
    this.recalculate()
    this.updateEmptyState()
  }

  // ── Add a new blank line-item row ──────────────────────────────────────────
  addRow(event) {
    event.preventDefault()
    const template = document.getElementById("line-item-template")
    const clone    = template.content.cloneNode(true)

    // Replace INDEX placeholder with the current row index
    const html = clone.querySelector("[data-billing-target='row']")
    html.innerHTML = html.innerHTML.replaceAll("INDEX", this.rowIndex++)

    this.rowsContainerTarget.appendChild(html)
    this.updateEmptyState()
    this.recalculate()
  }

  // ── Remove a row ───────────────────────────────────────────────────────────
  removeRow(event) {
    const row = event.target.closest("[data-billing-target='row']")
    row.remove()
    this.updateEmptyState()
    this.recalculate()
  }

  // ── Product changed: auto-fill cost price & unit label ────────────────────
  productChanged(event) {
    const select   = event.target
    const option   = select.options[select.selectedIndex]
    const row      = select.closest("[data-billing-target='row']")

    const cost  = option.dataset.cost  || 0
    const unit  = option.dataset.unit  || "kg"
    const stock = parseFloat(option.dataset.stock || 0)

    // Snapshot cost price into the hidden field
    const costField = row.querySelector("[data-billing-target='costPrice']")
    if (costField) costField.value = cost

    // Update unit label
    const unitLabel = row.querySelector("[data-billing-target='unitLabel']")
    if (unitLabel) unitLabel.textContent = unit

    // Update quantity max
    const qtyField = row.querySelector("[data-billing-target='quantity']")
    if (qtyField) qtyField.max = stock

    this.recalculate()
  }

  // ── Row qty/rate changed ───────────────────────────────────────────────────
  rowChanged(_event) {
    this.recalculate()
  }

  // ── Master recalculate ─────────────────────────────────────────────────────
  recalculate() {
    let subtotal    = 0
    let totalProfit = 0

    // For each row, compute row subtotal and profit
    const rows = this.rowsContainerTarget.querySelectorAll("[data-billing-target='row']")
    rows.forEach(row => {
      const qty       = parseFloat(row.querySelector("[data-billing-target='quantity']")?.value)         || 0
      const rate      = parseFloat(row.querySelector("[data-billing-target='sellingPrice']")?.value)     || 0
      const cost      = parseFloat(row.querySelector("[data-billing-target='costPrice']")?.value)        || 0
      const subField  = row.querySelector("[data-billing-target='rowSubtotal']")

      const rowSub    = qty * rate
      const rowProfit = qty * (rate - cost)

      if (subField) subField.value = rowSub.toFixed(2)

      subtotal    += rowSub
      totalProfit += rowProfit
    })

    const discount    = parseFloat(this.discountTarget?.value)   || 0
    const amountPaid  = parseFloat(this.amountPaidTarget?.value) || 0
    const total       = Math.max(subtotal - discount, 0)
    const balance     = Math.max(total - amountPaid, 0)

    // Update displays
    this.subtotalDisplayTarget.textContent  = subtotal.toFixed(2)
    this.discountDisplayTarget.textContent  = discount.toFixed(2)
    this.totalDisplayTarget.textContent     = total.toFixed(2)
    this.paidDisplayTarget.textContent      = amountPaid.toFixed(2)
    this.balanceDisplayTarget.textContent   = balance.toFixed(2)
    this.profitDisplayTarget.textContent    = totalProfit.toFixed(2)

    // Color profit display
    this.profitDisplayTarget.closest(".grand-total").style.color =
      totalProfit >= 0 ? "var(--green-dark)" : "var(--red)"
  }

  // ── Payment type changed ───────────────────────────────────────────────────
  updatePaymentType(_event) {
    const isCash = this.paymentTypeTarget.value === "cash"
    const field  = document.getElementById("amount-paid-field")
    if (field) field.style.opacity = isCash ? ".4" : "1"
    if (isCash && this.amountPaidTarget) {
      const total = parseFloat(this.totalDisplayTarget.textContent) || 0
      this.amountPaidTarget.value = total.toFixed(2)
      this.recalculate()
    }
  }

  // ── Before submit: final sync ──────────────────────────────────────────────
  beforeSubmit(_event) {
    this.recalculate()
  }

  // ── Show/hide empty state message ─────────────────────────────────────────
  updateEmptyState() {
    const hasRows = this.rowsContainerTarget.querySelectorAll("[data-billing-target='row']").length > 0
    if (this.hasEmptyMsgTarget) {
      this.emptyMsgTarget.style.display = hasRows ? "none" : "block"
    }
  }
}
