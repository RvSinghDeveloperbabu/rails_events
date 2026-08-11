require "rails_helper"

RSpec.describe Fact do
  let(:test_fact_class) do
    Class.new(Fact) do
      const_set(:SCHEMA, { tid: String, count: Integer }.freeze)

      def stream_names
        [ "Test$#{data.fetch(:tid)}" ]
      end
    end
  end

  it "builds an event when the data matches the schema" do
    fact = test_fact_class.strict(data: { tid: "abc", count: 1 })
    expect(fact.data).to eq(tid: "abc", count: 1)
  end

  it "rejects missing keys" do
    expect { test_fact_class.strict(data: { tid: "abc" }) }
      .to raise_error(Fact::SchemaViolation, /missing keys/)
  end

  it "rejects unexpected keys" do
    expect { test_fact_class.strict(data: { tid: "abc", count: 1, extra: true }) }
      .to raise_error(Fact::SchemaViolation, /unexpected keys/)
  end

  it "rejects a value of the wrong type" do
    expect { test_fact_class.strict(data: { tid: "abc", count: "one" }) }
      .to raise_error(Fact::SchemaViolation, /must be Integer/)
  end
end
