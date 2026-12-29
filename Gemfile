Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}" }

gemspec

eval_gemfile("Gemfile.devel") rescue nil

# Metanorma::Docx is not in a metanorma release yet (metanorma/metanorma#1930)
gem "metanorma", github: "metanorma/metanorma", branch: "main"
gem "kaleidl", "~> 0.1"
gem "rubocop-performance"
gem "rubocop-rake"
gem "rubocop-rspec"
gem "sassc-embedded", "~> 1.80"
