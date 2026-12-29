# frozen_string_literal: true

module Metanorma
  module Un::Document
    module Metadata
      class UnBibDataExtensionType < Metanorma::Iso::Document::Metadata::IsoBibDataExtensionType
        attribute :distribution, :string
        attribute :editorialgroup, UnEditorialGroup
        attribute :session, UnSession
        attribute :submissionlanguage, :string, collection: true

        xml do
          map_element "distribution", to: :distribution
          map_element "editorialgroup", to: :editorialgroup
          map_element "session", to: :session
          map_element "submissionlanguage", to: :submissionlanguage
        end
      end
    end
  end
end
