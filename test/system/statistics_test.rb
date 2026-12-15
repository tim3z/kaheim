require "application_system_test_case"

class StatisticsTest < ApplicationSystemTestCase
  test "both statistics charts render with Chart.js" do
    HistoryItem.create!(offers_count: 12, requests_count: 8, created_at: 1.day.ago)

    visit stats_statistiken_path

    assert_selector ".chart canvas", count: 2
    assert page.evaluate_script(<<~JS)
      Array.from(document.querySelectorAll(".chart canvas")).every(canvas => {
        const chart = Chart.getChart(canvas);
        return chart && chart.data.datasets.length === 2 &&
          chart.data.datasets.every(dataset => dataset.data.length > 0);
      })
    JS
  end
end
