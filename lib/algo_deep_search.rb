class Hash
  def find_all_values_for(key)
    result = []
    result << self[key]
    self.values.each do |hash_value|
      if hash_value.is_a?(Array)
        values = hash_value
      elsif hash_value.is_a?(Hash)
        values = [hash_value]
      else
        next
      end
      values.each do |value|
        result += value.find_all_values_for(key) if value.is_a? Hash
      end
    end
    result.compact
  end
end