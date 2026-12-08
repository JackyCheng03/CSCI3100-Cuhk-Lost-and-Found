class ItemsController < ApplicationController
  def index
    @organizations = Organization.order(:name)
    @items = Item.includes(:organization).order(found_on: :desc, created_at: :desc)

    # Filter by organization / facility
    if params[:organization_id].present?
      @items = @items.where(organization_id: params[:organization_id])
    end

    # Filter by category
    if params[:category].present?
      @items = @items.where(category: params[:category])
    end

    # Filter by status (optional, default to showing non-collected or all)
    if params[:status].present?
      @items = @items.where(status: params[:status])
    end

    # Search keyword in title or description
    if params[:query].present?
      keyword = "%#{params[:query].to_s.strip}%"
      @items = @items.where("title LIKE ? OR description LIKE ?", keyword, keyword)
    end
  end

  def show
    @item = Item.includes(:organization, claims: :user).find(params[:id])
  end
end