# jsonb columns reject YAML, but facts need symbol keys back out
# (`data.fetch(:event_tid)`) - so it's JSON on the wire, symbolized on read.
module SymbolizedJson
  def self.dump(value)
    JSON.dump(value)
  end

  def self.load(serialized)
    JSON.parse(serialized, symbolize_names: true)
  end
end
