# frozen_string_literal: true

module PredictionsHelper
  # 나라별 로딩 메시지
  LOADING_MESSAGES = {
    "kr" => [
      "싸이월드 발자국 흔적 추적 중...",
      "중2병 감지 스캔 중...",
      "네이트온 대화 기록 발굴 중...",
      "미니홈피 BGM 분석 중...",
      "버디버디 상태메시지 해독 중...",
      "학창시절 일기장 들여다보는 중...",
      "H.O.T 팬클럽 가입 여부 확인 중...",
      "문방구 스티커 컬렉션 검색 중...",
      "다마고치 사망 기록 조회 중...",
      "아이러브스쿨 동창 목록 분석 중...",
      "카카오스토리 흑역사 발굴 중...",
      "클래시오브클랜 마을 상태 확인 중..."
    ],
    "us" => [
      "Scanning MySpace profiles...",
      "Analyzing AIM away messages...",
      "Decoding your Xanga diary...",
      "Reviewing LiveJournal posts...",
      "Excavating old Facebook statuses...",
      "MSN Messenger history detected..."
    ],
    "jp" => [
      "mixi足あと追跡中...",
      "中二病スキャン中...",
      "プリクラ画像分析中...",
      "ブログ黒歴史発掘中...",
      "ニコニコ動画コメント解析中...",
      "前略プロフ調査中..."
    ],
    "cn" => [
      "QQ空间访客记录追踪中...",
      "中二病检测扫描中...",
      "人人网相册分析中...",
      "博客黑历史挖掘中...",
      "贴吧发言记录调查中...",
      "童年回忆解码中..."
    ],
    "uk" => [
      "Scanning Bebo profiles...",
      "Analyzing MSN screen names...",
      "Decoding your diary entries...",
      "Reviewing old Facebook posts...",
      "Excavating MySpace memories...",
      "Analyzing childhood photos..."
    ],
    "au" => [
      "Scanning MySpace profiles...",
      "Analyzing MSN memories...",
      "Decoding your school diary...",
      "Reviewing Facebook history...",
      "Excavating old Bebo posts...",
      "Deciphering childhood secrets..."
    ]
  }.freeze

  def loading_messages_for(country)
    LOADING_MESSAGES[country] || LOADING_MESSAGES["us"]
  end

  # 예측 결과를 컴포넌트 형식으로 변환
  def format_predictions(prediction)
    items = prediction.cringe_items
    return [] if items.empty?

    # 카테고리별 이모지 매핑
    category_emojis = {
      "패션/스타일" => "👗", "Fashion/Style" => "👗", "ファッション" => "👗", "时尚/风格" => "👗",
      "음악/아이돌" => "🎵", "Music/Idols" => "🎵", "音楽/アイドル" => "🎵", "音乐/偶像" => "🎵",
      "인터넷/게임" => "🎮", "Internet/Gaming" => "🎮", "インターネット/ゲーム" => "🎮", "网络/游戏" => "🎮",
      "학교생활" => "🏫", "School Life" => "🏫", "学校生活" => "🏫",
      "연애/짝사랑" => "💕", "Romance/Crushes" => "💕", "恋愛" => "💕", "恋爱/暗恋" => "💕",
      "취미/덕질" => "⭐", "Hobbies/Fandoms" => "⭐", "趣味/オタ活" => "⭐", "爱好/追星" => "⭐",
      "유행어/말투" => "💬", "Slang/Speech" => "💬", "流行語" => "💬", "流行语" => "💬",
      "SNS/메신저" => "📱", "Social Media" => "📱", "SNS" => "📱", "社交媒体" => "📱"
    }

    items.map do |item|
      category = item[:category] || "기타"
      emoji = category_emojis[category] || "✨"

      {
        emoji: emoji,
        category: category,
        text: item[:text]
      }
    end
  end

  # 등급 뱃지 색상 클래스
  def grade_badge_class(grade)
    case grade&.to_s
    when "sss" then "badge-purple"
    when "s" then "badge-red"
    when "a" then "badge-orange"
    when "b" then "badge-yellow"
    else "badge-gray"
    end
  end
end
