# frozen_string_literal: true

class Prediction < ApplicationRecord
  has_one_attached :image

  # Rails 8 enum syntax
  enum :status, { pending: 0, processing: 1, completed: 2, failed: 3 }
  enum :grade, { c: 0, b: 1, a: 2, s: 3, sss: 4 }

  # Validations
  validates :age, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 100 }
  validates :country, presence: true
  validates :image, presence: true, on: :create

  # 지원 국가 목록
  COUNTRIES = {
    "kr" => { name: "한국", flag: "🇰🇷", locale: "ko" },
    "us" => { name: "미국", flag: "🇺🇸", locale: "en" },
    "jp" => { name: "일본", flag: "🇯🇵", locale: "ja" },
    "cn" => { name: "중국", flag: "🇨🇳", locale: "zh" },
    "uk" => { name: "영국", flag: "🇬🇧", locale: "en" },
    "au" => { name: "호주", flag: "🇦🇺", locale: "en" },
    "other" => { name: "기타", flag: "🌍", locale: "en" }
  }.freeze

  # 등급 기준
  GRADE_THRESHOLDS = {
    sss: 900..1000,
    s: 800..899,
    a: 700..799,
    b: 600..699,
    c: 0..599
  }.freeze

  # 등급별 색상
  GRADE_COLORS = {
    "sss" => "purple",
    "s" => "red",
    "a" => "orange",
    "b" => "yellow",
    "c" => "gray"
  }.freeze

  # Callbacks
  before_validation :calculate_birth_year, if: -> { age.present? }
  before_save :calculate_grade, if: -> { cringe_score.present? && cringe_score_changed? }

  # 출생년도 계산 (photo_year가 있으면 사용, 없으면 현재년도 기준)
  def calculate_birth_year
    base_year = photo_year.presence || Time.current.year
    self.birth_year = base_year - age
  end

  # 점수에 따른 등급 계산
  def calculate_grade
    GRADE_THRESHOLDS.each do |grade_name, range|
      if range.include?(cringe_score)
        self.grade = grade_name
        break
      end
    end
  end

  # 국가 정보 헬퍼
  def country_info
    COUNTRIES[country] || COUNTRIES["other"]
  end

  def country_name
    country_info[:name]
  end

  def country_flag
    country_info[:flag]
  end

  # 등급 색상
  def grade_color
    GRADE_COLORS[grade] || "gray"
  end

  # 결과 파싱 (JSON으로 저장된 result_text를 Ruby 객체로)
  def parsed_result
    return nil if result_text.blank?
    JSON.parse(result_text, symbolize_names: true)
  rescue JSON::ParserError
    nil
  end

  # 흑역사 목록 (배열로 반환)
  def cringe_items
    parsed_result&.dig(:items) || []
  end

  # AI 총평 (roast_comment)
  def roast_comment
    parsed_result&.dig(:roast_comment)
  end

  # 분석 중인지 확인
  def analyzing?
    pending? || processing?
  end

  # 완료 여부
  def ready?
    completed? && result_text.present?
  end
end
