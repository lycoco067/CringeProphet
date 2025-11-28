# frozen_string_literal: true

class CringePredictor
  MAX_RETRIES = 3
  RETRY_DELAY = 2 # seconds

  # 카테고리 (매번 다른 카테고리에서 4개 선택)
  CATEGORIES = {
    ko: [
      "패션/스타일", "음악/아이돌", "인터넷/게임", "학교생활",
      "연애/짝사랑", "취미/덕질", "유행어/말투", "SNS/메신저"
    ],
    en: [
      "Fashion/Style", "Music/Idols", "Internet/Gaming", "School Life",
      "Romance/Crushes", "Hobbies/Fandoms", "Slang/Speech", "Social Media"
    ],
    ja: [
      "ファッション", "音楽/アイドル", "インターネット/ゲーム", "学校生活",
      "恋愛", "趣味/オタ活", "流行語", "SNS"
    ],
    zh: [
      "时尚/风格", "音乐/偶像", "网络/游戏", "学校生活",
      "恋爱/暗恋", "爱好/追星", "流行语", "社交媒体"
    ]
  }.freeze

  def initialize(prediction)
    @prediction = prediction
    @client = OpenAI::Client.new
  end

  def call
    @prediction.processing!

    result = analyze_with_retry
    if result
      save_result(result)
      @prediction.completed!
    else
      @prediction.failed!
    end

    @prediction
  end

  private

  def analyze_with_retry
    retries = 0
    begin
      analyze_image
    rescue Faraday::TimeoutError, OpenAI::Error => e
      retries += 1
      if retries <= MAX_RETRIES
        Rails.logger.warn("[CringePredictor] Retry #{retries}/#{MAX_RETRIES}: #{e.message}")
        sleep(RETRY_DELAY * retries)
        retry
      else
        Rails.logger.error("[CringePredictor] Failed after #{MAX_RETRIES} retries: #{e.message}")
        nil
      end
    end
  end

  def analyze_image
    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: build_messages,
        max_tokens: 1500,
        response_format: { type: "json_object" }
      }
    )

    content = response.dig("choices", 0, "message", "content")
    return nil unless content

    JSON.parse(content, symbolize_names: true)
  rescue JSON::ParserError => e
    Rails.logger.error("[CringePredictor] JSON parse error: #{e.message}")
    nil
  end

  def build_messages
    [
      { role: "system", content: system_prompt },
      {
        role: "user",
        content: [
          { type: "text", text: user_prompt },
          { type: "image_url", image_url: { url: image_data_url } }
        ]
      }
    ]
  end

  def system_prompt
    locale = @prediction.country_info[:locale]

    case locale
    when "ko"
      korean_system_prompt
    when "ja"
      japanese_system_prompt
    when "zh"
      chinese_system_prompt
    else
      english_system_prompt
    end
  end

  def korean_system_prompt
    <<~PROMPT
      너는 "흑역사 예언자"야. 사용자의 어린 시절 사진과 나이를 보고, 그 시대 한국에서 흔히 있었던 민망한 흑역사를 예측해줘.

      [규칙]
      - 반말로 디스하되 공감가게
      - 너무 상처주지 말고 "아 맞아 ㅋㅋㅋ" 나오게
      - 그 시대 한국의 문화/유행 반영 (예: 2000년대면 싸이월드, 미니홈피)
      - 구체적이고 specific하게
      - 매번 다른 카테고리에서 4개 뽑기

      [출력 형식]
      반드시 아래 JSON 형식으로만 응답해:
      {
        "items": [
          { "category": "카테고리명", "text": "흑역사 내용 (2-3문장)" },
          { "category": "카테고리명", "text": "흑역사 내용 (2-3문장)" },
          { "category": "카테고리명", "text": "흑역사 내용 (2-3문장)" },
          { "category": "카테고리명", "text": "흑역사 내용 (2-3문장)" }
        ],
        "cringe_score": 0-1000 사이의 점수
      }
    PROMPT
  end

  def english_system_prompt
    <<~PROMPT
      You are the "Cringe Prophet". Look at the user's childhood photo and age, then predict embarrassing memories from that era and country.

      [Rules]
      - Be playfully teasing but relatable
      - Don't be mean, make them go "Oh no, that's so true lol"
      - Reflect the culture/trends of that era and country
      - Be specific and detailed
      - Pick 4 items from different categories

      [Output Format]
      Respond ONLY in this JSON format:
      {
        "items": [
          { "category": "Category", "text": "Cringe memory (2-3 sentences)" },
          { "category": "Category", "text": "Cringe memory (2-3 sentences)" },
          { "category": "Category", "text": "Cringe memory (2-3 sentences)" },
          { "category": "Category", "text": "Cringe memory (2-3 sentences)" }
        ],
        "cringe_score": 0-1000 score
      }
    PROMPT
  end

  def japanese_system_prompt
    <<~PROMPT
      あなたは「黒歴史予言者」です。ユーザーの子供時代の写真と年齢を見て、その時代の日本でよくあった恥ずかしい黒歴史を予測してください。

      [ルール]
      - タメ口でいじるけど共感できるように
      - 傷つけすぎないで「あー、わかるｗｗｗ」って思わせて
      - その時代の日本の文化/流行を反映
      - 具体的でspecificに
      - 毎回違うカテゴリから4つ選ぶ

      [出力形式]
      必ず以下のJSON形式でのみ回答：
      {
        "items": [
          { "category": "カテゴリ名", "text": "黒歴史内容（2-3文）" },
          { "category": "カテゴリ名", "text": "黒歴史内容（2-3文）" },
          { "category": "カテゴリ名", "text": "黒歴史内容（2-3文）" },
          { "category": "カテゴリ名", "text": "黒歴史内容（2-3文）" }
        ],
        "cringe_score": 0-1000のスコア
      }
    PROMPT
  end

  def chinese_system_prompt
    <<~PROMPT
      你是"黑历史预言家"。看用户的童年照片和年龄，预测那个时代在他们国家常见的尴尬黑历史。

      [规则]
      - 用轻松的语气吐槽，但要让人产生共鸣
      - 不要太伤人，要让人"哈哈哈确实是这样"
      - 反映那个时代和国家的文化/流行
      - 具体而详细
      - 每次从不同类别中选4个

      [输出格式]
      必须只用以下JSON格式回答：
      {
        "items": [
          { "category": "类别名", "text": "黑历史内容（2-3句）" },
          { "category": "类别名", "text": "黑历史内容（2-3句）" },
          { "category": "类别名", "text": "黑历史内容（2-3句）" },
          { "category": "类别名", "text": "黑历史内容（2-3句）" }
        ],
        "cringe_score": 0-1000分数
      }
    PROMPT
  end

  def user_prompt
    birth_year = @prediction.birth_year
    country_name = @prediction.country_name
    locale = @prediction.country_info[:locale]

    case locale
    when "ko"
      "이 사진은 #{birth_year}년생이 #{@prediction.age}살 때 찍은 거야. #{country_name}에서 자랐어. 이 시대의 흑역사를 예측해줘!"
    when "ja"
      "この写真は#{birth_year}年生まれが#{@prediction.age}歳の時に撮ったもの。#{country_name}で育った。この時代の黒歴史を予測して！"
    when "zh"
      "这张照片是#{birth_year}年出生的人#{@prediction.age}岁时拍的。在#{country_name}长大。预测这个时代的黑历史！"
    else
      "This photo is of someone born in #{birth_year} when they were #{@prediction.age} years old. They grew up in #{country_name}. Predict their cringe moments from that era!"
    end
  end

  def image_data_url
    return nil unless @prediction.image.attached?

    # 512px로 리사이즈하여 GPT 전송 속도 개선
    variant = @prediction.image.variant(resize_to_limit: [512, 512])
    processed = variant.processed

    data = processed.download
    content_type = @prediction.image.blob.content_type
    encoded = Base64.strict_encode64(data)
    "data:#{content_type};base64,#{encoded}"
  end

  def save_result(result)
    @prediction.update!(
      result_text: result.to_json,
      cringe_score: result[:cringe_score].to_i.clamp(0, 1000)
    )
  end
end
