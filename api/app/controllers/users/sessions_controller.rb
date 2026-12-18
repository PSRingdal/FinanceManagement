class Users::SessionsController < Devise::SessionsController
  protected

  def respond_with(resource, _opts = {})
    render json: {
      message: "Logged in successfully",
      user: {
        id: resource.id,
        name: resource.name,
        email: resource.email
      }
    }, status: :ok
  end

  def respond_to_on_destroy
    head :no_content
  end
end
