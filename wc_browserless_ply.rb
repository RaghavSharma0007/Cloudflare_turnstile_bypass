
require 'net/http'
require 'uri'
require 'json'
require 'playwright'

# Target website
URL = 'Target website url'

# Browserless API token
TOKEN = "API token"

raise 'BROWSERLESS_TOKEN is not configured' if TOKEN.nil? || TOKEN.empty?

# Browserless configuration
TIMEOUT = 5 * 60 * 100

PROXY = 'residential'
PROXY_COUNTRY = 'gb'

# Browserless unblock endpoint
UNBLOCK_URL = 'https://production-sfo.browserless.io/chromium/unblock'

# Request parameters
QUERY_PARAMS = {
  'token' => TOKEN,
  'timeout' => TIMEOUT,
  'proxy' => PROXY,
  'proxyCountry' => PROXY_COUNTRY,
  'proxySticky' => 'true'
}

# Request payload
OPTIONS = {
  'url' => URL,
  'browserWSEndpoint' => true,
  'cookies' => true,
  'content' => true,
  'screenshot' => true,
  'ttl' => 5000
}


# --------------------------------------------------
# Get Browserless browser session
# --------------------------------------------------

def get_browser_session

  puts 'Requesting target website browser session...'

  uri = URI(UNBLOCK_URL)
  uri.query = URI.encode_www_form(QUERY_PARAMS)

  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl = true
  http.open_timeout = 30
  http.read_timeout = TIMEOUT / 1000 + 30

  request = Net::HTTP::Post.new(uri.request_uri)
  request['Content-Type'] = 'application/json'
  request.body = JSON.generate(OPTIONS)

  response = http.request(request)

  unless response.code.to_i == 200
    raise "Browserless error: #{response.code}\n#{response.body}"
  end

  response_data = JSON.parse(response.body)

  browser_ws_endpoint = response_data['browserWSEndpoint']

  if browser_ws_endpoint.nil? || browser_ws_endpoint.empty?
    raise 'Browserless did not return a WebSocket endpoint'
  end

  puts 'Browser session created successfully!'

  browser_ws_endpoint

end


# --------------------------------------------------
# Connect Playwright to Browserless
# --------------------------------------------------

def main(browser_ws_endpoint)

  # Append API token to WebSocket endpoint
  ws_endpoint = "#{browser_ws_endpoint}?token=#{TOKEN}"

  
  Playwright.create(
  playwright_cli_executable_path: './node_modules/.bin/playwright-core'
  ) do |playwright|

    puts 'Connecting Playwright...'

    browser = playwright.chromium.connect_over_cdp(
      ws_endpoint,
      timeout: 60000
    )

    begin

      # Get existing browser contexts
      contexts = browser.contexts

      # Find Wilson County page
      page = nil

      contexts.each do |context|

        context.pages.each do |existing_page|

          if existing_page.url.include?('wilson.tncrtinfo.com')
            page = existing_page
            break
          end

        end

        break unless page.nil?

      end

      unless page
        raise 'Target website page not found in browser context'
      end

      puts 'Target website page found!'

      puts "Current URL: #{page.url}"

      puts "Page title: #{page.title}"

      # Wait for page to be ready
      page.wait_for_load_state(
  state: 'domcontentloaded',
  timeout: TIMEOUT
)

      # Capture screenshot
      page.screenshot({
  path: 'target_website.png'
})
      puts 'Loaded Page screenshot saved.'

      # Keep session alive for inspection
      page.wait_for_timeout(30000)

    ensure

      browser.close

    end

  end

end


# --------------------------------------------------
# Main execution
# --------------------------------------------------

begin

  browser_ws_endpoint = get_browser_session

  main(browser_ws_endpoint)

rescue StandardError => e

  puts "Execution failed: #{e.message}"

  puts e.backtrace.first(5)

end
