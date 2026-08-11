require "rails_helper"

RSpec.describe User, type: :model do
  subject { build(:user) }

  it { is_expected.to validate_presence_of(:clerk_user_id) }
  it { is_expected.to validate_uniqueness_of(:clerk_user_id) }
  it { is_expected.to validate_presence_of(:email) }
end
