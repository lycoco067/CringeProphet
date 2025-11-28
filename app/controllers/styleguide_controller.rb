class StyleguideController < ApplicationController
  def index
    # Sample data for components
    @total_count = 1_234_567
    @predictions = [
      { emoji: '🎵', category: '음악', text: '빅뱅 "거짓말" 들으면서 운명이라 생각함' },
      { emoji: '💬', category: 'SNS', text: '버디버디 상메: "...웃는게웃는게 아니야..."' },
      { emoji: '📸', category: '사진', text: '싸이월드 대문사진 셀카 각도 연구 중' },
      { emoji: '✍️', category: '일기', text: '일기장에 "난 왜 이렇게 남들과 다를까" 씀' },
      { emoji: '🎮', category: '게임', text: '메이플 닉네임: xX흑장미기사Xx' }
    ]
  end
end
