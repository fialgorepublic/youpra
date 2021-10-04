class Advertise < ApplicationRecord
	belongs_to :game
	belongs_to :plan
	has_one_attached :logo

		COUNTRY = [
        	{source: 'JFK', destination: 'ATL', price: 150},
         	{ source: 'ATL', destination: 'SFO', price: 400},
         	{ source: 'ORD', destination: 'LAX', price: 200},
         	{source: 'LAX', destination: 'DFW', price: 80}
       	]
	def self.find_path(source, destination)
       	
       	COUNTRY.each do |con|
       		debugger
       	end


	end
end
