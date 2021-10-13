module Response

  def json_response(success, message = "", data = {})
    response_data = {}
    response_data[:success] = success
    response_data[:message] = message
    response_data[:data] = data
    render json: response_data
  end
end