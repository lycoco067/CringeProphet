# frozen_string_literal: true

class CountriesController < ApplicationController
  # GET /countries/search?q=한국
  def search
    query = params[:q].to_s.strip

    countries = if query.present?
                  Country.search(query).limit(10)
                else
                  Country.featured
                end

    render json: countries.map(&:to_autocomplete)
  end
end
