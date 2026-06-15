class AuthController < ActionController::Base
  skip_before_action :verify_authenticity_token
  protect_from_forgery with: :null_session

  rescue_from ActionController::ParameterMissing do |e|
    render json: { error: "Missing parameter: #{e.param}" }, status: :bad_request
  end

  def login
    email    = params.require(:email).to_s.downcase.strip
    password = params.require(:password).to_s

    user = Spree::User.find_by(email: email)
    if user.nil? || !user.valid_password?(password)
      return render json: { error: "Invalid email or password" }, status: :unauthorized
    end

    if user.spree_api_key.blank?
      user.generate_spree_api_key
      user.save(validate: false)
    end

    render json: user_payload(user), status: :ok
  end

  def register
    permitted = params.require(:user).permit(:email, :password, :password_confirmation, :rfc, :fiscal_regime, :postal_code)

    email    = permitted[:email].to_s.downcase.strip
    password = permitted[:password].to_s
    if email.empty? || password.empty? || password.length < 6
      return render json: { error: "Email and password (>= 6 chars) are required" }, status: :unprocessable_entity
    end
    if Spree::User.where(email: email).exists?
      return render json: { error: "Email already registered" }, status: :conflict
    end

    user = Spree::User.new(
      email: email,
      password: password,
      password_confirmation: permitted[:password_confirmation],
      rfc: permitted[:rfc],
      fiscal_regime: permitted[:fiscal_regime],
      postal_code: permitted[:postal_code],
    )

    user_role = Spree::Role.find_by(name: 'user') || Spree::Role.first
    user.spree_roles << user_role if user_role

    if user.save
      user.generate_spree_api_key if user.spree_api_key.blank?
      user.save(validate: false)
      render json: user_payload(user), status: :created
    else
      render json: { error: user.errors.full_messages.join(', ') }, status: :unprocessable_entity
    end
  end

  def me
    user = current_spree_user
    if user
      render json: user_payload(user), status: :ok
    else
      render json: { error: "Not authenticated" }, status: :unauthorized
    end
  end

  def logout
    render json: { message: "Logged out. Discard the token on the client." }, status: :ok
  end

  private

  def user_payload(user)
    {
      id:        user.id,
      email:     user.email,
      api_key:   user.spree_api_key,
      roles:     user.spree_roles.pluck(:name),
      rfc:       user.rfc,
      fiscal_regime: user.fiscal_regime,
      postal_code:   user.postal_code,
    }
  end

  def current_spree_user
    token = bearer_token || request.headers['X-Spree-Token']
    return nil if token.blank?
    Spree::User.find_by(spree_api_key: token)
  end

  def bearer_token
    header = request.headers['Authorization'].to_s
    header[/\ABearer\s+(.+)\z/i, 1]
  end
end
