# frozen_string_literal: true

class PredictionJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: 5.seconds, attempts: 3

  def perform(prediction_id)
    prediction = Prediction.find(prediction_id)

    # 이미 처리된 경우 스킵
    return if prediction.completed? || prediction.failed?

    CringePredictor.new(prediction).call

    # Turbo Stream으로 결과 브로드캐스트
    broadcast_result(prediction)
  end

  private

  def broadcast_result(prediction)
    prediction.reload
    Turbo::StreamsChannel.broadcast_replace_to(
      "prediction_#{prediction.id}",
      target: "prediction_result",
      partial: "predictions/result",
      locals: { prediction: prediction }
    )
  end
end
