# frozen_string_literal: true

OpenAI.configure do |config|
  config.access_token = Rails.application.credentials.dig(:openai, :api_key)
  config.request_timeout = 60 # 30초 타임아웃 → 60초로 여유있게
end
