require 'socket'
require_relative 'test_helper'
require_relative '../app/lib/http'

# Runs against a server on this machine, so no network is needed.
class TestHTTP < Minitest::Test
  def test_returns_the_body_as_utf8
    body = respond_with('200 OK', 'café') { |request| HTTP.fetch(request) }

    assert_equal 'café', body
    assert_equal Encoding::UTF_8, body.encoding
  end

  def test_refusals_and_temporary_failures_mean_unreachable
    ['403 Forbidden', '408 Request Timeout', '429 Too Many Requests', '500 Internal Server Error', '503 Service Unavailable'].each do |status|
      error = respond_with(status) { |request| assert_raises(HistoryError, status) { HTTP.fetch(request, hint: 'a hint') } }

      assert_instance_of UnreachableError, error, status
      assert_equal "HTTP #{status[0, 3]} from 127.0.0.1 (a hint)", error.message
    end
  end

  def test_other_responses_mean_the_site_has_changed
    ['301 Moved Permanently', '302 Found', '400 Bad Request', '404 Not Found', '410 Gone'].each do |status|
      error = respond_with(status) { |request| assert_raises(HistoryError, status) { HTTP.fetch(request, hint: 'a hint') } }

      assert_instance_of HistoryError, error, status
      assert_equal "unexpected HTTP #{status[0, 3]} from 127.0.0.1, the site may have changed", error.message
    end
  end

  def test_connection_failures_mean_unreachable
    server = TCPServer.new('127.0.0.1', 0)
    port = server.addr[1]
    server.close

    error = assert_raises(UnreachableError) { HTTP.fetch(get(port)) }
    assert_match(/could not reach 127.0.0.1/, error.message)
  end

  private

  def get(port)
    Net::HTTP::Get.new(URI("http://127.0.0.1:#{port}/"))
  end

  # Answers a single request with the given status.
  def respond_with(status, body = '')
    server = TCPServer.new('127.0.0.1', 0)
    thread = Thread.new do
      client = server.accept
      nil until client.gets.to_s.chomp.empty?
      client.write("HTTP/1.1 #{status}\r\nContent-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}")
      client.close
    end
    yield get(server.addr[1])
  ensure
    thread&.kill
    server&.close
  end
end
