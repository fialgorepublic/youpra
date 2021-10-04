module ApplicationHelper
	def calculate_unique_point(prediction)
		unique_point = 1 - (prediction.combine_diff.to_f/prediction.unique_point.sum.to_f)
		prediction.unique_point = unique_point
	end

	def calculate_total_points(prediction)
		total_points = prediction.closest_points == 1 ? prediction.unique_point + prediction.result_point + 1 : prediction.unique_point + prediction.result_point 
		prediction.total_points = total_points
	end

	def calculate_closest_points(predictions)
		points = []
		predictions.each do |prediction|
			close_point = {}
			close_point['id'] = prediction.id
			close_point['closest_points'] = prediction.closest_points
			points << close_point
		end
		remove_nil = points.reject{|h| h["closest_points"].nil?}
		sorted = remove_nil.sort_by { |k| k["closest_points"] }
		get_same_minimum = sorted.select {|x| x["closest_points"] == sorted.first["closest_points"]}
		sum_of_user = get_same_minimum.map{|x| x["id"]}
	end

	def calculste_points(get_user, prediction)
		if get_user.include?(prediction.id)
			prediction.closest_points = 1
		else
			prediction.closest_points = 0
		end
	end
end
