require 'net/http'
require 'openssl'
require_relative 'history_error'

module HTTP
  # Refusals and failures that can go away by themselves, or with a VPN.
  TEMPORARY = [Net::HTTPForbidden, Net::HTTPRequestTimeout, Net::HTTPTooManyRequests, Net::HTTPServerError].freeze

  # Sends a Net::HTTP request and returns the response body. The hint, if any, is
  # added to UnreachableErrors. Any other failure means that the site has changed.
  def self.fetch(request, hint: nil)
    suffix = " (#{hint})" if hint
    uri = request.uri
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https', open_timeout: 10, read_timeout: 30) do |http|
      http.request(request)
    end
    case response
    when Net::HTTPSuccess then response.body.force_encoding(Encoding::UTF_8)
    when *TEMPORARY then raise UnreachableError, "HTTP #{response.code} from #{uri.host}#{suffix}"
    else raise HistoryError, "unexpected HTTP #{response.code} from #{uri.host}, the site may have changed"
    end
  rescue SocketError, SystemCallError, IOError, Timeout::Error, OpenSSL::SSL::SSLError, Net::ProtocolError => e
    raise UnreachableError, "could not reach #{uri.host}: #{e.message}#{suffix}"
  end
end
