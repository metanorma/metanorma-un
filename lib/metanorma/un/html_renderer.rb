# frozen_string_literal: true

require "metanorma/html"
require "iso-639"
require "rhoella"

module Metanorma
  module Un
    # The UN covers and introduction page of the document HTML engine.
    # The theme names the two templates; the markup lives in templates/.
    class HtmlRenderer < Metanorma::Html::StandardRenderer
      # Doctypes that take the meeting cover even without session metadata.
      PLENARY_DOCTYPES = %w[plenary agenda budgetary].freeze

      # A document in all six of these names none of them on the cover.
      UN_LANGUAGES = %w[Arabic Chinese English French Russian Spanish].freeze

      def template_directories
        [File.expand_path("templates", __dir__), *super]
      end

      # The statement slots render individual children of boilerplate.
      # Keep their headings out of the TOC just as render_boilerplate does.
      def render_front_matter(doc)
        previous = @rendering_boilerplate
        @rendering_boilerplate = true
        super
      ensure
        @rendering_boilerplate = previous
      end

      def front_matter_assigns(doc)
        super.merge("un" => un_assigns(doc.bibdata),
                    "other_boilerplate_html" => other_boilerplate_html(doc))
      end

      private

      # The templates place the four statements themselves; without this
      # any other boilerplate of the document is lost.
      def other_boilerplate_html(doc)
        %i[clause paragraphs quote_blocks].flat_map do |name|
          Array(safe_attr(doc.boilerplate, name)).map do |node|
            render(node, level: 1).to_s
          end
        end.join
      end

      def un_assigns(bibdata)
        return {} unless bibdata

        doctype = un_doctype(bibdata)
        session = bibdata.ext&.session
        {
          "plenary" => PLENARY_DOCTYPES.include?(doctype) || meeting?(session),
          "recommendation" => doctype == "recommendation",
          "doctype" => doctype && i18n_doctype_label(doctype),
        }.merge(cover_details(bibdata), un_stage(bibdata),
                un_languages(bibdata), un_session(session))
      end

      def cover_details(bibdata)
        {
          "year" => cover_date_text(Array(bibdata.copyright).first&.from),
          "tc" => un_committee(bibdata),
          "subtitle" => subtitle(bibdata),
          "distribution" => bibdata.ext&.distribution,
          "revision_date" => bibdata.version&.revision_date,
          "draftinfo" => draftinfo(bibdata),
          "footnotes" => title_footnotes(bibdata),
        }
      end

      def un_committee(bibdata)
        committees = Array(bibdata.ext&.editorialgroup&.committee)
        committees.empty? ? cover_tc_name(bibdata) : committees.join("/")
      end

      def subtitle(bibdata)
        title = bibdata.titles&.find { |t| t._type == "subtitle" }
        title && (title.value || Array(title.content).join)
      end

      # "(draft 3.4, 2000-01-01)", as the legacy recommendation cover had it.
      def draftinfo(bibdata)
        version = bibdata.version
        draft = (version&.draft || version&.content).to_s.strip
        return if draft.empty?

        date = version.revision_date || updated_date(bibdata)
        "(draft #{[draft, date].compact.uniq.join(', ')})"
      end

      def updated_date(bibdata)
        updated = Array(bibdata.date).find { |d| d.type == "updated" }
        cover_date_text(updated&.on)
      end

      def un_doctype(bibdata)
        element = Array(bibdata.ext&.doctype_element).first
        element && Array(element.value).join.strip
      end

      def meeting?(session)
        return false unless session

        session.class.attributes.each_key.any? do |name|
          !Array(session.public_send(name)).join.empty?
        end
      end

      def un_stage(bibdata)
        stage = Array(bibdata.status&.stage).first
        stage = Array(stage&.value).join.strip
        return {} if stage.empty?

        { "stage" => stage.split(/[-\s]+/).map(&:capitalize).join(" ") }
      end

      def un_languages(bibdata)
        submission = language_names(bibdata.ext&.submissionlanguage)
        languages = language_names(Array(bibdata.language).map(&:value))
        languages = [] if languages.sort == UN_LANGUAGES || submission.size == 1
        { "submissionlanguage" => submission.join("/"),
          "doclanguage" => languages.join(", ") }
      end

      # Documents give a code ("fr") or the English name ("French").
      def language_names(codes)
        Array(codes).filter_map do |code|
          code = Array(code).join
          entry = ISO_639.find(code) || ISO_639.find_by_english_name(code)
          name = entry&.english_name || code
          name == "Spanish; Castilian" ? "Spanish" : name
        end
      end

      def un_session(session)
        return {} unless session

        {
          "session_number" => ordinal(session.number),
          "session_date" => session.date,
          "agenda_id" => session.id,
          "collaborator" => session.collaborator,
        }.merge(agenda_items(session))
      end

      def agenda_items(session)
        {
          "item_numbers" => Array(session.item_number),
          "item_names" => Array(session.item_name),
          "subitem_names" => Array(session.subitem_name),
          "item_footnote" => session.item_footnote,
        }
      end

      def ordinal(number)
        return if number.to_s.empty?

        Rhoella.ordinal(number.to_i, locale: "en").capitalize
      end

      # Each title footnote is marked with one more asterisk than the last.
      def title_footnotes(bibdata)
        notes = Array(bibdata.note).select { |n| n.type == "title-footnote" }
        notes.map.with_index(1) do |note, i|
          { "mark" => "*" * i,
            "html" => footnote_html(note) }
        end
      end

      def footnote_html(note)
        paragraphs = Array(note.p)
        return escape_html(Array(note.text).join.strip) if paragraphs.empty?

        paragraphs.map { |p| render_mixed_inline(p) }.join(" ")
      end
    end
  end
end
