# frozen_string_literal: true

module Metanorma
  module Un::Document
    module Blocks
      # Admonition block of a UN document.
      # Corresponds to un.rng:
      #   AdmonitionType = danger | caution | warning | important |
      #                    "safety precautions"
      #   AdmonitionBody = tname?,
      #     ( paragraph-with-footnote | table | formula | ol | ul | dl |
      #       figure | quote | sourcecode | example | review )+,
      #     note*
      # The UN grammar widens the isodoc admonition body from paragraphs only
      # to most block types, with notes permitted after the body.
      # `uri` keeps the base model's element mapping (the current basicdoc
      # grammar declares it an attribute — a base-level divergence affecting
      # all flavors, left as-is here).
      class UnAdmonitionBlock < Metanorma::Document::Components::MultiParagraph::AdmonitionBlock
        # UN restricts AdmonitionType to five values.
        attribute :type, :string,
                  values: ["danger", "caution", "warning", "important",
                           "safety precautions"]

        attribute :table,
                  Metanorma::Document::Components::Tables::TableBlock,
                  collection: true
        attribute :formula,
                  Metanorma::Document::Components::AncillaryBlocks::FormulaBlock,
                  collection: true
        attribute :ol,
                  Metanorma::Document::Components::Lists::OrderedList,
                  collection: true
        attribute :ul,
                  Metanorma::Document::Components::Lists::UnorderedList,
                  collection: true
        attribute :dl,
                  Metanorma::Document::Components::Lists::DefinitionList,
                  collection: true
        attribute :figure,
                  Metanorma::Document::Components::AncillaryBlocks::FigureBlock,
                  collection: true
        attribute :quote,
                  Metanorma::Document::Components::MultiParagraph::QuoteBlock,
                  collection: true
        attribute :sourcecode,
                  Metanorma::Document::Components::AncillaryBlocks::SourcecodeBlock,
                  collection: true
        attribute :example,
                  Metanorma::Document::Components::AncillaryBlocks::ExampleBlock,
                  collection: true
        attribute :reviews,
                  Metanorma::Document::Components::MultiParagraph::ReviewBlock,
                  collection: true
        attribute :note,
                  Metanorma::Document::Components::Blocks::NoteBlock,
                  collection: true

        xml do
          element "admonition"
          ordered

          map_attribute "id",         to: :id
          map_attribute "type",       to: :type
          map_attribute "class",      to: :block_class
          map_attribute "unnumbered", to: :unnumbered

          map_element "name",         to: :name
          map_element "fmt-name",     to: :fmt_name
          map_element "p",            to: :paragraphs
          map_element "table",        to: :table
          map_element "formula",      to: :formula
          map_element "ol",           to: :ol
          map_element "ul",           to: :ul
          map_element "dl",           to: :dl
          map_element "figure",       to: :figure
          map_element "quote",        to: :quote
          map_element "sourcecode",   to: :sourcecode
          map_element "example",      to: :example
          map_element "review",       to: :reviews
          map_element "note",         to: :note
        end
      end
    end
  end
end
