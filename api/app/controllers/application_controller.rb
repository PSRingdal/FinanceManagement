class ApplicationController < ActionController::API
  include ActionController::MimeResponds
  include ActionController::RequestForgeryProtection
  protect_from_forgery with: :exception
  self.allow_forgery_protection = !Rails.env.test?
end
