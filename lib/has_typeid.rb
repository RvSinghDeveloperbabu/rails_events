# Assigns a TypeID to `tid` on create, e.g. "event_01h2xcejqtf2nbrexx3vqjhp41".
module HasTypeid
  extend ActiveSupport::Concern

  class_methods do
    def has_typeid(prefix)
      # before_create, not before_validation: validate_uniqueness_of builds its
      # comparison record with save(validate: false), which skips the latter.
      before_create :assign_typeid

      define_method(:assign_typeid) do
        self.tid ||= TypeID.new(prefix.to_s).to_s
      end
      private :assign_typeid
    end
  end
end
