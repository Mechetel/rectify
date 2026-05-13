module Rectify
  class FormAttribute
    attr_reader :definition

    def initialize(definition)
      @definition = definition
    end

    def name
      definition.name
    end

    def value_from(model_value)
      return declared_class.from_model(model_value) if form_object?

      if collection_of_form_objects?
        return model_value.map { |child| element_class.from_model(child) }
      end

      model_value
    end

    private

    def form_object?
      declared_class.respond_to?(:from_model)
    end

    def collection_of_form_objects?
      definition.array? && element_class.respond_to?(:from_model)
    end

    def element_class
      definition.member_type
    end

    def declared_class
      definition.primitive
    end
  end
end
