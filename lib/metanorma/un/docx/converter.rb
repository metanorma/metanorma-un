# frozen_string_literal: true

module Metanorma
  module UN
    module Docx
      class Converter
        def initialize(options = {})
          @options = options
        end

        def convert(input, xml = nil, _debug = nil, output = nil)
          # Loading the ISO models at boot changes Relaton bibdata parsing.
          require_relative "adapter"
          path = output || input.sub(/(?:\.presentation)?\.xml\z/i, "")
          Adapter.new(@options).convert(xml || input, path)
        end
      end
    end
  end
end
