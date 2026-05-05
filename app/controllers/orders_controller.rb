class OrdersController < ApplicationController
  def index
    @orders = Order.where(user_id: current_user.id).order(created_at: :desc)
  end

  def new
    @order = Order.new
    @order.ordered_lists.build
    @items = Item.all.order(:created_at)
  end

  def create
    Order.transaction do
      # Lock items to prevent race condition
      params[:order][:ordered_lists_attributes].each do |_, list|
        item = Item.lock.find(list[:item_id])

        # Optional safety check (if stock exists in your schema)
        # item.stock -= list[:quantity].to_i
        # item.save!
      end

      @order = Order.new(order_params)
      @order.user_id = current_user.id
      @order.save!
    end

    redirect_to orders_path, notice: "Order created successfully"
  end

  private

  def order_params
    params.require(:order).permit(
      ordered_lists_attributes: [:item_id, :quantity]
    )
  end
end