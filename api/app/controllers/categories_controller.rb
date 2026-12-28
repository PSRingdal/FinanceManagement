class CategoriesController < ApplicationController
  def index
    categories = Category.all
    render json: {
      categories: categories.as_json(
        only: [ :id, :name, :category_type ]
      )
    }, status: :ok
  end
end
