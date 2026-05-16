class WastagesController < ApplicationController

  def index
    @wastages = Wastage.includes(:product, :user)
                       .order(wasted_on: :desc, created_at: :desc)
                       .page(params[:page]).per(25)
    @total_loss_today = Wastage.for_date(Date.current).sum(:total_loss)
  end

  def new
    @wastage  = Wastage.new(wasted_on: Date.today)
    @products = Product.active.by_name
  end

  def create
    @product = Product.find(wastage_params[:product_id])
    begin
      @product.record_wastage!(
        wastage_params[:quantity].to_d,
        user:   current_user,
        reason: wastage_params[:reason],
        date:   wastage_params[:wasted_on].present? ? Date.parse(wastage_params[:wasted_on]) : Date.today
      )
      redirect_to wastages_path, notice: "Wastage recorded for #{@product.name}."
    rescue => e
      @wastage  = Wastage.new(wastage_params)
      @products = Product.active.by_name
      flash.now[:alert] = e.message
      render :new, status: :unprocessable_entity
    end
  end

  private

  def wastage_params
    params.require(:wastage).permit(:product_id, :quantity, :reason, :wasted_on)
  end
end