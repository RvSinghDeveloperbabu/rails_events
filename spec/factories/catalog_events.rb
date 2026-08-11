FactoryBot.define do
  factory :catalog_event, class: "Catalog::Event" do
    sequence(:external_id) { |n| "billetto_#{n}" }
    title { "MyString" }
    description { "MyText" }
    starts_at { 1.week.from_now }
  end
end
