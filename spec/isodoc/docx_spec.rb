# frozen_string_literal: true

require "spec_helper"
require "tmpdir"
require "zip"

RSpec.describe Metanorma::UN::Docx::Converter do
  def render(xml, **options)
    Dir.mktmpdir do |dir|
      input = File.join(dir, "sample.presentation.xml")
      File.write(input, xml)
      described_class.new(options).convert(input)
      Zip::File.open(File.join(dir, "sample.docx")) do |zip|
        yield Nokogiri::XML(zip.read("word/document.xml")), zip
      end
    end
  end

  let(:plenary) do
    <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="un">
        <bibdata type="standard">
          <title type="main" language="en">Example &amp; report</title>
          <docidentifier>GE.123</docidentifier>
          <language>en</language>
          <ext>
            <doctype>plenary</doctype>
            <distribution>General</distribution>
            <session>
              <id>ECE/123</id><number>2</number><item-number>4</item-number>
              <item-footnote>Item note</item-footnote>
            </session>
          </ext>
        </bibdata>
        <preface><abstract><p>Opening summary</p></abstract></preface>
        <sections><clause id="c"><fmt-title>Clause</fmt-title>
          <p>Content</p>
        </clause></sections>
      </metanorma>
    XML
  end

  it "puts the summary and session details on the plenary cover" do
    render(plenary) do |doc, zip|
      expect(doc.xpath("//w:sectPr").size).to eq(2)
      expect(doc.xpath("//w:t").map(&:text)).to include(
        "Second session", "Agenda item 4", "Example & report", "Summary",
        "Opening summary", "Content"
      )
      expect(doc.xpath("//w:drawing").size).to eq(1)
      summary = doc.at_xpath("//w:p[w:r/w:t='Opening summary']")
      expect(summary.at_xpath("w:pPr/w:pBdr/w:bottom")).not_to be_nil
      expect(zip.read("word/footnotes.xml")).to include("Item note")
      expect(zip.read("word/header1.xml")).to include("ECE/123")
      expect(zip.read("word/footer1.xml")).to include("PAGE")
    end
  end

  it "uses the UN recommendation cover, styles, margins and requested TOC" do
    input = <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="un">
        <bibdata type="standard">
          <title type="main" language="en">A recommendation</title>
          <docidentifier>42</docidentifier>
          <language>en</language>
          <ext><doctype>recommendation</doctype></ext>
        </bibdata>
        <sections><clause id="c"><fmt-title>Scope</fmt-title>
          <p>Body text</p>
        </clause></sections>
      </metanorma>
    XML
    render(input, toc: true) do |doc, zip|
      expect(doc.xpath("//w:t").map(&:text)).to include(
        "UNECE", "Recommendation No. 42", "Contents", "Body text"
      )
      expect(doc.xpath("//w:drawing")).to be_empty
      expect(doc.xpath("//w:sectPr/w:pgMar/@w:left").map(&:text))
        .to eq(%w[1077 1701 1701])
      expect(doc.xpath("//w:sectPr/w:pgNumType").map do |node|
        node.attributes.transform_values(&:value)
      end).to eq([{ "fmt" => "lowerRoman" },
                  { "fmt" => "decimal", "start" => "1" }])
      expect(doc.at_xpath("//w:pgSz/@w:w").text).to eq("11906")
      styles = Nokogiri::XML(zip.read("word/styles.xml"))
      normal = styles.at_xpath("//w:style[@w:styleId='Normal']")
      expect(normal.at_xpath("w:rPr/w:sz/@w:val").text).to eq("21")
      expect(normal.at_xpath("w:rPr/w:rFonts/@w:ascii").text)
        .to eq("Times New Roman")
      title = styles.at_xpath("//w:style[@w:styleId='CoverTitle']")
      expect(title.at_xpath("w:rPr/w:sz/@w:val").text).to eq("48")
    end
  end

  it "keeps figures in admonitions and source notes in reading order" do
    blocks = <<~XML
      <admonition type="important"><p>Before</p>
        <figure><pre>Illustration</pre></figure><p>After</p>
      </admonition>
      <figure><fmt-name>Diagram</fmt-name>
        <note type="source"><figure><pre>Source URL</pre>
          <fmt-name>Figure 1-1</fmt-name>
        </figure></note>
      </figure>
    XML
    render(plenary.sub("<p>Content</p>", blocks)) do |doc, _zip|
      expect(doc.xpath("//w:t").map(&:text).join)
        .to include("BeforeIllustrationAfterDiagramSource URLFigure 1-1")
    end
  end
end
