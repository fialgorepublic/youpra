module Response

  # data[:type] = 1 , success
  # data[:type] = 2 , error
  # data[:type] = 3 , email-already-exist-error
  # data[:type] = 4 , prediction-submitted
  def json_response(success, message = "", data = {})
    response_data = {}
    response_data[:success] = success
    response_data[:message] = message
    response_data[:data] = data
    render json: response_data
  end
end