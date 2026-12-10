class ItemsController < ApplicationController
  before_action :require_login, only: [ :new, :create, :mark_collected ]
  before_action :require_staff, only: [ :new, :create, :mark_collected ]

  def index
    @organizations = Organization.order(:name)
    @categories = Item.where.not(category: [ nil, "" ]).distinct.order(:category).pluck(:category)
    @statuses = Item.where.not(status: [ nil, "" ]).distinct.order(:status).pluck(:status)
    @items = Item.includes(:organization).order(found_on: :desc, created_at: :desc)

    if params[:organization_id].present?
      @items = @items.where(organization_id: params[:organization_id])
    end

    if params[:category].present?
      @items = @items.where(category: params[:category])
    end

    if params[:status].present?
      @items = @items.where(status: params[:status])
    end

    if params[:query].present?
      keyword = "%#{ActiveRecord::Base.sanitize_sql_like(params[:query].to_s.strip)}%"
      @items = @items.where(
        "LOWER(title) LIKE LOWER(?) OR LOWER(description) LIKE LOWER(?) OR LOWER(location_found) LIKE LOWER(?)",
        keyword,
        keyword,
        keyword
      )
    end
  end

  def show
    @item = Item.includes(:organization, claims: :user).find(params[:id])
  end

  def new
    @item = Item.new(
      found_on: Date.current,
      organization_id: current_user.organization_id
    )
    @organizations = Organization.order(:name)
  end

  def create
    @item = Item.new(item_params)
    @item.user = current_user
    @item.status = "available"
    @item.organization_id = current_user.organization_id if current_user.organization_id.present?

    if @item.save
      redirect_to item_path(@item), notice: "Found item logged successfully."
    else
      @organizations = Organization.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def mark_collected
    @item = Item.find(params[:id])

    # Ensure staff belongs to the organization that holds this item
    if current_user.organization_id.present? && current_user.organization_id != @item.organization_id
      redirect_to item_path(@item), alert: "You are not authorized to manage items for #{@item.organization.name}."
      return
    end

    if @item.mark_collected!
      redirect_to item_path(@item), notice: "Item marked as collected and closed."
    else
      redirect_to item_path(@item), alert: "Cannot mark collected without an approved claim."
    end
  end

  private

  def item_params
    params.require(:item).permit(:title, :description, :category, :location_found, :found_on, :organization_id)
  end
end
