require "asciidoctor"
require "metanorma-standoc"
require "fileutils"

module Metanorma
  module UN
    class Converter < Standoc::Converter
      XML_ROOT_TAG = "un-standard".freeze
      XML_NAMESPACE = "https://www.metanorma.org/ns/un".freeze

      register_for "un"

      UN_LOG_MESSAGES = {
        UN_1: { category: "Document Attributes",
                error: "%s is not a legal document type: reverting to '%s'",
                severity: 2 },
        UN_2: { category: "Document Attributes",
                error: "%s is not a recognised status", severity: 2 },
      }.freeze
      Ractor.make_shareable(UN_LOG_MESSAGES)

      def log_messages
        super.merge(UN_LOG_MESSAGES)
      end

      def default_publisher
        "United Nations"
      end

      def metadata_committee(node, xml)
        return unless node.attr("committee")

        xml.editorialgroup do |a|
          a.committee node.attr("committee"),
                      **attr_code(type: node.attr("committee-type"))
          i = 2
          while node.attr("committee_#{i}")
            a.committee node.attr("committee_#{i}"),
                        **attr_code(type: node.attr("committee-type_#{i}"))
            i += 1
          end
        end
      end

      def title(node, xml)
        ["en"].each do |lang|
          xml.title type: "main", language: lang, format: "text/plain" do |t|
            t << (Metanorma::Document::Builder::Source::AsciiDoc::Replacements
              .apply(node.attr("title")) || node.title)
          end
          node.attr("subtitle") and
            xml.title type: "subtitle", language: lang,
                      format: "text/plain" do |t|
              t << Metanorma::Document::Builder::Source::AsciiDoc::Replacements
                .apply(node.attr("subtitle"))
            end
        end
      end

      def metadata_id(node, xml)
        dn = node.attr("docnumber")
        if docstatus = node.attr("status")
          abbr = Metanorma::UN::Presentation::Metadata.new("en", "Latn", "", @i18n)
            .stage_abbr(docstatus)
          dn = "#{dn}(#{abbr})" unless abbr.empty?
        end
        id = node.attr("docidentifier") and dn = id
        xml.docidentifier primary: "true" do |i|
          i << dn
        end
      end

      def metadata_distribution(node, xml)
        xml.distribution node.attr("distribution") if node.attr("distribution")
      end

      def metadata_session(node, xml)
        xml.session do |session|
          session.number node.attr("session") if node.attr("session")
          session.date node.attr("session-date") if node.attr("session-date")
          node.attr("item-number")&.split(/, */)&.each do |i|
            session.item_number i
          end
          node.attr("item-name")&.split(/, */)&.each do |i|
            session.item_name i
          end
          node.attr("subitem-name")&.split(/, */)&.each do |i|
            session.subitem_name i
          end
          node.attr("collaborator") and
            session.collaborator node.attr("collaborator")
          session.id node.attr("agenda-id") if node.attr("agenda-id")
          node.attr("item-footnote") and
            session.item_footnote node.attr("item-footnote")
        end
      end

      def metadata_language(node, xml)
        languages = node&.attr("language")&.split(/, */) ||
          %w(ar ru en fr zh es)
        languages.each { |l| xml.language l }
      end

      def metadata_submission_language(node, xml)
        languages = node&.attr("submissionlanguage")&.split(/, */) || []
        languages.each { |l| xml.submissionlanguage l }
      end

      def metadata_ext(node, xml)
        super
        metadata_distribution(node, xml)
        metadata_session(node, xml)
        metadata_submission_language(node, xml)
      end

      def title_validate(_root)
        nil
      end

      def makexml(node)
        @draft = node.attributes.has_key?("draft")
        @no_number_subheadings =
          node.attributes.has_key?("do-not-number-subheadings")
        super
      end

      def init_misc(node)
        super
        @default_doctype = "recommendation"
      end

      def doctype(node)
        d = super
        unless %w{plenary recommendation addendum communication corrigendum
                  reissue agenda budgetary sec-gen-notes expert-report
                  resolution plenary-attachment}.include? d
          @log.add(:UN_1, nil, params: [d, @default_doctype])
          d = @default_doctype
        end
        d
      end

      def outputs(node, ret)
        File.open("#{@filename}.xml", "w:UTF-8") { |f| f.write(ret) }
        presentation_xml_converter(node).convert("#{@filename}.xml")
        html_converter(node).convert("#{@filename}.presentation.xml",
                                     nil, false, "#{@filename}.html")
        doc_converter(node).convert("#{@filename}.presentation.xml",
                                    nil, false, "#{@filename}.docx")
        pdf_converter(node)&.convert("#{@filename}.presentation.xml",
                                     nil, false, "#{@filename}.pdf")
      end

      def validate(doc)
        content_validate(doc)
        schema_validate(formattedstr_strip(doc.dup),
                        File.join(File.dirname(__FILE__), "un.rng"))
      end

      def style(_node, _text)
        nil
      end

      def html_extract_attributes(node)
        super.merge(toc: node.attributes.has_key?("toc"))
      end

      def presentation_xml_converter(node)
        Metanorma::UN::Presentation::XMLConvert
          .new(html_extract_attributes(node)
          .merge(output_formats: ::Metanorma::UN::Processor.new.output_formats))
      end

      # HTML comes from the document-model engine (metanorma-core); the old
      # IsoDoc HTML converter is removed.
      def html_converter(node)
        Metanorma::Core::Isodoc.create(
          :un, presxml: false, html_engine: :document,
               lang: node&.attr("language") || "en",
               script: (node && html_extract_attributes(node)[:script]) ||
                  "Latn",
               fonts: document_fonts(node)
        )
      end

      def doc_converter(node)
        Metanorma::UN::Docx::Converter.new(html_extract_attributes(node))
      end

      def pdf_converter(node)
        return nil if node.attr("no-pdf")

        Metanorma::UN::PdfConvert.new(pdf_extract_attributes(node))
      end

      def sections_cleanup(xmldoc)
        super
        no_number_subheadings(xmldoc) if @no_number_subheadings
        para_to_clause(xmldoc)
      end

      def no_number_subheadings(xmldoc)
        xmldoc.xpath("//sections/clause | " \
                     "//sections/definitions | //annex").each do |s|
          s.xpath(".//clause | .//definitions").each do |c|
            c["unnumbered"] = true
          end
        end
      end

      def para_to_clause(xmldoc)
        %w(plenary agenda budgetary).include?(@doctype) or
          para_to_clause1(xmldoc)
      end

      def para_to_clause1(xmldoc)
        stops = %w(p clause)
        xmldoc.xpath("//clause/p | //annex/p").each do |p|
          cl = Nokogiri::XML::Node.new("clause", xmldoc)
          cl["id"] = p["id"]
          cl["inline-header"] = "true"
          p["id"] = "_#{UUIDTools::UUID.random_create}"
          p.replace(cl)
          p.parent = cl
          while (n = cl.next_element) && !stops.include?(n.name)
            n.parent = cl
          end
        end
      end

      def admonition_attrs(node)
        attr_code(super.merge(unnumbered: node.option?("unnumbered"),
                              subsequence: node.attr("subsequence")))
      end

      PREFACE_CLAUSE_NAMES = %w(donotrecognise-foreword
                                acknowledgements).freeze

      def sectiontype_streamline(ret)
        case ret
        when "foreword", "introduction" then "donotrecognise-foreword"
        else
          super
        end
      end
    end
  end
end
