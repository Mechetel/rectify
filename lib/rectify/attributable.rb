module Rectify
  module Attributable
    def self.included(base)
      base.extend(ClassMethods)
    end

    module ClassMethods
      def attribute(name, type = nil, default: nil)
        name = name.to_sym

        rectify_attributes[name] = AttributeDefinition.new(name, type, default)

        attr_writer name

        define_method(name) do
          if instance_variable_defined?(:"@#{name}")
            instance_variable_get(:"@#{name}")
          else
            resolve_default(self.class.rectify_attributes[name].default)
          end
        end
      end

      def rectify_attributes
        @rectify_attributes ||= if superclass.respond_to?(:rectify_attributes)
                                  superclass.rectify_attributes.dup
                                else
                                  {}
                                end
      end

      def attribute_set
        rectify_attributes.values
      end
    end

    def initialize(attrs = {})
      assign_attributes(attrs)
    end

    def attributes
      self.class.rectify_attributes.to_h do |name, _defn|
        [name, public_send(name)]
      end
    end

    private

    def assign_attributes(attrs)
      return if attrs.nil?

      normalized = attrs.transform_keys(&:to_sym)

      self.class.rectify_attributes.each do |name, defn|
        raw = normalized[name]
        next if raw.nil? && !normalized.key?(name)

        coerced = defn.coerce(raw)
        public_send(:"#{name}=", coerced)
      end
    end

    def resolve_default(default)
      default.respond_to?(:call) ? default.call : default
    end
  end

  class AttributeDefinition
    attr_reader :name, :type, :default, :member_type

    def initialize(name, type, default) # rubocop:disable Metrics/MethodLength
      @name = name.to_sym
      @default = default

      if type.is_a?(Array)
        @array = true
        @type = Array
        @member_type = type.first
      elsif type == Array
        @array = true
        @type = Array
        @member_type = nil
      else
        @array = false
        @type = type
        @member_type = nil
      end
    end

    def coerce(value)
      return coerce_array(value) if array?

      coerce_value(value, type)
    end

    def primitive
      array? ? Array : type
    end

    def array?
      @array
    end

    def collection?
      array?
    end

    def declared_class
      primitive
    end

    private

    def coerce_array(value)
      return [] if value.nil?

      items = value.is_a?(Hash) ? value.values : Array(value)

      if @member_type.respond_to?(:new)
        items.map { |item| coerce_value(item, @member_type) }
      else
        items
      end
    end

    def coerce_value(value, target_type) # rubocop:disable Metrics
      return value if target_type.nil? || value.nil?
      return value if target_type != String && value.is_a?(target_type)

      case target_type.to_s
      when 'Integer'  then coerce_integer(value)
      when 'Float'    then coerce_float(value)
      when 'String'   then value.to_s
      when 'Symbol'   then value.to_sym
      else coerce_complex_type(value, target_type)
      end
    end

    def coerce_integer(value)
      return nil if value.is_a?(String) && value.strip.empty?

      Integer(value)
    rescue ArgumentError, TypeError
      nil
    end

    def coerce_float(value)
      return nil if value.is_a?(String) && value.strip.empty?

      Float(value)
    rescue ArgumentError, TypeError
      nil
    end

    def coerce_complex_type(value, target_type)
      if value.is_a?(Hash) && target_type.respond_to?(:new)
        target_type.new(value)
      else
        value
      end
    end
  end
end
