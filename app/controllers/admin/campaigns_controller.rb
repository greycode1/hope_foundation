module Admin
  class CampaignsController < BaseController
    before_action :set_campaign, only: [ :show, :edit, :update, :destroy ]

    def index
      @campaigns = Campaign.order(created_at: :desc)
    end

    def show
    end

    def new
      @campaign = Campaign.new(status: :draft)
    end

    def create
      @campaign = Campaign.new(campaign_params)
      if @campaign.save
        redirect_to admin_campaign_path(@campaign), notice: "Campaign created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @campaign.update(campaign_params)
        redirect_to admin_campaign_path(@campaign), notice: "Campaign updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @campaign.destroy!
      redirect_to admin_campaigns_path, notice: "Campaign deleted."
    end

    private

    def set_campaign
      @campaign = Campaign.friendly_find(params[:id])
    end

    def campaign_params
      permitted = params.require(:campaign).permit(
        :title,
        :slug,
        :description,
        :goal_cents,
        :goal_amount,
        :status,
        :ends_at,
        :image
      )

      if permitted[:goal_amount].present?
        permitted[:goal_cents] = (permitted.delete(:goal_amount).to_f * 100).round
      end

      permitted
    end
  end
end
