class Users::RegistrationsController < Devise::RegistrationsController
  protected

  def respond_with(resource, _opts = {})
    if resource.persisted?
      render json: {
        message: "Registered successfully",
        user: {
          id: resource.id,
          name: resource.name,
          email: resource.email
        }
      }, status: :created
    else
      render json: {
        errors: resource.errors.full_messages
      }, status: :unprocessable_entity
    end
  end
end
