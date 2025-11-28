# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# 100개 국가 데이터
COUNTRIES_DATA = [
  # 주요 국가 (Featured)
  { code: "kr", name_ko: "한국", name_en: "South Korea", flag: "🇰🇷", locale: "ko" },
  { code: "us", name_ko: "미국", name_en: "United States", flag: "🇺🇸", locale: "en" },
  { code: "jp", name_ko: "일본", name_en: "Japan", flag: "🇯🇵", locale: "ja" },
  { code: "cn", name_ko: "중국", name_en: "China", flag: "🇨🇳", locale: "zh" },
  { code: "uk", name_ko: "영국", name_en: "United Kingdom", flag: "🇬🇧", locale: "en" },
  { code: "au", name_ko: "호주", name_en: "Australia", flag: "🇦🇺", locale: "en" },

  # 아시아
  { code: "tw", name_ko: "대만", name_en: "Taiwan", flag: "🇹🇼", locale: "zh" },
  { code: "hk", name_ko: "홍콩", name_en: "Hong Kong", flag: "🇭🇰", locale: "zh" },
  { code: "sg", name_ko: "싱가포르", name_en: "Singapore", flag: "🇸🇬", locale: "en" },
  { code: "th", name_ko: "태국", name_en: "Thailand", flag: "🇹🇭", locale: "th" },
  { code: "vn", name_ko: "베트남", name_en: "Vietnam", flag: "🇻🇳", locale: "vi" },
  { code: "ph", name_ko: "필리핀", name_en: "Philippines", flag: "🇵🇭", locale: "en" },
  { code: "my", name_ko: "말레이시아", name_en: "Malaysia", flag: "🇲🇾", locale: "ms" },
  { code: "id", name_ko: "인도네시아", name_en: "Indonesia", flag: "🇮🇩", locale: "id" },
  { code: "in", name_ko: "인도", name_en: "India", flag: "🇮🇳", locale: "hi" },
  { code: "pk", name_ko: "파키스탄", name_en: "Pakistan", flag: "🇵🇰", locale: "ur" },
  { code: "bd", name_ko: "방글라데시", name_en: "Bangladesh", flag: "🇧🇩", locale: "bn" },
  { code: "np", name_ko: "네팔", name_en: "Nepal", flag: "🇳🇵", locale: "ne" },
  { code: "lk", name_ko: "스리랑카", name_en: "Sri Lanka", flag: "🇱🇰", locale: "si" },
  { code: "mm", name_ko: "미얀마", name_en: "Myanmar", flag: "🇲🇲", locale: "my" },
  { code: "kh", name_ko: "캄보디아", name_en: "Cambodia", flag: "🇰🇭", locale: "km" },
  { code: "la", name_ko: "라오스", name_en: "Laos", flag: "🇱🇦", locale: "lo" },
  { code: "mn", name_ko: "몽골", name_en: "Mongolia", flag: "🇲🇳", locale: "mn" },
  { code: "kz", name_ko: "카자흐스탄", name_en: "Kazakhstan", flag: "🇰🇿", locale: "kk" },
  { code: "uz", name_ko: "우즈베키스탄", name_en: "Uzbekistan", flag: "🇺🇿", locale: "uz" },

  # 유럽
  { code: "de", name_ko: "독일", name_en: "Germany", flag: "🇩🇪", locale: "de" },
  { code: "fr", name_ko: "프랑스", name_en: "France", flag: "🇫🇷", locale: "fr" },
  { code: "it", name_ko: "이탈리아", name_en: "Italy", flag: "🇮🇹", locale: "it" },
  { code: "es", name_ko: "스페인", name_en: "Spain", flag: "🇪🇸", locale: "es" },
  { code: "pt", name_ko: "포르투갈", name_en: "Portugal", flag: "🇵🇹", locale: "pt" },
  { code: "nl", name_ko: "네덜란드", name_en: "Netherlands", flag: "🇳🇱", locale: "nl" },
  { code: "be", name_ko: "벨기에", name_en: "Belgium", flag: "🇧🇪", locale: "nl" },
  { code: "ch", name_ko: "스위스", name_en: "Switzerland", flag: "🇨🇭", locale: "de" },
  { code: "at", name_ko: "오스트리아", name_en: "Austria", flag: "🇦🇹", locale: "de" },
  { code: "se", name_ko: "스웨덴", name_en: "Sweden", flag: "🇸🇪", locale: "sv" },
  { code: "no", name_ko: "노르웨이", name_en: "Norway", flag: "🇳🇴", locale: "no" },
  { code: "dk", name_ko: "덴마크", name_en: "Denmark", flag: "🇩🇰", locale: "da" },
  { code: "fi", name_ko: "핀란드", name_en: "Finland", flag: "🇫🇮", locale: "fi" },
  { code: "ie", name_ko: "아일랜드", name_en: "Ireland", flag: "🇮🇪", locale: "en" },
  { code: "pl", name_ko: "폴란드", name_en: "Poland", flag: "🇵🇱", locale: "pl" },
  { code: "cz", name_ko: "체코", name_en: "Czech Republic", flag: "🇨🇿", locale: "cs" },
  { code: "hu", name_ko: "헝가리", name_en: "Hungary", flag: "🇭🇺", locale: "hu" },
  { code: "ro", name_ko: "루마니아", name_en: "Romania", flag: "🇷🇴", locale: "ro" },
  { code: "bg", name_ko: "불가리아", name_en: "Bulgaria", flag: "🇧🇬", locale: "bg" },
  { code: "gr", name_ko: "그리스", name_en: "Greece", flag: "🇬🇷", locale: "el" },
  { code: "hr", name_ko: "크로아티아", name_en: "Croatia", flag: "🇭🇷", locale: "hr" },
  { code: "sk", name_ko: "슬로바키아", name_en: "Slovakia", flag: "🇸🇰", locale: "sk" },
  { code: "si", name_ko: "슬로베니아", name_en: "Slovenia", flag: "🇸🇮", locale: "sl" },
  { code: "rs", name_ko: "세르비아", name_en: "Serbia", flag: "🇷🇸", locale: "sr" },
  { code: "ua", name_ko: "우크라이나", name_en: "Ukraine", flag: "🇺🇦", locale: "uk" },
  { code: "ru", name_ko: "러시아", name_en: "Russia", flag: "🇷🇺", locale: "ru" },
  { code: "tr", name_ko: "터키", name_en: "Turkey", flag: "🇹🇷", locale: "tr" },

  # 북미, 중남미
  { code: "ca", name_ko: "캐나다", name_en: "Canada", flag: "🇨🇦", locale: "en" },
  { code: "mx", name_ko: "멕시코", name_en: "Mexico", flag: "🇲🇽", locale: "es" },
  { code: "br", name_ko: "브라질", name_en: "Brazil", flag: "🇧🇷", locale: "pt" },
  { code: "ar", name_ko: "아르헨티나", name_en: "Argentina", flag: "🇦🇷", locale: "es" },
  { code: "cl", name_ko: "칠레", name_en: "Chile", flag: "🇨🇱", locale: "es" },
  { code: "co", name_ko: "콜롬비아", name_en: "Colombia", flag: "🇨🇴", locale: "es" },
  { code: "pe", name_ko: "페루", name_en: "Peru", flag: "🇵🇪", locale: "es" },
  { code: "ve", name_ko: "베네수엘라", name_en: "Venezuela", flag: "🇻🇪", locale: "es" },
  { code: "ec", name_ko: "에콰도르", name_en: "Ecuador", flag: "🇪🇨", locale: "es" },
  { code: "bo", name_ko: "볼리비아", name_en: "Bolivia", flag: "🇧🇴", locale: "es" },
  { code: "py", name_ko: "파라과이", name_en: "Paraguay", flag: "🇵🇾", locale: "es" },
  { code: "uy", name_ko: "우루과이", name_en: "Uruguay", flag: "🇺🇾", locale: "es" },
  { code: "cr", name_ko: "코스타리카", name_en: "Costa Rica", flag: "🇨🇷", locale: "es" },
  { code: "pa", name_ko: "파나마", name_en: "Panama", flag: "🇵🇦", locale: "es" },
  { code: "cu", name_ko: "쿠바", name_en: "Cuba", flag: "🇨🇺", locale: "es" },
  { code: "do", name_ko: "도미니카 공화국", name_en: "Dominican Republic", flag: "🇩🇴", locale: "es" },
  { code: "pr", name_ko: "푸에르토리코", name_en: "Puerto Rico", flag: "🇵🇷", locale: "es" },
  { code: "jm", name_ko: "자메이카", name_en: "Jamaica", flag: "🇯🇲", locale: "en" },

  # 오세아니아
  { code: "nz", name_ko: "뉴질랜드", name_en: "New Zealand", flag: "🇳🇿", locale: "en" },
  { code: "fj", name_ko: "피지", name_en: "Fiji", flag: "🇫🇯", locale: "en" },
  { code: "pg", name_ko: "파푸아뉴기니", name_en: "Papua New Guinea", flag: "🇵🇬", locale: "en" },
  { code: "gu", name_ko: "괌", name_en: "Guam", flag: "🇬🇺", locale: "en" },

  # 중동
  { code: "ae", name_ko: "아랍에미리트", name_en: "United Arab Emirates", flag: "🇦🇪", locale: "ar" },
  { code: "sa", name_ko: "사우디아라비아", name_en: "Saudi Arabia", flag: "🇸🇦", locale: "ar" },
  { code: "il", name_ko: "이스라엘", name_en: "Israel", flag: "🇮🇱", locale: "he" },
  { code: "eg", name_ko: "이집트", name_en: "Egypt", flag: "🇪🇬", locale: "ar" },
  { code: "ir", name_ko: "이란", name_en: "Iran", flag: "🇮🇷", locale: "fa" },
  { code: "iq", name_ko: "이라크", name_en: "Iraq", flag: "🇮🇶", locale: "ar" },
  { code: "jo", name_ko: "요르단", name_en: "Jordan", flag: "🇯🇴", locale: "ar" },
  { code: "lb", name_ko: "레바논", name_en: "Lebanon", flag: "🇱🇧", locale: "ar" },
  { code: "kw", name_ko: "쿠웨이트", name_en: "Kuwait", flag: "🇰🇼", locale: "ar" },
  { code: "qa", name_ko: "카타르", name_en: "Qatar", flag: "🇶🇦", locale: "ar" },
  { code: "om", name_ko: "오만", name_en: "Oman", flag: "🇴🇲", locale: "ar" },
  { code: "bh", name_ko: "바레인", name_en: "Bahrain", flag: "🇧🇭", locale: "ar" },

  # 아프리카
  { code: "za", name_ko: "남아프리카공화국", name_en: "South Africa", flag: "🇿🇦", locale: "en" },
  { code: "ng", name_ko: "나이지리아", name_en: "Nigeria", flag: "🇳🇬", locale: "en" },
  { code: "ke", name_ko: "케냐", name_en: "Kenya", flag: "🇰🇪", locale: "sw" },
  { code: "gh", name_ko: "가나", name_en: "Ghana", flag: "🇬🇭", locale: "en" },
  { code: "et", name_ko: "에티오피아", name_en: "Ethiopia", flag: "🇪🇹", locale: "am" },
  { code: "tz", name_ko: "탄자니아", name_en: "Tanzania", flag: "🇹🇿", locale: "sw" },
  { code: "ma", name_ko: "모로코", name_en: "Morocco", flag: "🇲🇦", locale: "ar" },
  { code: "dz", name_ko: "알제리", name_en: "Algeria", flag: "🇩🇿", locale: "ar" },
  { code: "tn", name_ko: "튀니지", name_en: "Tunisia", flag: "🇹🇳", locale: "ar" },
  { code: "ly", name_ko: "리비아", name_en: "Libya", flag: "🇱🇾", locale: "ar" },
  { code: "sn", name_ko: "세네갈", name_en: "Senegal", flag: "🇸🇳", locale: "fr" },
  { code: "ci", name_ko: "코트디부아르", name_en: "Ivory Coast", flag: "🇨🇮", locale: "fr" },
  { code: "cm", name_ko: "카메룬", name_en: "Cameroon", flag: "🇨🇲", locale: "fr" },
  { code: "ug", name_ko: "우간다", name_en: "Uganda", flag: "🇺🇬", locale: "en" },
  { code: "rw", name_ko: "르완다", name_en: "Rwanda", flag: "🇷🇼", locale: "rw" },
].freeze

puts "Creating countries..."
COUNTRIES_DATA.each do |country_data|
  Country.find_or_create_by!(code: country_data[:code]) do |country|
    country.name_ko = country_data[:name_ko]
    country.name_en = country_data[:name_en]
    country.flag = country_data[:flag]
    country.locale = country_data[:locale]
  end
end
puts "Created #{Country.count} countries."
