# frozen_string_literal: true

require "metanorma/standoc"
require "metanorma/iso/document"
# Forward-declare parent namespace so this file is safe to require
# directly (without first requiring metanorma/un.rb).
module Metanorma
  module Un
  end
end

module Metanorma
  module Un
    autoload :HtmlRenderer, "metanorma/un/html_renderer"
  end

  module Un::Document
    autoload :Blocks, "metanorma/un/document/blocks"
    autoload :Metadata, "metanorma/un/document/metadata"
    autoload :Root, "metanorma/un/document/root"
    autoload :Sections, "metanorma/un/document/sections"
    autoload :UnTextElement, "metanorma/un/document/un_text_element"
  end
end

require_relative "registers"

Metanorma::Un::Registers.setup

require "metanorma-core"

# One registration in the metanorma-core flavor table, so the document
# HTML engine can read UN presentation XML (without it the engine has no
# model for :un and refuses the document).
if defined?(Metanorma::Core::Flavors)
  Metanorma::Core::Flavors.register(Metanorma::Core::Flavor.new(
                                      name: :un,
                                      gem: "metanorma-un",
                                      model_root: Metanorma::Un::Document::Root,
                                      pubid_module: nil,
                                      renderers: { html: lambda do |_document, **_options|
                                        Metanorma::Un::HtmlRenderer
                                      end },
                                    ))
end
