require "metanorma/processor"

module Metanorma
  module UN
    class Processor < Metanorma::Processor
      DOCX_LOCK = Thread::Mutex.new

      def initialize
        @short = :un
        @input_format = :asciidoc
        @asciidoctor_backend = :un
      end

      def output_formats
        super.merge(
          html: "html",
          doc: "docx",
          docx: "docx",
          pdf: "pdf",
        )
      end

      # Both Word formats need the fmt-* renderings in presentation XML.
      def use_presentation_xml(ext)
        return true if %i[doc docx].include?(ext)

        super
      end

      def fonts_manifest
        {
          "Arial" => nil,
          "Arial Black" => nil,
          "Courier New" => nil,
          "Times New Roman" => nil,
          "STIX Two Math" => nil,
          "Source Han Sans" => nil,
          "Source Han Sans Normal" => nil,
        }
      end

      def version
        "Metanorma::UN #{Metanorma::UN::VERSION}"
      end

      def output(isodoc_node, inname, outname, format, options = {})
        options_preprocess(options)
        case format
        when :html
          fonts = { body: options[:bodyfont], header: options[:headerfont],
                    monospace: options[:monospacefont] }.compact
          Metanorma::Core::Isodoc.create(
            :un, presxml: false, html_engine: :document,
                 lang: options[:language] || "en",
                 script: options[:script] || "Latn",
                 fonts: fonts.empty? ? nil : fonts
          ).convert(inname, isodoc_node, nil, outname)
        when :doc, :docx
          # :doc and :docx write the same .docx file
          DOCX_LOCK.synchronize do
            Metanorma::UN::Docx::Converter.new(options)
              .convert(inname, isodoc_node, nil, outname)
          end
        when :pdf
          Metanorma::UN::PdfConvert.new(options).convert(inname, isodoc_node, nil,
                                                      outname)
        when :presentation
          Metanorma::UN::Presentation::XMLConvert.new(options).convert(inname,
                                                                  isodoc_node, nil, outname)
        else
          super
        end
      end
    end
  end
end
