require "metanorma/un"
require "metanorma/un/presentation"
require "metanorma"

if defined? Metanorma::Registry
  Metanorma::Registry.instance.register(Metanorma::UN::Processor)
end
