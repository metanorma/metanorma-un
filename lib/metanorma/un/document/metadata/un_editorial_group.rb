# frozen_string_literal: true

module Metanorma
  module Un::Document
    module Metadata
      # The committees of a UN paper (bibdata/ext/editorialgroup).
      class UnEditorialGroup < Lutaml::Model::Serializable
        attribute :committee, :string, collection: true

        xml do
          element "editorialgroup"
          map_element "committee", to: :committee
        end
      end
    end
  end
end
