# frozen_string_literal: true

require "spec_helper"
require "metanorma/html"

RSpec.describe "UN document HTML cover and introduction" do
  def page(ext, languages: %w[en], note: "<p>Invented title note.</p>",
           stage: "working-draft")
    xml = <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="un">
        <bibdata type="standard">
          <title type="main" language="en" format="text/plain">Invented paper</title>
          <title type="subtitle" language="en" format="text/plain">Invented subtitle</title>
          <docidentifier primary="true">ECE/1</docidentifier>
          <note type="title-footnote">#{note}</note>
          #{languages.map { |l| "<language>#{l}</language>" }.join}
          <version><revision-date>2000-01-01</revision-date><draft>3.4</draft></version>
          <status><stage>#{stage}</stage></status>
          <date type="published"><on>2024-03-05</on></date>
          <copyright><from>2018</from></copyright>
          <ext>#{ext}</ext>
        </bibdata>
        <boilerplate>
          #{statement('copyright')}#{statement('license')}
          <legal-statement><clause id="notice"><fmt-title depth="1">Legal note</fmt-title>
            <p>Invented legal text.</p></clause></legal-statement>
          #{statement('feedback')}
          <clause><p>Invented standalone text.</p></clause>
        </boilerplate>
        <sections><clause id="c1" displayorder="1"><fmt-title depth="1">1 Scope</fmt-title></clause></sections>
      </metanorma>
    XML
    root = Metanorma::Core::Flavors.model_root_class_for(:un)
    Nokogiri::HTML(Metanorma::Html::Generator.generate(root.from_xml(xml)))
  end

  it "prints a title footnote written as plain text" do
    doc = page("<doctype>recommendation</doctype>",
               note: "Invented plain note.")

    expect(cover(doc)).to include("* Invented plain note.")
  end

  it "names a withdrawn paper as withdrawn" do
    doc = page("<doctype>recommendation</doctype>", stage: "withdrawn")

    expect(cover(doc)).to include("Withdrawn")
  end

  def statement(name)
    "<#{name}-statement><clause><p>Invented #{name} text.</p>" \
      "</clause></#{name}-statement>"
  end

  def cover(doc)
    doc.at_css(".un-cover").text.gsub(/\s+/, " ")
  end

  it "renders the meeting cover of a plenary paper" do
    doc = page(<<~XML, languages: %w[en fr])
      <doctype>plenary</doctype>
      <session><number>24</number><date>Geneva, 1 May 2018</date>
        <item-number>6</item-number><item-number>7</item-number>
        <item-name>Invented item</item-name><subitem-name>Invented subitem</subitem-name>
        <collaborator>Invented partner</collaborator><id>GE.1</id>
        <item-footnote>Invented item note</item-footnote></session>
      <submissionlanguage>Spanish</submissionlanguage>
      <distribution>General</distribution>
      <editorialgroup><committee>Invented Centre</committee></editorialgroup>
    XML

    expect(cover(doc)).to include(
      "Twenty-fourth session", "Geneva, 1 May 2018", "Agenda items 6, 7",
      "ECE/1[Invented item note]", "Invented item", "Invented subitem",
      "Developed in Collaboration with Invented partner",
      "Invented paper* Invented subtitle",
      "Economic and Social Council", "Economic Commission for Europe",
      "UNECE Executive Committee", "2000-01-01",
      "UNECE Plenary", "Working Draft", "Invented Centre", "Distr.: General",
      "GE.1", "Invented standalone text.", "Original: Spanish",
      "© 2018 United Nations.",
      "Invented license text.", "Invented feedback text.",
      "* Invented title note."
    )
    expect(doc.at_css(".un-cover .item-name").text).to eq("Invented item")
    expect(cover(doc)).not_to include(" only", "(draft")
    expect(cover(doc)).to include("Invented legal text.",
                                  "Invented copyright text.",
                                  "Published: 2024-03-05")
  end

  it "accepts the session date and agenda ID from the UN schema" do
    doc = page(<<~XML)
      <doctype>agenda</doctype>
      <session><session-date>2018-05-01</session-date>
        <agenda-id>ECE/TRADE/1</agenda-id></session>
    XML

    expect(cover(doc)).to include("2018-05-01", "ECE/TRADE/1")
  end

  it "renders the recommendation cover and its legal introduction" do
    doc = page("<doctype>recommendation</doctype><session></session>",
               languages: %w[en fr], stage: "published")

    expect(cover(doc)).to include(
      "UN/CEFACT Recommendation ECE/1 (draft 3.4, 2000-01-01)",
      "UNECE 2018", "English, French only",
      "Invented paper* Invented subtitle", "Invented license text.",
      "Published: 2024-03-05"
    )
    expect(doc.at_css(".un-cover .coverpage-maturity").text).to eq("Published")
    expect(cover(doc)).not_to include("session")
    intro = doc.at_css(".un-intro").text
    expect(intro).to include("Invented legal text.", "Invented copyright text.")
    expect(intro).to include("Legal note")
    expect(doc.at_css(".toc-nav").text).not_to include("Legal note")
    expect(doc.text.scan("Invented legal text.").size).to eq(1)
    expect(doc.text.scan("Invented license text.").size).to eq(1)
  end
end
