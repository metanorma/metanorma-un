# frozen_string_literal: true

module Metanorma
  module Un::Document
    module Metadata
      # The meeting a UN paper is submitted to (bibdata/ext/session).
      class UnSession < Lutaml::Model::Serializable
        attribute :number, :string
        attribute :date, :string
        attribute :item_number, :string, collection: true
        attribute :item_name, :string, collection: true
        attribute :subitem_name, :string, collection: true
        attribute :collaborator, :string
        attribute :id, :string
        attribute :item_footnote, :string

        xml do
          element "session"
          map_element "number", to: :number
          map_element "date", to: :date
          map_element "item-number", to: :item_number
          map_element "item-name", to: :item_name
          map_element "subitem-name", to: :subitem_name
          map_element "collaborator", to: :collaborator
          map_element "id", to: :id
          map_element "item-footnote", to: :item_footnote
        end
      end
    end
  end
end
