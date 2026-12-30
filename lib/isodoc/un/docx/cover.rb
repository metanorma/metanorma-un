# frozen_string_literal: true

require "moxml"

module IsoDoc
  module UN
    module Docx
      # The two word_unece title pages share language and title metadata.
      class Cover
        LOGO_SIZE = 817_245 # 64.35 pt in EMUs

        def initialize(metadata)
          @meta = metadata
        end

        def render(doc, plenary)
          @doc = doc
          plenary ? plenary_cover : recommendation_cover
        end

        def symbol
          paragraph(@meta[:session_id])
        end

        private

        def paragraph(text, style = "CoverText")
          return if text.to_s.strip.empty?

          @doc.paragraph(text) do |para|
            para.style = style
            yield para if block_given?
          end
        end

        def recommendation_cover
          paragraph("UNECE", "CoverCommittee")
          paragraph(@meta[:tc], "CoverCommittee")
          languages
          title("CoverTitle")
          paragraph(plain(@meta[:docsubtitle]), "CoverSubtitle")
          number = "#{@meta[:doctype]} No. #{@meta[:docnumber]}"
          paragraph("#{number}#{@meta[:draftinfo]}", "CoverNumber")
          paragraph("United Nations\nNew York and Geneva, #{@meta[:docyear]}",
                    "CoverPublisher")
        end

        def masthead
          paragraph("United Nations", "Masthead") do |p|
            masthead_tab(p)
            p << Uniword::Builder::RunBuilder.new
              .text(@meta[:session_id_head].to_s).size(24)
            p << @meta[:session_id_tail].to_s
            p.borders(bottom: "000000")
          end
        end

        def masthead_tab(para)
          para << Uniword::Properties::TabStop.new(
            alignment: "right", position: 7938,
          )
          para << Uniword::Wordprocessingml::Run.new(
            tab: Uniword::Wordprocessingml::Tab.new,
          )
        end

        def council
          @doc.floating_image(@meta[:logo], width: LOGO_SIZE, height: LOGO_SIZE,
                                            alt_text: "United Nations")
          paragraph("Economic and Social Council", "Council")
          paragraph("Distr.: #{@meta[:distribution]}", "Distribution")
          paragraph(@meta[:revdate], "Distribution")
          languages
        end

        def committee
          paragraph("Economic Commission for Europe", "SessionHeading") do |p|
            p.borders(top: { style: "single", size: 18 })
          end
          paragraph("UNECE Executive Committee", "SessionHeading")
          paragraph(@meta[:tc], "SessionHeading")
        end

        def plenary_cover
          masthead
          council
          committee
          session
          plenary_title
        end

        def plenary_title
          title("zzSTDTitle")
          paragraph(plain(@meta[:docsubtitle]), "SessionHeading")
          collaborator = @meta[:session_collaborator]
          if collaborator
            paragraph("Developed in Collaboration with #{collaborator}",
                      "SessionHeading")
          end
        end

        def session
          number = @meta[:session_number]
          paragraph("#{number} session", "SessionHeading") if number
          paragraph(@meta[:session_date])
          agenda_items
          paragraph(@meta[:session_itemname].join("\n"), "SessionHeading")
          paragraph(@meta[:session_subitemname].join("\n"), "SessionHeading")
        end

        def agenda_items
          items = @meta[:session_itemnumber]
          if items.any?
            label = items.one? ? "Agenda item" : "Agenda items"
            paragraph("#{label} #{items.join(', ')}")
          end
          paragraph(@meta[:docnumber]) do |p|
            note = @meta[:item_footnote]
            p << @doc.footnote(note) if note
          end
        end

        def title(style)
          paragraph(plain(@meta[:doctitle]), style) do |p|
            Array(@meta[:title_footnote]).each do |fn|
              p << @doc.footnote(plain(fn))
            end
          end
        end

        def languages
          original = @meta[:submissionlanguage]
          languages = @meta[:doclanguage]
          if original
            paragraph("Original: #{original.join('/')}",
                      "Distribution")
          end
          paragraph("#{languages.join(', ')} only", "Distribution") if languages
        end

        def plain(markup)
          Moxml.new.parse_html_fragment(markup.to_s).children.map(&:text).join
        end
      end
    end
  end
end
