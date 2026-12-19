require "test_helper"

class StatsHelperTest < ActionView::TestCase
  test "groups by calendar day and shows the population standard deviation around the mean" do
    travel_to Time.zone.local(2026, 6, 1) do
      # The initial partial year is excluded from the chart.
      HistoryItem.create!(created_at: Time.zone.local(2022, 3, 1), offers_count: 100, requests_count: 100)
      [2023, 2024, 2025].each_with_index do |year, index|
        HistoryItem.create!(created_at: Time.zone.local(year, 3, 1),
                            offers_count: [2, 5, 8][index], requests_count: [0, 0, 9][index])
      end
      HistoryItem.create!(created_at: Time.zone.local(2024, 2, 29), offers_count: 7, requests_count: 4)

      offers, requests = day_of_year_series
      leap_day, march = offers[:points]
      assert_equal 2, offers[:points].size
      assert_equal [7, 7, 7], leap_day.values_at(:lower, :mean, :upper)
      assert_equal 5, march[:mean]
      assert_in_delta 5 - Math.sqrt(6), march[:lower]
      assert_in_delta 5 + Math.sqrt(6), march[:upper]
      assert_equal 0, requests[:points].last[:lower]
      assert_equal 3, requests[:points].last[:mean]
      assert_in_delta 3 + Math.sqrt(18), requests[:points].last[:upper]
    end
  end
end
