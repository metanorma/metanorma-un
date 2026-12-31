# frozen_string_literal: true

module Metanorma
  module UN
    module Docx
      # wordstyle.scss, unece.scss and the two word_unece title pages.
      # Font sizes are half-points and paragraph geometry is in twips.
      class Styles
        MAPPING = {
          body_text: "Normal", figure_title: "FigureTitle",
          figure_title_annex: "FigureTitle", table_title: "TableTitle",
          table_title_annex: "TableTitle", biblio_entry: "Biblio",
          biblio_text: "Biblio", admonition: "Admonition",
          admonition_title: "AdmonitionTitle", sourcecode: "Sourcecode"
        }.freeze

        COVER = {
          "CoverCommittee" => { bold: true, align: "center" },
          "CoverTitle" => { size: 48, align: "center", bold: true,
                            before: 2400 },
          "CoverSubtitle" => { size: 32, align: "center" },
          "CoverNumber" => { size: 28, align: "right", bold: true,
                             before: 480 },
          "CoverPublisher" => { align: "center", before: 2000 },
          "Masthead" => { size: 24, after: 120 },
          "Council" => { size: 36, bold: true, left: 1418 },
          "Distribution" => { size: 20, align: "right" },
          "SessionHeading" => { bold: true },
          "CoverText" => {},
          "zzSTDTitle" => { size: 32, bold: true, left: 1418, before: 480,
                            after: 240 },
          "Summary" => { italic: true, before: 240 },
        }.freeze

        BODY = {
          "Normal" => { after: 240 },
          "Note" => { size: 20 },
          "Tablebody" => { size: 20 },
          "Tablefootnote" => { size: 20 },
          "Tableheader" => { size: 20, bold: true },
          "FootnoteText" => { size: 18 },
          "Sourcecode" => { size: 20, font: :monospacefont },
          "Header" => { size: 20, bold: true, align: "center" },
          "Footer" => { size: 20, bold: true, align: "center" },
          "Biblio" => { left: 360, hanging: 360 },
          "Formula" => { align: "center" },
          "Admonition" => { size: 20, after: 120 },
          "FigureGraphic" => { align: "center" },
          "ForewordText" => { after: 240 },
          "zzCopyright" => { after: 240 },
        }.freeze

        def initialize(options)
          @options = options
        end

        def apply(styles, mapping)
          @styles = styles
          # The XML supplies the numbers. UN headings have no Word numPr.
          mapping.auto_numbered_styles.clear
          mapping.paragraph_styles.merge!(MAPPING)
          BODY.merge(COVER).each { |name, config| style(name, config) }
          headings
          lists
        end

        private

        def headings
          [26, 24, 22, 22, 22, 22].each_with_index do |size, level|
            before = level.zero? ? 270 : 60
            style("Heading#{level + 1}", size: size, font: :headerfont,
                                         bold: true, before: before,
                                         after: 240, hanging: 540, level: level)
          end
          titles(%w[ANNEX BiblioTitle ForewordTitle IntroTitle zzContents], 28)
          titles(%w[FigureTitle TableTitle AdmonitionTitle], 22)
        end

        def titles(names, size)
          names.each do |name|
            style(name, size: size, align: "center", bold: true)
          end
        end

        def lists
          prefixes = %w[ListContinue ListNumber]
          (1..4).each do |level|
            prefixes.each do |prefix|
              style("#{prefix}#{level}", left: 360 * level, hanging: 360,
                                         after: 240)
            end
            style("TOC#{level}", left: 360 * (level - 1))
          end
        end

        def style(name, config)
          builder = Uniword::Builder::StyleBuilder.new(name)
          builder.type = "paragraph"
          builder.bold if config[:bold]
          builder.italic if config[:italic]
          model = builder.build
          set_normal(model) if name == "Normal"
          set_font(model, config)
          model.pPr = paragraph(config)
          @styles.add_style(model, allow_overwrite: true)
        end

        def set_normal(model)
          model.basedOn = nil
          model.default = true
        end

        def set_font(model, config)
          font = font_name(config.fetch(:font, :bodyfont))
          run = model.rPr ||= Uniword::Wordprocessingml::RunProperties.new
          run.size = Uniword::Properties::FontSize.new(
            value: config.fetch(:size, 21),
          )
          run.fonts = Uniword::Properties::RunFonts.new(
            ascii: font, h_ansi: font, east_asia: font,
          )
        end

        def font_name(key)
          hans = @options[:script] == "Hans"
          default = hans ? "Source Han Sans" : "Times New Roman"
          default = "Courier New" if key == :monospacefont
          (@options[key] || default).split(",").first.delete('"')
        end

        def paragraph(config)
          para = Uniword::Builder::ParagraphBuilder.new
          para.spacing(before: config.fetch(:before, 0),
                       after: config.fetch(:after, 0))
          para.align = config[:align] if config[:align]
          indentation(para, config)
          outline(para, config[:level]) if config[:level]
          para.build.properties
        end

        def indentation(para, config)
          indent = config.slice(:left, :hanging)
          para.indent(**indent) unless indent.empty?
        end

        def outline(para, level)
          para.outline_level =
            Uniword::Properties::OutlineLevel.new(value: level)
          para.keep_next
        end
      end
    end
  end
end
