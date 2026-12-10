require "metanorma/un/processor"
require "metanorma/un/document"
require "metanorma/un/input"
require "metanorma/un/version"
require "metanorma/un/converter"

module Metanorma
  module UN
    autoload :Cleanup, "metanorma/un/cleanup"
    autoload :Validate, "metanorma/un/validate"

    ORGANIZATION_NAME_SHORT = "UN".freeze
    ORGANIZATION_NAME_LONG = "United Nations".freeze

    # The UN flavor owns its presentation theme: register it so
    # metanorma-document resolves Theme.load(:un) to this gem's copy
    # (metanorma-document#219: the engine carries no brand themes).
    # Lazy: the theme system exists only on the metanorma-document
    # line; skip silently on resolutions without it.
    begin
      require "metanorma/html"
      Metanorma::Html::Theme.register_themes_dir(
        File.expand_path("un/themes", __dir__),
      )
    rescue LoadError
      # metanorma-document unavailable; registry styling inert
    end
  end
end
