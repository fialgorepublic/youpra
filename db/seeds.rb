# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: 'Star Wars' }, { name: 'Lord of the Rings' }])
#   Character.create(name: 'Luke', movie: movies.first)
#

user = User.find_or_initialize_by(email: "admin@youpra.com")
user.password = "admin@123"
user.role = 1
user.save if user.new_record?

unless User.exists?(email: "update@youpra.com")
  User.new.tap do |u|
    u.email = "update@youpra.com"
    u.password = "you@2!1#3pra"
    u.role = 4
    u.save
  end
end

zar = Currency.find_or_create_by(name: 'ZAR')
usd = Currency.find_or_create_by(name: 'USD')
Currency.find_or_create_by(name: 'AUD')
Currency.find_or_create_by(name: 'NZD')
Currency.find_or_create_by(name: 'EUR')
Currency.find_or_create_by(name: 'GBP')

Plan.find_or_create_by(name: 'Up to 250 players can play ...', price: 2.00, no_of_users: 250, currency: zar)
Plan.find_or_create_by(name: 'Up to 1,000 players can play ...', price: 1.80, no_of_users: 1000, currency: zar)
Plan.find_or_create_by(name: 'Up to 5,000 players can play ...', price: 1.60, no_of_users: 5000, currency: zar)
Plan.find_or_create_by(name: 'Up to 10,000 players can play ...', price: 1.40, no_of_users: 10000, currency: zar)
Plan.find_or_create_by(name: 'Up to 25,000 players can play ...', price: 1.20, no_of_users: 25000, currency: zar)
Plan.find_or_create_by(name: 'Up to 50,000 players can play ...', price: 1.00, no_of_users: 50000, currency: zar)
Plan.find_or_create_by(name: 'Up to 1000,000 players can play ...', price: 0.80, no_of_users: 1000000, currency: zar)
Plan.find_or_create_by(name: 'Up to 250,000 players can play ...', price: 0.60, no_of_users: 250000, currency: zar)
Plan.find_or_create_by(name: 'More than 250,000 players can play ...', price: 0.40, no_of_users: 250000, currency: zar)
Plan.find_or_create_by(name: 'More than 1,000,000 players can play ...', price: 0.20, no_of_users: 1000000, currency: zar)

Plan.find_or_create_by(name: 'Up to 250 players can play ...', price: 0.15, no_of_users: 250, currency: usd)
Plan.find_or_create_by(name: 'Up to 1,000 players can play ...', price: 0.14, no_of_users: 1000, currency: usd)
Plan.find_or_create_by(name: 'Up to 5,000 players can play ...', price: 0.12, no_of_users: 5000, currency: usd)
Plan.find_or_create_by(name: 'Up to 10,000 players can play ...', price: 0.11, no_of_users: 10000, currency: usd)
Plan.find_or_create_by(name: 'Up to 25,000 players can play ...', price: 0.09, no_of_users: 25000, currency: usd)
Plan.find_or_create_by(name: 'Up to 50,000 players can play ...', price: 0.08, no_of_users: 50000, currency: usd)
Plan.find_or_create_by(name: 'Up to 1000,000 players can play ...', price: 0.06, no_of_users: 1000000, currency: usd)
Plan.find_or_create_by(name: 'Up to 250,000 players can play ...', price: 0.05, no_of_users: 250000, currency: usd)
Plan.find_or_create_by(name: 'More than 250,000 players can play ...', price: 0.03, no_of_users: 250000, currency: usd)
Plan.find_or_create_by(name: 'More than 1,000,000 players can play ...', price: 0.02, no_of_users: 1000000, currency: usd)

sport = Sport.find_or_create_by(
  name: "American Football",
  short_name: "football",
  sport_type: 1
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/Group 21.svg")}")
sport.sort_order = 8
sport.save!

# sport = Sport.find_or_create_by(
#   name: "Ausie Rules Football",
#   short_name: "afl",
#   sport_type: 1
# )
# sport.image = File.open("#{Rails.root.join("vendor/themes/youpra/img/sports/Group 25.svg")}")
# sport.save!
#
sport = Sport.find_or_create_by(
  name: "Baseball",
  short_name: "baseball",
  sport_type: 1
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/Group 19.svg")}")
sport.sort_order = 6
sport.save!

sport = Sport.find_or_create_by(
  name: "Basketball",
  short_name: "bsktbl",
  sport_type: 1
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/Group 22.svg")}")
sport.sort_order = 4
sport.save!

sport = Sport.find_or_create_by(
  name: "Cricket",
  short_name: "cricket",
  sport_type: 2
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/cricket.svg")}")
sport.sort_order = 3
sport.save!

# sport = Sport.find_or_create_by(
#   name: "Darts",
#   short_name: "darts",
#   sport_type: 3
# )
# sport.image = File.open("#{Rails.root.join("vendor/themes/youpra/img/sports/Group 17.svg")}")
# sport.save!
#
sport = Sport.find_or_create_by(
  name: "Golf",
  short_name: "golf",
  sport_type: 3
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/golf_icon_color.svg")}")
sport.sort_order = 7
sport.save!

sport = Sport.find_or_create_by(
  name: "Formula One",
  short_name: "f1-schedule",
  sport_type: 3
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/formula-one.svg")}")
sport.sort_order = 5
sport.save!

sport = Sport.find_or_create_by(
  name: "MotoGP",
  short_name: "motogp-schedule",
  sport_type: 3
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/motogp-bike.svg")}")
sport.sort_order = 9
sport.save!

sport = Sport.find_or_create_by(
  name: "Ice Hockey",
  short_name: "hockey",
  sport_type: 1
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/hockey.svg")}")
sport.sort_order = 11
sport.save!

# sport = Sport.find_or_create_by(
#   name: "Rugby",
#   short_name: "rugby",
#   sport_type: 1
# )
# sport.image = File.open("#{Rails.root.join("vendor/themes/youpra/img/sports/Group 1.svg")}")
# sport.save!
#
# sport = Sport.find_or_create_by(
#   name: "Rugby League",
#   short_name: "rugbyleague",
#   sport_type: 1
# )
# sport.image = File.open("#{Rails.root.join("vendor/themes/youpra/img/sports/Group 1.svg")}")
# sport.save!

# sport = Sport.find_or_create_by(
#   name: "Rugby Sevens",
#   short_name: nil,
#   sport_type: 1
# )
# sport.image = File.open("#{Rails.root.join("vendor/themes/youpra/img/sports/Group 1.svg")}")
# sport.save!
#
sport = Sport.find_or_create_by(
  name: "Rugby Union",
  short_name: "rugby",
  sport_type: 1
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/Group 25.svg")}")
sport.sort_order = 1
sport.save!

sport = Sport.find_or_create_by(
  name: "Soccer",
  short_name: "soccernew",
  sport_type: 1
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/Group 18.svg")}")
sport.sort_order = 2
sport.save!

#
sport = Sport.find_or_create_by(
  name: "Tennis",
  short_name: "tennis_scores",
  sport_type: 1
)
sport.image = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/sports/tennis.svg")}")
sport.sort_order = 10
sport.save!

# sport = Sport.find_or_create_by(
#   name: "Race (excl. motorsport)",
#   short_name: nil,
#   sport_type: 3
# )
#
# sport = Sport.find_or_create_by(
#   name: "Motorsport",
#   short_name: nil,
#   sport_type: 3
# )
#

sport = Sport.find_or_create_by(
  name: "Other (2 Teams/Players)",
  short_name: nil,
  sport_type: 1
)
sport.sort_order = 100
sport.save!

sport = Sport.find_or_create_by(
  name: "Other (Multi/Indiv/Races)",
  short_name: nil,
  sport_type: 3
)
sport.sort_order = 101
sport.save!

sport = Sport.find_or_create_by(
  name: "Other (Number prediction)",
  short_name: nil,
  sport_type: 4
)
sport.sort_order = 100
sport.save!

advertises = %w(YOUPRA_Advertising YOUPRA_Competition YOUPRA_Multisport_Banner YOUPRA_School_Games YOUPRA_Venue_Owner)
advertises.each do |banner|
  advertise = AdvertiseBanner.find_or_create_by(
    name: banner
  )
  advertise.status = 1
  advertise.banner = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/banners/#{banner}.gif")}")
  advertise.save!
end

c = HowToCategory.find_or_initialize_by(name: "Featured")
c.icon = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/cat_icons/featured.png")}")
c.save

c = HowToCategory.find_or_initialize_by(name: "How-To")
c.icon = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/cat_icons/howto.png")}")
c.save

c = HowToCategory.find_or_initialize_by(name: "For Venue Owners")
c.icon = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/cat_icons/venue_owners.png")}")
c.save

c = HowToCategory.find_or_initialize_by(name: "For Advertisers")
c.icon = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/cat_icons/advertisers.png")}")
c.save

c = HowToCategory.find_or_initialize_by(name: "Promo Video’s")
c.icon = File.open("#{Rails.root.join("vendor/assets/themes/youpra/img/cat_icons/promo.png")}")
c.save