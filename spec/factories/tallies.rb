FactoryBot.define do
  factory :tally, class: "EventVoteTally::Tally" do
    sequence(:event_tid) { |n| "event_#{n}" }
    upvotes { 0 }
    downvotes { 0 }
  end
end
