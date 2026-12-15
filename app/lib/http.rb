require 'net/http'
require 'openssl'
require_relative 'history_error'

module HTTP
  # Sends a Net::HTTP request and returns the response body. The hint, if any, is added to errors.
  def self.fetch(request, hint: nil)
    suffix = " (#{hint})" if hint
    uri = request.uri
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 30) do |http|
      http.request(request)
    end
    raise UnreachableError, "HTTP #{response.code} from #{uri.host}#{suffix}" unless response.is_a?(Net::HTTPSuccess)

    response.body.force_encoding(Encoding::UTF_8)
  rescue SocketError, SystemCallError, IOError, Timeout::Error, OpenSSL::SSL::SSLError, Net::ProtocolError => e
    raise UnreachableError, "could not reach #{uri.host}: #{e.message}#{suffix}"
  end
end
