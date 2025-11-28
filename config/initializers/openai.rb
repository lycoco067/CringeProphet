# frozen_string_literal: true

OpenAI.configure do |config|
  config.access_token = ENV["OPENAI_API_KEY"] || Rails.application.credentials.dig(:openai, :api_key)
  config.request_timeout = 60 # 60초 타임아웃
end
