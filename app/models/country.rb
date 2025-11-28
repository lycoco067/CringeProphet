# frozen_string_literal: true

class Country < ApplicationRecord
  validates :code, presence: true, uniqueness: true
  validates :name_ko, presence: true
  validates :name_en, presence: true
  validates :flag, presence: true

  # 검색 스코프 - 한글 또는 영어 이름으로 검색
  scope :search, ->(query) {
    return none if query.blank?

    sanitized = "%#{sanitize_sql_like(query.downcase)}%"
    where("LOWER(name_ko) LIKE ? OR LOWER(name_en) LIKE ? OR LOWER(code) LIKE ?",
          sanitized, sanitized, sanitized)
  }

  # 주요 국가 (UI에 먼저 표시될 국가들)
  FEATURED_CODES = %w[kr us jp cn uk au].freeze

  scope :featured, -> { where(code: FEATURED_CODES).order(Arel.sql("CASE code #{FEATURED_CODES.map.with_index { |c, i| "WHEN '#{c}' THEN #{i}" }.join(' ')} END")) }
  scope :non_featured, -> { where.not(code: FEATURED_CODES).order(:name_ko) }

  # 표시용 이름 (한글 우선)
  def display_name
    name_ko.presence || name_en
  end

  # 검색 결과에 표시할 형식
  def to_autocomplete
    {
      code: code,
      name_ko: name_ko,
      name_en: name_en,
      flag: flag,
      locale: locale,
      display: "#{flag} #{name_ko}"
    }
  end
end
