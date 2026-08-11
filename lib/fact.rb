# Base class for domain events - subclasses declare SCHEMA and #stream_names.
class Fact < RubyEventStore::Event
  SchemaViolation = Class.new(StandardError)

  def self.strict(data:, metadata: nil)
    schema = const_get(:SCHEMA)

    missing = schema.keys - data.keys
    raise SchemaViolation, "#{name}: missing keys #{missing.inspect}" if missing.any?

    unexpected = data.keys - schema.keys
    raise SchemaViolation, "#{name}: unexpected keys #{unexpected.inspect}" if unexpected.any?

    schema.each do |key, type|
      value = data.fetch(key)
      next if value.is_a?(type)
      raise SchemaViolation, "#{name}: #{key} must be #{type}, got #{value.class}"
    end

    new(data: data, metadata: metadata)
  end

  # First entry is the main stream; the rest are links.
  def stream_names
    raise NotImplementedError, "#{self.class.name} must implement #stream_names"
  end
end
