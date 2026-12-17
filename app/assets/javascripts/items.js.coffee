# list view details toggle
$(document).on 'click', '.toggle-collapse', ->
  $(this).parents('.item').find('div.short:not(.transition), div.long:not(.transition)').toggle()
  $(this).parents('.item').find('div.short.transition, div.long.transition').slideToggle(300)

$(document).on 'click', '.gender-select-item', (event) ->
  $('#gender-select-button').html($(this).find('.gender-label').html())
  $('#request_gender').val($(this).data('gender'))
  $('#offer_gender').val($(this).data('gender'))
  event.preventDefault()

# item sorting
$(document).on 'click', '.sort-trigger', (event) ->
  $('#current-sort-type').text($(this).text())
  $('.sort .sort-item').tsort(order: $(this).data('sort-order'), attr: $(this).data('sort-attr'))
  event.preventDefault()

document.addEventListener "turbo:load", ->
  $('.short-description').on('input', ->
    $(this).siblings('.input-group-text').text(140 - this.value.length)
  ).trigger('input')

  locale = document.body.dataset.locale
  $('[data-behaviour~=datepicker]').each ->
    input = this
    date = if locale == 'de' then input.value.split('.').reverse().join('-') else input.value
    options =
      inputMode: true
      locale: locale
      enableDateToggle: false
      onChangeToInput: (calendar) ->
        selected = calendar.context.selectedDates[0]
        return unless selected
        input.value = if locale == 'de' then selected.split('-').reverse().join('.') else selected
        $(input).trigger('change')
        calendar.hide()

    if /^\d{4}-\d{2}-\d{2}$/.test(date)
      options.selectedDates = [date]
      options.selectedYear = Number(date.slice(0, 4))
      options.selectedMonth = Number(date.slice(5, 7)) - 1

    calendar = new VanillaCalendarPro.Calendar(input, options)
    calendar.init()
    $(input).data('calendar', calendar)

  # district select
  $('select.select2').select2(allowClear: true, width: '100%')

  $('.request-edit-link').each ->
    item_id = $(this).data('id')
    item_type = $(this).data('type')
    token = localStorage.getItem(item_type + '-' + item_id)
    if (token)
      inline_button = $(this).find('.inline-button')
      inline_button.removeClass('toggle-collapse')
      inline_button.on 'click', (event) ->
        Turbo.visit("/#{item_type}s/#{item_id}/owner_show?token=#{encodeURIComponent(token)}")


document.addEventListener "turbo:before-cache", ->
  $('[data-behaviour~=datepicker]').each ->
    $(this).data('calendar')?.destroy()
  $('select.select2-hidden-accessible').select2('destroy')

@store_owner_token = (item_id, item_type) ->
  urlParams = new URLSearchParams(window.location.search)
  token = urlParams.get('token')
  if (token)
    localStorage.setItem(item_type + '-' + item_id, token)
