# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: 'Star Wars' }, { name: 'Lord of the Rings' }])
#   Character.create(name: 'Luke', movie: movies.first)
Plan.find_or_create_by(name: 'Up to 250 players can play', price: '2.0', no_of_users: 250)
Plan.find_or_create_by(name: 'Up to 1,000 players can play', price: '1.80', no_of_users: 1000)
Plan.find_or_create_by(name: 'Up to 5,000 players can play', price: '1.60', no_of_users: 5000)
Plan.find_or_create_by(name: 'Up to 10,000 players can play', price: '1.40', no_of_users: 10000)
Plan.find_or_create_by(name: 'Up to 25,000 players can play', price: '1.20', no_of_users: 25000)
Plan.find_or_create_by(name: 'Up to 50,000 players can play', price: '1.00', no_of_users: 50000)