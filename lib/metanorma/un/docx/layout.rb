# frozen_string_literal: true

require_relative "styles"

module Metanorma
  module UN
    module Docx
      class Layout
        # unece.scss WordSection1/2/3, in twips.
        PAGE_WIDTH = 11_906
        BODY_LEFT = 1701
        RIGHT = 1077
        TEXT_WIDTH = PAGE_WIDTH - BODY_LEFT - RIGHT

        def initialize(metadata, options)
          @session = metadata[:session_id]
          @header = @session || metadata[:formatted_docnumber]
          @options = options
        end

        def configure(doc, mapping)
          Styles.new(@options).apply(doc.model.styles_configuration, mapping)
          numbering = doc.model.numbering_configuration
          mapping.numbering[:dash_list] = numbering.default_bullet_num_id
          mapping.numbering[:decimal_list] = numbering.default_decimal_num_id
        end

        def box_summary(paragraphs)
          paragraphs.each_with_index do |paragraph, i|
            sides = { left: "000000", right: "000000" }
            sides[:top] = "000000" if i.zero?
            sides[:bottom] = "000000" if i == paragraphs.size - 1
            Uniword::Builder::ParagraphBuilder.new(paragraph).borders(**sides)
          end
        end

        def cover_break(doc)
          doc.section_break { |s| page(s, RIGHT) }
        end

        def front_break(doc)
          doc.section_break do |section|
            page(section, BODY_LEFT)
            page_numbering(section, fmt: "lowerRoman")
            headers(section)
          end
        end

        def body(doc)
          doc.section do |section|
            page(section, BODY_LEFT)
            page_numbering(section, fmt: "decimal", start: 1)
            headers(section)
            %w[default even].each do |type|
              section.footer(type: type) { |footer| footer << page_field }
            end
          end
        end

        private

        # The builder's page_numbering(format:) writes w:format, which Word
        # ignores; the OOXML attribute is w:fmt.
        def page_numbering(section, **attributes)
          section.model.page_numbering =
            Uniword::Wordprocessingml::PageNumbering.new(**attributes)
        end

        def page(section, left)
          section.page_size(width: PAGE_WIDTH, height: 16_838)
          section.margins(left: left, right: RIGHT, top: 794, bottom: 567,
                          header: 709, footer: 284)
        end

        def headers(section)
          %w[default even].each do |type|
            section.header(type: type) do |header|
              header.paragraph(@header.to_s) do |p|
                p.style = "Header"
                p.align = type == "even" ? "left" : "right" if @session
                p.borders(bottom: "000000")
              end
            end
          end
        end

        def page_field
          field = Uniword::Builder.page_number_field
          field.properties = Uniword::Wordprocessingml::ParagraphProperties.new(
            style: Uniword::Properties::StyleReference.new(value: "Footer"),
          )
          field
        end
      end
    end
  end
end
