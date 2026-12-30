# frozen_string_literal: true

require "moxml"
require "isodoc/iso/docx"
require_relative "../init"
require_relative "cover"
require_relative "layout"

module IsoDoc
  module UN
    module Docx
      # The UN cover or copyright page already owns the abstract. Dispatch
      # complete clauses so their headings and bookmarks survive the walk.
      class PrefaceRenderer < IsoDoc::Iso::Docx::PrefaceRenderer
        def render(preface, doc)
          clauses = Array(preface.clause).reject { |c| toc_clause?(c) }
          intro = preface.introduction
          render_forewords(Array(preface.foreword), doc, intro || clauses.any?)
          render_intro(intro, doc) if intro
          clauses.each { |clause| @walker.dispatch(clause, doc) }
        end

        private

        def render_forewords(forewords, doc, break_after)
          return if forewords.empty?

          @context.with_foreword do
            forewords.each { |f| render_titled_section(f, doc, :foreword) }
            doc.page_break if break_after
          end
        end

        def render_intro(intro, doc)
          @context.with_introduction do
            render_titled_section(intro, doc, :introduction)
          end
        end
      end

      class ClauseRenderer < IsoDoc::Iso::Docx::Renderers::ClauseRenderer
        TITLE_ELEMENTS = %w[title fmt-title fmt-xref-label variant-title].freeze

        # UN annexes use the body heading styles. The ISO template's
        # separate annex styles (a2 through a6) are absent from UN documents.
        def title_style_for(section)
          return super unless @context.in_annex

          @resolver.mapping.heading_style([@context.section_depth, 6].min)
        end

        private

        # AdmonitionBlock inherits ParagraphBlock. A number-only title
        # before a box must stay a heading outside the box.
        def untitled?(section)
          return super unless section_title(section)

          first = Array(section.element_order).find do |el|
            el.element? && !TITLE_ELEMENTS.include?(el.name)
          end
          first&.name != "admonition" && super
        end
      end

      # The compiler can schedule :doc and :docx on separate threads.
      # Share locks across adapters without retaining every output path.
      module OutputLock
        LOCKS = Array.new(64) { Mutex.new }.freeze

        def self.synchronize(path, &block)
          LOCKS[path.hash % LOCKS.size].synchronize(&block)
        end
      end

      # Use ISO's model, walker and block renderers, without its DIS template,
      # cover, colophon fields or custom XML parts.
      class Adapter < IsoDoc::Iso::Docx::Adapter
        def initialize(options = {})
          super()
          @options = options
        end

        def convert(input, output)
          path = File.expand_path(output.to_s.sub(/(?:\.docx?)?\z/i, ".docx"))
          OutputLock.synchronize(path) { render_document(input, path) }
        end

        private

        def render_document(input, output)
          xml = read_xml(input)
          prepare_layout(xml, output)
          model = parse_xml(expand_figures(xml))
          doc = Uniword::Builder::DocumentBuilder.new
          @layout.configure(doc, @style_mapping)
          reset_state(doc)
          visit_root(model, doc)
          apply_core_properties(model, doc)
          save_document(doc.model, output)
        end

        def register_section_renderers(registry)
          super
          registry.register(Metanorma::Iso::Document::Sections::IsoClauseSection,
                            new_renderer(ClauseRenderer))
        end

        def read_xml(input)
          xml = input.to_s
          return xml if xml.lstrip.start_with?("<")

          File.read(xml, encoding: "UTF-8")
        end

        def prepare_layout(xml, output)
          # IsoDoc fills missing options with its own default fonts.
          host = XrefHost.new(@options.dup)
          source, = host.convert_init(xml, output.to_s, true)
          metadata = host.info(source, nil)
          @plenary = host.plenary?(source)
          @layout = Layout.new(metadata, @options)
          @cover = Cover.new(metadata)
        end

        # UN permits figures inside admonitions and source notes. The ISO
        # renderers only read paragraphs there. Expose the nested blocks to
        # the clause walker, keeping the paragraphs after each image in order.
        def expand_figures(xml)
          document = Moxml.new.parse(xml, strict: false)
          document.xpath("//*[local-name()='figure']/*[local-name()='note']" \
                         "/*[local-name()='figure']")
            .reverse_each do |figure|
              figure.parent.parent.add_next_sibling(figure)
            end
          document
            .xpath("//*[local-name()='admonition']/*[local-name()='figure']")
            .reverse_each do |figure|
              expand_admonition(figure)
            end
          document.to_xml
        end

        def expand_admonition(figure)
          box = figure.parent
          figure.xpath("following-sibling::*").reverse_each do |element|
            element["class"] ||= "admonition" if element.name == "p"
            box.add_next_sibling(element)
          end
          box.add_next_sibling(figure)
        end

        def visit_root(model, doc)
          @context.text_width = Layout::TEXT_WIDTH
          comments = model.annotation_container
          @comment_renderer.render(comments, doc) if comments
          render_cover(model.preface, doc)
          front_matter(model, doc) if front_matter?(model.preface)
          render_body(model, doc)
          @layout.body(doc)
        end

        def render_cover(preface, doc)
          @cover.render(doc, @plenary)
          summary(preface.abstract, doc) if @plenary && preface&.abstract
          @cover.symbol if @plenary
          @layout.cover_break(doc)
        end

        def render_body(model, doc)
          visit_sections(model.sections, doc) if model.sections
          model.annex&.each { |annex| dispatch(annex, doc) }
          visit_bibliography(model.bibliography, doc) if model.bibliography
          render_back_matter(model, doc)
        end

        def render_back_matter(model, doc)
          @colophon_renderer.render(model.colophon, doc) if model.colophon
          @indexsect_renderer.render(model.indexsect, doc) if model.indexsect
        end

        def summary(abstract, doc)
          start = doc.model.body.paragraphs.length
          doc.paragraph("Summary") { |p| p.style = "Summary" }
          walk_mixed_content(abstract, doc)
          @layout.box_summary(doc.model.body.paragraphs.drop(start))
        end

        def toc?(preface)
          @options.fetch(:toc) do
            preface&.clause&.any? { |c| c.type == "toc" }
          end
        end

        def front_matter?(preface)
          !@plenary || toc?(preface) || preface_content?(preface)
        end

        def preface_content?(preface)
          return false unless preface

          Array(preface.foreword).any? || preface.introduction ||
            Array(preface.clause).any? { |clause| clause.type != "toc" }
        end

        def front_matter(model, doc)
          preface = model.preface
          unless @plenary
            @boilerplate_renderer.render_copyright(model.boilerplate, doc)
            dispatch(preface.abstract, doc) if preface&.abstract
          end
          @toc_builder.render(model, doc) if toc?(preface)
          new_renderer(PrefaceRenderer).render(preface, doc) if preface
          @layout.front_break(doc)
        end
      end
    end
  end
end
