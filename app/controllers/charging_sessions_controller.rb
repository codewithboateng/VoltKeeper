class ChargingSessionsController < ResourceController
  def create
    authorize_current! resource_class
    set_page_title "Create #{resource_class.model_name.human.titleize}"

    outcome = ChargingSessionCreator.call(
      resource_params.merge(view_context: view_context)
    )

    @resource_record = outcome.result

    respond_to do |format|
      if outcome.success?
        format.html do
          redirect_to redirect_url_after_submit,
                      notice: "#{resource_class.model_name.human} was successfully created."
        end
        format.any do
          render :show,
                 status: :created,
                 location: redirect_url_after_submit
        end
      else
        format.html { render :new, status: :unprocessable_content }
        format.any do
          @errors = outcome.errors
          render 'errors', status: :unprocessable_content
        end
      end
    end
  end
end
