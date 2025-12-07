# Patch Plutonium query form to avoid missing `definition` helper when rendering filters.
module Plutonium
  module UI
    module Form
      class Query
        # Provide access to the resource definition for form rendering.
        def definition
          view_context.respond_to?(:current_definition) ? view_context.current_definition : nil
        end

        private

        def render_defined_field(nested, resource_definition, name)
          field_options = resource_definition.defined_fields[name] ? resource_definition.defined_fields[name][:options] : {}

          input_definition = resource_definition.defined_inputs[name] || {}
          input_options = input_definition[:options] || {}

          tag = input_options[:as] || field_options[:as]
          tag_attributes = input_options.except(:wrapper, :as)
          tag_block = input_definition[:block] || ->(f) {
            tag ||= f.inferred_field_component
            f.send(:"#{tag}_tag", **tag_attributes, class: tokens(tag_attributes[:class], "flex-1"))
          }

          field_options = field_options.except(:as)
          nested.field(name, **field_options) do |f|
            f.placeholder(f.label) unless f.placeholder
            render instance_exec(f, &tag_block)
          end
        end
      end
    end
  end
end

# Ensure definition is available on Plutonium::Definition::Base::QueryForm as well.
module Plutonium
  module Definition
    class Base
      class QueryForm
        def definition
          view_context.respond_to?(:current_definition) ? view_context.current_definition : nil
        end
      end
    end
  end
end
