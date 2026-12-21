
# require_relative "constants"
CarrierWave.configure do |config|
  # config.asset_host = Constants::URL
  config.asset_host = ENV.fetch("CARRIERWAVE_ASSET_HOST") do
    Rails.env.production? ? nil : "http://localhost:3001"
  end
end