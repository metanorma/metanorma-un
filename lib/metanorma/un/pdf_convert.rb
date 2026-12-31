require_relative "presentation/base_convert"
require "metanorma/output"

module Metanorma
  module UN
    # A {Converter} implementation that generates HTML output, and a document
    # schema encapsulation of the document for validation
    #
    class PdfConvert < ::Metanorma::Output::XslfoConvert
      def presentation_xml_converter
        Presentation::XMLConvert.new(language: @lang, script: @script)
      end

      def initialize(options)
        @libdir = File.expand_path("../../isodoc/un", __dir__)
        super
      end

      def pdf_stylesheet(docxml)
        case @doctype
        when "plenary", "agenda", "budgetary"
          "un.plenary.xsl"
        else
          if docxml.at(ns("//bibdata/ext/session/*"))
            "un.plenary-attachment.xsl"
          else
            "un.recommendation.xsl"
          end
        end
      end
    end
  end
end
