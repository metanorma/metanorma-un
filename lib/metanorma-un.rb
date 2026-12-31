require "metanorma/un"
require "asciidoctor"
require "metanorma/un/presentation"
require "metanorma"

if defined? Metanorma::Registry
  Metanorma::Registry.instance.register(Metanorma::UN::Processor)
end
