require 'net/http'
require 'json'
require 'uri'
require 'date'

def history_request(url, game_name)
  uri = URI(url)
  https = Net::HTTP.new(uri.host, uri.port)
  https.use_ssl = true
  https.read_timeout = 30
  https.open_timeout = 10

  start_date = Date.today.prev_year.strftime('%d/%m/%Y')
  end_date = Date.today.strftime('%d/%m/%Y')

  request = Net::HTTP::Post.new(uri)
  form_data = [['gameName', game_name], ['startDate', start_date], ['endDate', end_date], ['offset', '0'], ['limit', '51']]
  request.set_form form_data, 'multipart/form-data'
  
  begin
    response = https.request(request)
    response_code = response.code.to_i
    
    if response_code != 200
      return [response_code, nil]
    end
    
    parsed_body = JSON.parse(response.read_body)
    [response_code, parsed_body]
  rescue JSON::ParserError => e
    warn "Failed to parse JSON response: #{e.message}"
    [500, nil]
  rescue Net::TimeoutError => e
    warn "Request timeout: #{e.message}"
    [408, nil]
  rescue StandardError => e
    warn "Request failed: #{e.message}"
    [500, nil]
  end
end
