module ClerkIdentity
  # Upserts the local User, publishing UserRegistered the first time.
  class RegisterUser
    include Command::Executable

    attribute :clerk_user_id, :string
    attribute :email, :string
    attribute :name, :string

    validates :clerk_user_id, presence: true
    validates :email, presence: true

    def call
      user = User.find_or_initialize_by(clerk_user_id: clerk_user_id)
      new_user = user.new_record?
      user.email = email
      user.name = name if name.present?
      user.save!

      event_store.publish(
        UserRegistered.strict(data: { clerk_user_id: clerk_user_id, email: email })
      ) if new_user

      user
    end
  end
end
