class ItemsController < ApplicationController
  def index
    @items = Item.includes(:organization).order(created_at: :desc)
  end
end