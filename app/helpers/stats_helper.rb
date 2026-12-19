module StatsHelper
  def day_of_year_series
    oldest = HistoryItem.minimum(:created_at)
    return [] unless oldest

    start_date = [oldest.beginning_of_year.next_year, 1.year.ago].min
    days = HistoryItem.where('created_at > ?', start_date)
                      .select(:created_at, :offers_count, :requests_count)
                      .group_by { |item| [item.created_at.month, item.created_at.day] }
                      .sort.map(&:last)

    [
      { name: Offer.model_name.human(count: 2), color: '#0b8262', points: daily_points(days, :offers_count) },
      { name: Request.model_name.human(count: 2), color: '#770ba5', points: daily_points(days, :requests_count) }
    ]
  end

  def create_month_averages(type)
    HistoryItem.group_by_month(:created_at).average(type)
  end

  private

  def daily_points(days, type)
    days.map do |items|
      counts = items.map(&type)
      mean = counts.sum.fdiv(counts.size)
      # Population standard deviation across the recorded years for this calendar day.
      deviation = Math.sqrt(counts.sum { |count| (count - mean)**2 } / counts.size)
      {
        date: l(items.first.created_at, format: t('stats.statistics.date_format')),
        mean: mean, lower: [mean - deviation, 0].max, upper: mean + deviation
      }
    end
  end
end
