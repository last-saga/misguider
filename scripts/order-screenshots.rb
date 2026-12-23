# Puts the App Store screenshots of every language in file-name order.
# fastlane uploads them in parallel, and its own sorting never runs when Apple answers 500 while it waits.
# Only the order is changed. Usage: ruby scripts/order-screenshots.rb <asc_key.json> <bundle id> <version>
require 'spaceship'
require 'net/http'
require 'json'
KEY, BUNDLE, VERSION = ARGV
TOKEN = Spaceship::ConnectAPI::Token.from(filepath: KEY)

def call(verb, path, body = nil)
  uri = URI(path.start_with?('http') ? path : "https://api.appstoreconnect.apple.com/v1/#{path}")
  8.times do |i|
    TOKEN.refresh! if TOKEN.expired?
    req = Net::HTTP.const_get(verb).new(uri)
    req['Authorization'] = "Bearer #{TOKEN.text}"
    req['Content-Type'] = 'application/json'
    req.body = JSON.generate(body) if body
    res = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |h| h.request(req) }
    return(res.body.to_s.empty? ? {} : JSON.parse(res.body)) if res.code.to_i < 300
    raise "#{verb} #{uri.path}: #{res.code} #{res.body}" unless res.code.to_i >= 500 || res.code.to_i == 429
    puts "  #{res.code} from Apple, trying again (#{i + 1})"
    sleep 5 * (i + 1)
  end
  raise "#{verb} #{uri.path}: Apple kept failing"
end

def names(set)
  call('Get', "appScreenshotSets/#{set}/appScreenshots?limit=50")['data']
end

app = call('Get', "apps?filter%5BbundleId%5D=#{BUNDLE}")['data'].find { |a| a['attributes']['bundleId'] == BUNDLE } or raise 'App not found'
ver = call('Get', "apps/#{app['id']}/appStoreVersions?filter%5BversionString%5D=#{VERSION}&filter%5Bplatform%5D=IOS")['data'].first or raise 'Version not found'
bad = 0
call('Get', "appStoreVersions/#{ver['id']}/appStoreVersionLocalizations?limit=50")['data'].each do |loc|
  call('Get', "appStoreVersionLocalizations/#{loc['id']}/appScreenshotSets?limit=50")['data'].each do |set|
    now = names(set['id'])
    want = now.sort_by { |s| s['attributes']['fileName'] }
    if now.map { |s| s['id'] } != want.map { |s| s['id'] }
      call('Patch', "appScreenshotSets/#{set['id']}/relationships/appScreenshots", { data: want.map { |s| { type: 'appScreenshots', id: s['id'] } } })
      now = names(set['id'])
    end
    list = now.map { |s| s['attributes']['fileName'] }
    states = now.map { |s| (s['attributes']['assetDeliveryState'] || {})['state'] }.uniq
    ok = list == list.sort && list.size == 5 && states == ['COMPLETE']
    bad += 1 unless ok
    puts "#{ok ? 'OK ' : 'BAD'} #{loc['attributes']['locale']} #{set['attributes']['screenshotDisplayType']} #{list.join(' ')} #{states.join(',')}"
  end
end
abort "#{bad} sets are not right" if bad > 0
puts 'All sets are complete and in order'
