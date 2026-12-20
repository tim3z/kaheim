const { Application, Controller } = await import(RAILS_ASSET_URL("stimulus.js"))

const application = Application.start()

application.register("unsaved-changes", class extends Controller {
  static values = { message: String, invalid: Boolean }

  connect() {
    // A validation error re-renders the form with the user's unsaved input.
    this.saved = this.invalidValue ? null : this.snapshot()
  }

  snapshot() {
    const data = new FormData(this.element)
    data.delete("authenticity_token")
    return new URLSearchParams(data).toString()
  }

  submitting() {
    this.pending = this.snapshot()
  }

  submitted(event) {
    if (event.detail.success) this.saved = this.pending
  }

  unload(event) {
    if (this.snapshot() === this.saved) return
    event.preventDefault()
    event.returnValue = true
  }

  visit(event) {
    if (this.snapshot() !== this.saved && !window.confirm(this.messageValue)) {
      event.preventDefault()
    }
  }
})

application.register("counter", class extends Controller {
  connect() {
    this.update()
  }

  update() {
    const input = this.element
    input.parentElement.querySelector(".input-group-text").textContent = input.maxLength - input.value.length
  }
})

application.register("gender", class extends Controller {
  choose(event) {
    event.preventDefault()
    const option = event.currentTarget
    this.element.querySelector("button").replaceChildren(option.querySelector(".gender-label").cloneNode(true))
    this.element.querySelector("input[type=hidden]").value = option.dataset.gender
  }
})

application.register("calendar", class extends Controller {
  connect() {
    const input = this.element
    const locale = document.body.dataset.locale
    const date = locale === "de" ? input.value.split(".").reverse().join("-") : input.value
    const options = {
      inputMode: true,
      locale,
      enableDateToggle: false,
      onChangeToInput(calendar) {
        const selected = calendar.context.selectedDates[0]
        if (!selected) return
        input.value = locale === "de" ? selected.split("-").reverse().join(".") : selected
        input.dispatchEvent(new Event("change", { bubbles: true }))
        calendar.hide()
      }
    }

    if (/^\d{4}-\d{2}-\d{2}$/.test(date)) {
      options.selectedDates = [date]
      options.selectedYear = Number(date.slice(0, 4))
      options.selectedMonth = Number(date.slice(5, 7)) - 1
    }

    this.calendar = new VanillaCalendarPro.Calendar(input, options)
    this.calendar.init()
  }

  disconnect() {
    this.calendar?.destroy()
    this.calendar = null
  }
})

application.register("district", class extends Controller {
  static targets = ["input", "menu", "group"]

  filter() {
    const query = this.inputTarget.value.trim().toLowerCase()
    this.groupTargets.forEach(group => {
      const options = group.querySelectorAll('[role="option"]')
      options.forEach(option => {
        option.hidden = !option.textContent.toLowerCase().includes(query)
      })
      group.hidden = !group.querySelector('[role="option"]:not([hidden])')
    })
    this.highlight(null)
    this.toggle(this.groupTargets.some(group => !group.hidden))
  }

  navigate(event) {
    if (event.isComposing) return
    if (event.key === "Escape") return this.close()
    if (this.active && ["Enter", "Tab"].includes(event.key)) {
      if (event.key === "Enter") event.preventDefault()
      return this.select(this.active)
    }
    if (!["ArrowDown", "ArrowUp"].includes(event.key)) return

    event.preventDefault()
    if (!this.menuTarget.classList.contains("show")) this.filter()
    const options = Array.from(this.menuTarget.querySelectorAll('[role="option"]:not([hidden])'))
    if (!options.length) return
    const index = options.indexOf(this.active)
    const next = event.key === "ArrowDown" ? index + 1 : (index < 0 ? -1 : index - 1)
    this.highlight(options.at(next % options.length))
    this.active.scrollIntoView({ block: "nearest" })
  }

  keepFocus(event) {
    // Keep the input focused until the click, but allow dragging the scrollbar.
    if (event.target !== this.menuTarget) event.preventDefault()
  }

  choose(event) {
    const option = event.target.closest('[role="option"]')
    if (option) this.select(option)
  }

  select(option) {
    this.inputTarget.value = option.textContent
    this.inputTarget.dispatchEvent(new Event("input", { bubbles: true }))
    this.inputTarget.dispatchEvent(new Event("change", { bubbles: true }))
    this.close()
  }

  highlight(option) {
    this.active?.classList.remove("active")
    this.active = option
    if (option) {
      option.classList.add("active")
      this.inputTarget.setAttribute("aria-activedescendant", option.id)
    } else {
      this.inputTarget.removeAttribute("aria-activedescendant")
    }
  }

  toggle(open) {
    this.menuTarget.classList.toggle("show", open)
    this.inputTarget.setAttribute("aria-expanded", open)
  }

  close() {
    this.highlight(null)
    this.toggle(false)
  }
})

application.register("sort", class extends Controller {
  static targets = ["list", "label"]

  reorder(event) {
    event.preventDefault()
    const { sortAttr, sortOrder } = event.currentTarget.dataset
    const direction = sortOrder === "asc" ? 1 : -1
    const items = Array.from(this.listTarget.children)
    items.sort((a, b) => direction * (a.getAttribute(sortAttr) - b.getAttribute(sortAttr)))
    this.listTarget.append(...items)
    this.labelTarget.textContent = event.currentTarget.textContent
  }
})

// Migrate a previously saved owner key only when its listing is opened.
application.register("owner", class extends Controller {
  async connect() {
    const { ownerKey, ownerPath } = this.element.dataset
    try {
      const token = localStorage.getItem(ownerKey)
      if (!token) return

      // Opening the email link directly has already set the cookie.
      if (!ownerPath) return localStorage.removeItem(ownerKey)

      const response = await fetch(ownerPath, {
        method: "POST",
        mode: "same-origin",
        redirect: "error",
        headers: { "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content },
        body: new URLSearchParams({ token })
      })
      if (response.status !== 204) return
      localStorage.removeItem(ownerKey)
    } catch (error) {
      // Keep the old key if storage is blocked or the request fails.
      if (error.name === "SecurityError" || error instanceof TypeError) return
      throw error
    }

    if (this.element.isConnected) Turbo.visit(location.href, { action: "replace" })
  }
})

application.register("details", class extends Controller {
  static targets = ["panel", "title"]

  revealTitle() {
    const { top, bottom } = this.titleTarget.getBoundingClientRect()
    const navbarBottom = document.querySelector(".navbar.fixed-top")?.getBoundingClientRect().bottom ?? 0
    if (top < navbarBottom || bottom > window.innerHeight) {
      window.scrollBy({ top: top - navbarBottom })
    }
  }

  toggle(event) {
    const panel = this.panelTarget
    if (panel.classList.contains("collapsing")) return
    event.currentTarget.setAttribute("aria-expanded", !panel.classList.contains("show"))
    bootstrap.Collapse.getOrCreateInstance(panel, { toggle: false }).toggle()
  }
})

application.register("subscription", class extends Controller {
  static targets = ["heading", "form", "email", "noSpam", "submit", "back"]

  toggle() {
    this.headingTarget.hidden = !this.headingTarget.hidden
    this.formTarget.hidden = !this.headingTarget.hidden
    if (!this.formTarget.hidden) {
      this.noSpamTarget.checked = true
      this.update()
      this.emailTarget.focus()
    }
  }

  update() {
    this.submitTarget.hidden = !this.emailTarget.value
    this.backTarget.hidden = !this.submitTarget.hidden
  }
})

application.register("daily-chart", class extends Controller {
  static values = { series: Array }

  connect() {
    const series = this.seriesValue.flatMap(({ name, color, points }) => {
      const data = key => points.map(point => [point.date, point[key]])
      const boundary = { borderWidth: 0, pointHitRadius: 0, order: 1 }
      const bandColor = color + "26" // 15% opacity

      // Each mean is followed by two invisible boundaries. Fill between them behind the lines.
      return [
        { name, color, data: data("mean") },
        { color, data: data("lower"), points: false, dataset: boundary },
        {
          color, data: data("upper"), points: false,
          dataset: { ...boundary, fill: "-1", backgroundColor: bandColor }
        }
      ]
    })

    this.chart = new Chartkick.LineChart(this.element, series, {
      discrete: true, round: 0, curve: false,
      library: {
        interaction: { mode: "index", intersect: false },
        plugins: {
          tooltip: { filter: item => !!item.dataset.label },
          legend: {
            labels: { filter: item => !!item.text },
            onClick(event, { datasetIndex }, { chart }) {
              const visible = !chart.isDatasetVisible(datasetIndex)
              for (let i = datasetIndex; i < datasetIndex + 3; i++) {
                chart.setDatasetVisibility(i, visible)
              }
              chart.update()
            }
          }
        }
      }
    })
  }

  disconnect() {
    this.chart.destroy()
  }
})
