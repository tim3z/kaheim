require "application_system_test_case"

class StatisticsTest < ApplicationSystemTestCase
  test "only the daily chart shows deviation bands and toggles them with their lines" do
    [[2022, 10, 4], [2023, 12, 6], [2024, 16, 8]].each do |year, offers, requests|
      [1, 2].each do |day|
        HistoryItem.create!(offers_count: offers, requests_count: requests,
                            created_at: Time.zone.local(year, 5, day))
      end
    end

    visit stats_statistiken_path

    assert_selector ".chart canvas", count: 2
    assert page.evaluate_script(<<~JS)
      (() => {
        const [daily, monthly] = Array.from(document.querySelectorAll(".chart canvas"), canvas => Chart.getChart(canvas))
        return monthly.data.datasets.length === 2 &&
          monthly.data.datasets.every(dataset => dataset.data.length > 0 && !dataset.fill) &&
          daily.legend.legendItems.length === 2 &&
          daily.data.datasets.filter(dataset => dataset.fill).length === 2 &&
          daily.data.datasets.every(dataset => dataset.data.length === 2)
      })()
    JS

    assert_equal [false, false, false, true, true, true], page.evaluate_script(<<~JS)
      (() => {
        const chart = Chart.getChart(document.querySelector(".chart canvas"))
        const legend = chart.legend
        legend.options.onClick(null, legend.legendItems[0], legend)
        return chart.data.datasets.map((_, index) => chart.isDatasetVisible(index))
      })()
    JS
  end
end
