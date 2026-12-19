module OffersHelper
  DISTRICTS = {
    "Der Westen" => %w[Daxlanden Grünwinkel Mühlburg Oberreut Weststadt],
    "Die Innenstadt" => %w[Innenstadt],
    "Der Osten" => %w[Durlach Grötzingen Hagsfeld Oststadt Rintheim],
    "Der Norden" => %w[Knielingen Neureut Nordstadt Nordweststadt Waldstadt],
    "Der Süden" => %w[Beiertheim-Bulach Rüppurr Südstadt Südweststadt Weiherfeld-Dammerstock],
    "Die Bergdörfer" => %w[Grünwettersbach Hohenwettersbach Stupferich Palmbach Wolfartsweier]
  }.freeze

  def date_info offer
    out = t('offers.show.from') << ' ' << l(offer.from_date)
    out << ' ' << t('offers.show.to') << ' ' << l(offer.to_date) if offer.to_date
    out
  end

  def address_info offer
    if offer.district && offer.district != ''
      "#{offer.district}, #{offer.street}"
    else
      offer.street
    end
  end
end
