# Resolves a typed id (e.g. "event_01h2...") to the AR model that owns it,
# without every caller needing to know which table/class a prefix maps to.
class ObjectRepository
  UnknownType = Class.new(StandardError)

  class << self
    def register(prefix, klass)
      registry[prefix.to_s] = klass
    end

    def resolve(tid)
      prefix = tid.to_s.split("_").first
      klass = registry[prefix]
      raise UnknownType, "no type registered for prefix #{prefix.inspect}" unless klass

      klass.find_by!(tid: tid)
    end

    private

    def registry
      @registry ||= {}
    end
  end
end
