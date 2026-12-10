# frozen_string_literal: true

require "bundler/setup"
require "metanorma-un"
require "metanorma/html"
require "nokogiri"

# The document HTML engine reads UN presentation XML through the model
# this gem registers with metanorma-core. Without it the engine had no
# model for :un and refused every UN document.
RSpec.describe "UN document HTML" do
  def page
    xml = <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="un">
        <bibdata type="standard"><title language="en" format="text/plain">Invented paper</title></bibdata>
        <preface>
          <abstract id="abs" displayorder="1"><fmt-title depth="1">Summary</fmt-title>
            <p id="abs-p">An invented summary of the paper.</p></abstract>
          <foreword id="fwd" displayorder="2"><fmt-title depth="1">Foreword</fmt-title>
            <p id="fwd-p">An invented foreword.</p></foreword>
        </preface>
        <sections>
          <clause id="c1" displayorder="3"><fmt-title depth="1">1 Scope</fmt-title>
            <admonition id="adm" type="important">
              <p id="adm-p">Read the table.</p>
              <table id="adm-table"><tbody><tr><td>invented cell</td></tr></tbody></table>
            </admonition>
          </clause>
        </sections>
      </metanorma>
    XML
    root = Metanorma::Core::Flavors.model_root_class_for(:un)
    Nokogiri::HTML(Metanorma::Html::Generator.generate(root.from_xml(xml)))
  end

  it "registers the UN model with metanorma-core" do
    expect(Metanorma::Core::Flavors.model_root_class_for(:un))
      .to eq(Metanorma::Un::Document::Root)
  end

  it "renders the abstract and foreword of the preface" do
    text = page.text
    expect(text).to include("An invented summary of the paper.")
    expect(text).to include("An invented foreword.")
  end

  it "renders a table held in an admonition" do
    expect(page.at_css("#adm table td").text.strip).to eq("invented cell")
  end
end
