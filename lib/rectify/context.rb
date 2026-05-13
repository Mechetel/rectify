module Rectify
  class Context
    def initialize(data = {})
      @data = data.transform_keys(&:to_sym)

      @data.each do |key, value|
        define_singleton_method(key) { value }
      end
    end

    def [](key)
      @data[key.to_sym]
    end

    def to_h
      @data.dup
    end
  end
end
