# frozen_string_literal: true

module Metanorma
  module Un::Document
    module Metadata
      autoload :UnBibDataExtensionType,
               "#{__dir__}/metadata/un_bib_data_extension_type"
      autoload :UnBibliographicItem,
               "#{__dir__}/metadata/un_bibliographic_item"
      autoload :UnEditorialGroup,
               "#{__dir__}/metadata/un_editorial_group"
      autoload :UnSession, "#{__dir__}/metadata/un_session"
    end
  end
end
