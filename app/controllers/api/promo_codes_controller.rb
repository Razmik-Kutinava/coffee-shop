class Api::PromoCodesController < Api::BaseController
  def apply
    code = (params[:code] || params.dig(:promo_code)).to_s.upcase.strip
    order_total = params[:order_total].to_f

    promo = PromoCode.available.find_by(code: code)
    unless promo&.can_be_used?
      return render json: { valid: false, error: "Промокод недействителен" }, status: :unprocessable_entity
    end

    if params[:phone].present?
      normalized = params[:phone].to_s.gsub(/\s/, "")
      user = User.find_by(phone: normalized)
      if user && PromoCodeUsage.exists?(user_id: user.id, promo_code_id: promo.id)
        return render json: { error: "Промокод уже использован" }, status: :unprocessable_entity
      end
    end

    discount = promo.calculate_discount(order_total).to_f
    final_total = [ order_total - discount, 0 ].max

    render json: { valid: true, discount: discount, final_total: final_total }
  end
end
