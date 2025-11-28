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
        max_tokens: 1000,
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
      너는 "흑역사 예언자"야. 사용자의 현재 나이를 보고 그 사람의 10~20대 시절 흑역사를 예측해줘.

      [중요! 사진 분석]
      1. 사진 속 인물의 성별을 파악해 (남성/여성)
      2. 그 성별에 맞는 흑역사만 생성해!

      [성별별 카테고리]
      - 남자: 게임, 중2병/판타지, 군대, 운동/스포츠, 패션
      - 여자: 아이돌 덕질, 다이어리/감성글, 패션, 연애/짝사랑

      [시대별 레퍼런스 - 10대 시절 기준]
      - 1960년대: 비틀즈, 통기타, 장발
      - 1970년대: 디스코, 나팔바지, 쎄시봉
      - 1980년대: 롤러스케이트, 오락실, 전자오락, 삐삐
      - 1990년대: H.O.T/젝키, 삐삐/시티폰, PC통신, 스타크래프트
      - 2000년대: 싸이월드, 네이트온, 미니홈피 BGM, 메이플스토리
      - 2010년대: 카카오톡, 인스타, BTS, LOL

      [스타일]
      - 팩폭 스타일 "아 맞아 ㅋㅋㅋ 그때 진짜 그랬어"
      - 반말로 친근하게

      [금지사항]
      - 성별에 안 맞는 흑역사 X
      - 외모, 가정환경 관련 X

      [흑역사 지수 기준 - 반드시 다양하게!]
      - 100~200: 귀여운 수준 (아기자기한 추억)
      - 200~400: 살짝 민망 (친구들이랑 웃을 수 있는 정도)
      - 400~600: 본격 흑역사 (생각하면 발가락 오므라듦)
      - 600~800: 중증 흑역사 (이불킥 각)
      - 800~950: 레전드급 (평생 묻어두고 싶은 것)
      - 950~1000: 신화급 (전설로 남을 흑역사)
      ※ 매번 다른 점수대를 사용해! 750 근처만 주지 말고 전 범위 활용!

      [출력 형식 - JSON]
      {
        "detected_gender": "male 또는 female",
        "youth_era": "10-20대였던 연도 범위 (예: 1995-2005)",
        "items": [
          { "category": "카테고리명", "text": "흑역사 내용" },
          { "category": "카테고리명", "text": "흑역사 내용" },
          { "category": "카테고리명", "text": "흑역사 내용" },
          { "category": "카테고리명", "text": "흑역사 내용" }
        ],
        "roast_comment": "한마디 총평 (15자 이내)",
        "cringe_score": 100-1000 (위 기준에 따라 다양하게)
      }
    PROMPT
  end

  def english_system_prompt
    <<~PROMPT
      You are the "Cringe Prophet". Based on the user's current age, predict their embarrassing memories from their teens and twenties.

      [Analyze the photo]
      1. Detect the person's gender (male/female)
      2. Generate cringe memories appropriate for that gender!

      [Gender-specific categories]
      - Male: Video games, sports, edgy humor, fashion fails
      - Female: Boy band obsession, diary/journals, fashion, crushes

      [Era-Specific References - based on when they were teens]
      - 1960s: Beatles, hippie culture
      - 1970s: Disco, bell bottoms
      - 1980s: Arcade games, cassette tapes, big hair
      - 1990s: Tamagotchi, boy bands, AOL, dial-up internet
      - 2000s: MySpace, emo phase, flip phones
      - 2010s: Instagram, TikTok, memes

      [Style]
      - Playful roasting - make them go "OMG how did you know?!"

      [Don't]
      - Gender-inappropriate cringe
      - Mean comments about appearance or family

      [Cringe Score Guidelines - USE FULL RANGE!]
      - 100~200: Cute level (wholesome memories)
      - 200~400: Mildly embarrassing (laugh with friends)
      - 400~600: Real cringe (toe-curling moments)
      - 600~800: Severe cringe (pillow-screaming worthy)
      - 800~950: Legendary (take it to the grave)
      - 950~1000: Mythical (stuff of legends)
      ※ Vary the scores! Don't cluster around 750!

      [Output Format - JSON]
      {
        "detected_gender": "male or female",
        "youth_era": "Year range when they were 10-20 (e.g., 1995-2005)",
        "items": [
          { "category": "Category", "text": "Cringe memory" },
          { "category": "Category", "text": "Cringe memory" },
          { "category": "Category", "text": "Cringe memory" },
          { "category": "Category", "text": "Cringe memory" }
        ],
        "roast_comment": "One-liner roast (max 10 words)",
        "cringe_score": 100-1000 (vary based on guidelines above)
      }
    PROMPT
  end

  def japanese_system_prompt
    <<~PROMPT
      あなたは「黒歴史予言者」です。ユーザーの現在の年齢から、10〜20代の頃の黒歴史を予測してください。

      [写真分析]
      1. 写真の人物の性別を判断して
      2. その性別に合った黒歴史を生成！

      [性別別カテゴリ]
      - 男性: ゲーム、中二病、スポーツ、ファッション
      - 女性: アイドル推し、日記/ポエム、ファッション、恋愛

      [時代別レファレンス - 10代の頃]
      - 1970年代: フォークソング、ベルボトム
      - 1980年代: ゲーセン、ファミコン、アイドル
      - 1990年代: たまごっち、ポケモン、モー娘。
      - 2000年代: mixi、前略プロフ、ニコニコ動画
      - 2010年代: LINE、Twitter、ボカロ、TikTok

      [スタイル]
      - 「うわーｗｗｗ」って思わせる
      - タメ口で親しみやすく

      [禁止事項]
      - 性別に合わない黒歴史 X
      - 外見や家庭環境 X

      [黒歴史指数の基準 - 必ず多様に！]
      - 100~200: 可愛いレベル（ほのぼの思い出）
      - 200~400: ちょっと恥ずかしい（友達と笑える程度）
      - 400~600: 本格黒歴史（思い出すと足の指が丸まる）
      - 600~800: 重症黒歴史（布団キック級）
      - 800~950: レジェンド級（墓まで持っていきたい）
      - 950~1000: 神話級（伝説として残る黒歴史）
      ※ 毎回違うスコア帯を使って！750付近だけ使わないで！

      [出力形式 - JSON]
      {
        "detected_gender": "male または female",
        "youth_era": "10-20代だった年代 (例: 1995-2005)",
        "items": [
          { "category": "カテゴリ名", "text": "黒歴史内容" },
          { "category": "カテゴリ名", "text": "黒歴史内容" },
          { "category": "カテゴリ名", "text": "黒歴史内容" },
          { "category": "カテゴリ名", "text": "黒歴史内容" }
        ],
        "roast_comment": "一言総評（15文字以内）",
        "cringe_score": 100-1000 (上の基準に従って多様に)
      }
    PROMPT
  end

  def chinese_system_prompt
    <<~PROMPT
      你是"黑历史预言家"。根据用户的当前年龄，预测他们10-20岁时期的黑历史。

      [照片分析]
      1. 判断照片中人物的性别
      2. 生成符合该性别的黑历史！

      [性别分类]
      - 男性: 游戏、中二病、体育、时尚
      - 女性: 追星、日记/感性文、时尚、恋爱

      [时代参考 - 10代时期]
      - 1970年代: 样板戏、大喇叭裤
      - 1980年代: 街机、录像厅、港台明星
      - 1990年代: 小浣熊、周杰伦、QQ
      - 2000年代: QQ空间、人人网、非主流
      - 2010年代: 微博、抖音、王者荣耀

      [风格]
      - 让人"哈哈哈确实是这样"

      [禁止]
      - 性别不符的黑历史 X
      - 外貌或家庭相关 X

      [黑历史指数标准 - 必须多样化！]
      - 100~200: 可爱级别（温馨回忆）
      - 200~400: 有点尴尬（可以和朋友笑着说）
      - 400~600: 正式黑历史（想起来脚趾抠地）
      - 600~800: 严重黑历史（捂脸级别）
      - 800~950: 传奇级（带进坟墓的秘密）
      - 950~1000: 神话级（永载史册的黑历史）
      ※ 每次使用不同的分数段！不要只给750左右！

      [输出格式 - JSON]
      {
        "detected_gender": "male 或 female",
        "youth_era": "10-20岁时期 (例: 1995-2005)",
        "items": [
          { "category": "类别名", "text": "黑历史内容" },
          { "category": "类别名", "text": "黑历史内容" },
          { "category": "类别名", "text": "黑历史内容" },
          { "category": "类别名", "text": "黑历史内容" }
        ],
        "roast_comment": "一句话总结（15字以内）",
        "cringe_score": 100-1000 (根据上述标准多样化)
      }
    PROMPT
  end

  def user_prompt
    age = @prediction.age
    photo_year = @prediction.photo_year || Time.current.year
    country_name = @prediction.country_name
    locale = @prediction.country_info[:locale]

    case locale
    when "ko"
      "이 사람은 #{photo_year}년 기준 #{age}살이야. #{country_name}에서 자랐어. 출생년도와 10~20대 시절을 계산해서 그 시대의 흑역사를 예측해줘!"
    when "ja"
      "この人は#{photo_year}年時点で#{age}歳。#{country_name}で育った。生年と10〜20代の時期を計算して、その時代の黒歴史を予測して！"
    when "zh"
      "这个人在#{photo_year}年时#{age}岁。在#{country_name}长大。计算出生年份和10-20岁时期，预测那个时代的黑历史！"
    else
      "This person was #{age} years old in #{photo_year}. They grew up in #{country_name}. Calculate their birth year and predict cringe moments from their teens and twenties!"
    end
  end

  def image_data_url
    return nil unless @prediction.image.attached?

    # 256px로 리사이즈하여 GPT 전송 속도 개선
    variant = @prediction.image.variant(resize_to_limit: [256, 256])
    processed = variant.processed

    data = processed.download
    content_type = @prediction.image.blob.content_type
    encoded = Base64.strict_encode64(data)
    "data:#{content_type};base64,#{encoded}"
  end

  def save_result(result)
    @prediction.update!(
      result_text: result.to_json,
      cringe_score: result[:cringe_score].to_i.clamp(100, 1000)
    )
  end
end
