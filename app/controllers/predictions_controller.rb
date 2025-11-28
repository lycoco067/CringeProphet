# frozen_string_literal: true

class PredictionsController < ApplicationController
  before_action :set_prediction, only: %i[show]

  # GET /predict
  def new
    @prediction = Prediction.new
  end

  # POST /predict
  def create
    @prediction = Prediction.new(prediction_params)
    @prediction.status = :pending

    if @prediction.save
      # Background Job으로 GPT 분석 실행
      PredictionJob.perform_later(@prediction.id)
      redirect_to prediction_path(@prediction)
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /result/:id
  def show
    respond_to do |format|
      format.html
      format.turbo_stream if @prediction.analyzing?
    end
  end

  private

  def set_prediction
    @prediction = Prediction.find(params[:id])
  end

  def prediction_params
    params.require(:prediction).permit(:image, :age, :country, :photo_year)
  end
end
