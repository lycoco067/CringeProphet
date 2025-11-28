# frozen_string_literal: true

class HomeController < ApplicationController
  def index
    # 최근 예측 결과 (Social Proof용)
    @recent_predictions = Prediction.completed
                                    .where.not(cringe_score: nil)
                                    .order(created_at: :desc)
                                    .limit(5)
  end
end
