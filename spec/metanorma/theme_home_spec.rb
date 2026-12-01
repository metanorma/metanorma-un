# frozen_string_literal: true

require "bundler/setup"
require "metanorma/document"
require "metanorma-un"
require "metanorma/un"

RSpec.describe "Metanorma::UN theme home" do
  let(:themes_dir) do
    File.expand_path("../../lib/metanorma/un/themes", __dir__)
  end
  let(:theme_dir) { File.join(themes_dir, "un") }
  let(:engine_dir) do
    File.join(Metanorma::Html::Theme::THEMES_DIR, "un")
  end

  it "carries the theme.yaml of the theme dir" do
    expect(File.file?(File.join(theme_dir, "theme.yaml"))).to be(true)
  end

  it "loads via the harness's theme-dir override path" do
    theme = Metanorma::Html::Theme.from_theme_dir(theme_dir)
    expect(theme.theme_dir).to eq(theme_dir)
  end

  it "resolves Theme.load(:un) to the gem's registered copy" do
    expect(Metanorma::Html::Theme.load(:un).theme_dir).to eq(theme_dir)
  end

  it "resolves Theme.load(:un) away from the engine's data/themes copy" do
    expect(Metanorma::Html::Theme.load(:un).theme_dir).not_to eq(engine_dir)
  end
end
