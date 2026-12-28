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

  def respond_to_on_destroy(non_navigational_status: :no_content)
    head non_navigational_status
  end
end
