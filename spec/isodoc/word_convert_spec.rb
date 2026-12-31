require "spec_helper"
require_relative "../support/docx_helper"

logoloc = File.expand_path(File.join(File.dirname(__FILE__), "..", "..", "lib",
                                     "isodoc", "un", "html"))

RSpec.describe Metanorma::UN do
  include DocxHelper

  it "processes default metadata, recommendation" do
    csdc = Metanorma::UN::Presentation::XMLConvert.new(toc: true)
    input = <<~"INPUT"
      <un-standard xmlns="https://www.metanorma.org/ns/un">
      <bibdata type="standard">
        <title type="main" language="en" format="plain">Main Title</title>
        <title type="subtitle" language="en" format="plain">Subtitle</title>
        <docidentifier>1000</docidentifier>
        <contributor>
          <role type="author"/>
          <organization>
          <name>#{Metanorma::UN::ORGANIZATION_NAME_LONG}</name>
            <abbreviation>#{Metanorma::UN::ORGANIZATION_NAME_SHORT}</abbreviation>
          </organization>
        </contributor>
        <contributor>
          <role type="publisher"/>
          <organization>
          <name>#{Metanorma::UN::ORGANIZATION_NAME_LONG}</name>
            <abbreviation>#{Metanorma::UN::ORGANIZATION_NAME_SHORT}</abbreviation>
          </organization>
        </contributor>
        <edition>2</edition>
        <version>
        <revision-date>2000-01-01</revision-date>
        <draft>3.4</draft>
      </version>
        <language>en</language>
        <language>fr</language>
        <script>Latn</script>
        <status><stage>working-draft</stage></status>
        <copyright>
          <from>2001</from>
          <owner>
            <organization>
            <name>#{Metanorma::UN::ORGANIZATION_NAME_LONG}</name>
            <abbreviation>#{Metanorma::UN::ORGANIZATION_NAME_SHORT}</abbreviation>
            </organization>
          </owner>
        </copyright>
        <ext><doctype>recommendation</doctype>
        <editorialgroup>
          <committee type="A">TC</committee>
        </editorialgroup>
        <security>Client Confidential</security>
        <submissionlanguage>de</submissionlanguage>
        <submissionlanguage>jp</submissionlanguage>
        </ext>
      </bibdata>
      <sections/>
      </un-standard>
    INPUT

    output = <<~"OUTPUT"
{accesseddate: "XXX", adapteddate: "XXX", agency: "UN", announceddate: "XXX", bibdata: {id: "1000", schema_version: "v1.5.6", type: "standard", title: [{language: "en", content: "Main Title", type: "main", format: "plain"}, {language: "en", content: "Subtitle", type: "subtitle", format: "plain"}], docidentifier: [{content: "1000"}], contributor: [{role: [{type: "author"}], organization: {name: [{content: "United Nations"}], abbreviation: {content: "UN"}}}, {role: [{type: "publisher"}], organization: {name: [{content: "United Nations"}], abbreviation: {content: "UN"}}}], edition: {content: "2"}, version: [{revision_date: "2000-01-01", draft: "3.4"}], language: ["en", "fr"], script: ["Latn"], status: {stage: {content: "working-draft"}}, copyright: [{from: "2001", owner: [{organization: {name: [{content: "United Nations"}], abbreviation: {content: "UN"}}}]}], ext: {doctype: {content: "recommendation"}, editorialgroup: {committee: {type: "A", content: "TC"}}, security: {content: "Client Confidential"}, submissionlanguage: [{content: "de"}, {content: "jp"}]}}, circulateddate: "XXX", confirmeddate: "XXX", copieddate: "XXX", correcteddate: "XXX", createddate: "XXX", docnumber: "1000", docsubtitle: "Subtitle", doctitle: "Main Title", doctype: "Recommendation", doctype_display: "Recommendation", docyear: "2001", draft: "3.4", draftinfo: " (draft 3.4, 2000-01-01)", edition: "2", formatted_docnumber: "UN/CEFACT Recommendation 1000", implementeddate: "XXX", issueddate: "XXX", lang: "en", logo: "#{File.join(logoloc, 'logo.jpg')}", obsoleteddate: "XXX", publisheddate: "XXX", publisher: "United Nations", receiveddate: "XXX", revdate: "2000-01-01", revdate_monthyear: "January 2000", script: "Latn", stable_untildate: "XXX", stage: "Working Draft", stage_display: "Working Draft", submissionlanguage: ["German"], tc: "TC", toc: true, transmitteddate: "XXX", unchangeddate: "XXX", unpublished: false, updateddate: "XXX", vote_endeddate: "XXX", vote_starteddate: "XXX"}
    OUTPUT

    docxml, _filename, _dir = csdc.convert_init(input, "test", true)
    expect(htmlencode(metadata_str(csdc.info(docxml, nil)))
      .gsub(", :", ",\n:"))
      .to eq output.strip
  end

  it "processes default metadata, plenary" do
    csdc = Metanorma::UN::Presentation::XMLConvert.new(toc: true)
    input = <<~"INPUT"
      <un-standard xmlns="https://www.metanorma.org/ns/un">
      <bibdata type="standard">
        <title type="main" language="en" format="plain">Main Title</title>
        <title type="subtitle" language="en" format="plain">Subtitle</title>
        <docidentifier>1000(wd)</docidentifier>
        <contributor>
          <role type="author"/>
          <organization>
          <name>#{Metanorma::UN::ORGANIZATION_NAME_LONG}</name>
            <abbreviation>#{Metanorma::UN::ORGANIZATION_NAME_SHORT}</abbreviation>
          </organization>
        </contributor>
        <contributor>
          <role type="publisher"/>
          <organization>
          <name>#{Metanorma::UN::ORGANIZATION_NAME_LONG}</name>
            <abbreviation>#{Metanorma::UN::ORGANIZATION_NAME_SHORT}</abbreviation>
          </organization>
        </contributor>
        <language>en</language>
        <language>fr</language>
        <script>Latn</script>
        <status><stage>working-draft</stage></status>
        <copyright>
          <from>2001</from>
          <owner>
            <organization>
            <name>#{Metanorma::UN::ORGANIZATION_NAME_LONG}</name>
            <abbreviation>#{Metanorma::UN::ORGANIZATION_NAME_SHORT}</abbreviation>
            </organization>
          </owner>
        </copyright>
        <ext>
        <doctype>plenary</doctype>
        <editorialgroup>
          <committee type="A">TC</committee>
        </editorialgroup>
        <security>Client Confidential</security>
        <session>
        <number>3</number>
        <date>2001-01-01</date>
        <agenda_item>5</agenda_item>
        <collaborator>WHO</collaborator>
        <id>ECE/WHO-UNECE-01</id>
        <distribution>public</distribution>
        </session>
        </ext>
      </bibdata>
      <sections/>
      </un-standard>
    INPUT

    output = <<~"OUTPUT"
{accesseddate: "XXX", adapteddate: "XXX", agency: "UN", announceddate: "XXX", bibdata: {id: "1000wd", schema_version: "v1.5.6", type: "standard", title: [{language: "en", content: "Main Title", type: "main", format: "plain"}, {language: "en", content: "Subtitle", type: "subtitle", format: "plain"}], docidentifier: [{content: "1000(wd)"}], contributor: [{role: [{type: "author"}], organization: {name: [{content: "United Nations"}], abbreviation: {content: "UN"}}}, {role: [{type: "publisher"}], organization: {name: [{content: "United Nations"}], abbreviation: {content: "UN"}}}], language: ["en", "fr"], script: ["Latn"], status: {stage: {content: "working-draft"}}, copyright: [{from: "2001", owner: [{organization: {name: [{content: "United Nations"}], abbreviation: {content: "UN"}}}]}], ext: {doctype: {content: "plenary"}, editorialgroup: {committee: {type: "A", content: "TC"}}, security: {content: "Client Confidential"}, session: {number: {content: "3"}, date: {content: "2001-01-01"}, agenda_item: {content: "5"}, collaborator: {content: "WHO"}, id: {content: "ECE/WHO-UNECE-01"}, distribution: {content: "public"}}}}, circulateddate: "XXX", confirmeddate: "XXX", copieddate: "XXX", correcteddate: "XXX", createddate: "XXX", doclanguage: ["English", "French"], docnumber: "1000(wd)", docsubtitle: "Subtitle", doctitle: "Main Title", doctype: "Plenary", doctype_display: "Plenary", docyear: "2001", formatted_docnumber: "1000(wd)", implementeddate: "XXX", issueddate: "XXX", lang: "en", logo: "#{File.join(logoloc, 'logo.jpg')}", obsoleteddate: "XXX", publisheddate: "XXX", publisher: "United Nations", receiveddate: "XXX", script: "Latn", session_collaborator: "WHO", session_date: "2001-01-01", session_id: "ECE/WHO-UNECE-01", session_id_head: "ECE", session_id_tail: "/WHO-UNECE-01", session_number: "Third", stable_untildate: "XXX", stage: "Working Draft", stage_display: "Working Draft", tc: "TC", toc: true, transmitteddate: "XXX", unchangeddate: "XXX", unpublished: false, updateddate: "XXX", vote_endeddate: "XXX", vote_starteddate: "XXX"}
    OUTPUT

    docxml, _filename, _dir = csdc.convert_init(input, "test", true)
    expect(htmlencode(metadata_str(csdc.info(docxml, nil)))
      .gsub(", :", ",\n:"))
      .to eq output.strip
  end

  it "processes inline section headers" do
    input = <<~INPUT
      <un-standard xmlns="http://riboseinc.com/isoxml">
      <sections>
       <clause id="M" inline-header="false" obligation="normative" displayorder="1">
         <title>I.<tab/>Clause 4</title><clause id="N" inline-header="false" obligation="normative">
         <title>A.<tab/>Introduction</title>
       </clause>
       <clause id="O" inline-header="true" obligation="normative">
         <title>B.<tab/>Clause 4.2</title>
       </clause></clause>

       </sections>
      </un-standard>
    INPUT
    doc = word_document(input)
    expect(word_paragraphs(doc, "Heading1")).to eq(["I.Clause 4"])
    expect(word_paragraphs(doc, "Heading2"))
      .to eq(["A.Introduction", "B.Clause 4.2"])
    expect(doc.xpath("//w:bookmarkStart/@w:name").map(&:text))
      .to include("M", "N", "O")
  end

  it "uses Word heading levels for numbered subclauses inside an annex" do
    input = <<~XML
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="presentation" flavor="un">
        <sections/>
        <annex id="a"><fmt-title>Annex I</fmt-title>
          <clause id="a1">
            <fmt-title depth="2"><span class="fmt-caption-label">1.</span><tab/>Indicators</fmt-title>
            <clause id="a11">
              <fmt-title depth="3"><span class="fmt-caption-label">1.1.</span><tab/>Connectivity</fmt-title>
              <p>Body text</p>
            </clause>
          </clause>
        </annex>
      </metanorma>
    XML
    doc = word_document(input)
    expect(word_paragraphs(doc, "ANNEX")).to eq(["Annex I"])
    expect(word_paragraphs(doc, "Heading2")).to eq(["1.Indicators"])
    expect(word_paragraphs(doc, "Heading3")).to eq(["1.1.Connectivity"])
  end

  it "uses plenary title page in DOCX for plenaries" do
    input = <<~INPUT
      <un-standard xmlns="https://www.metanorma.org/ns/un">
      <bibdata type="standard">
        <title language="en" format="plain">Main Title</title>
        <ext><doctype>plenary</doctype></ext>
        </bibdata>
        <sections/>
        </un-standard>
    INPUT
    presxml = Metanorma::UN::Presentation::XMLConvert.new(toc: true)
      .convert("test", input, true)
    doc = word_document(presxml, toc: true)
    expect(word_paragraphs(doc, "Masthead")).to eq(["United Nations"])
    expect(word_paragraphs(doc, "zzContents")).to eq(["Contents"])
  end

  it "removes the intro page in DOCX for plenaries with no ToC" do
    input = <<~INPUT
      <un-standard xmlns="https://www.metanorma.org/ns/un">
      <bibdata type="standard">
        <title language="en" format="plain">Main Title</title>
        <ext><doctype>plenary</doctype></ext>
        </bibdata>
        <sections/>
        </un-standard>
    INPUT
    doc = word_document(input, toc: false)
    expect(word_paragraphs(doc, "Masthead")).to eq(["United Nations"])
    expect(word_paragraphs(doc, "zzContents")).to be_empty
    expect(word_sections(doc).size).to eq(2)
  end

  it "populates abstract box if there is an abstract" do
    input = <<~INPUT
      <un-standard xmlns="https://www.metanorma.org/ns/un">
      <bibdata type="standard">
        <title language="en" format="plain">Main Title</title>
        <ext><doctype>plenary</doctype></ext>
        </bibdata>
        <preface><abstract displayorder="1"><title>Abstract</title><p>123</p></abstract></preface>
        <sections/>
        </un-standard>
    INPUT
    doc = word_document(input, toc: false)
    expect(word_paragraphs(doc, "Summary")).to eq(["Summary"])
    expect(word_sections(doc).first).to include("123")
    expect(doc.at_xpath("//w:p[w:r/w:t='123']/w:pPr/w:pBdr")).not_to be_nil
  end

  it "does not populate abstract box if there is no abstract" do
    input = <<~INPUT
      <un-standard xmlns="https://www.metanorma.org/ns/un">
      <bibdata type="standard">
        <title language="en" format="plain">Main Title</title>
        <ext><doctype>plenary</doctype></ext>
        </bibdata>
        <sections/>
        </un-standard>
    INPUT
    doc = word_document(input, toc: false)
    expect(word_paragraphs(doc, "Summary")).to be_empty
    expect(doc.xpath("//w:pPr/w:pBdr[w:bottom and w:left]")).to be_empty
  end

  it "does not use the plenary title page in DOCX for recommendations" do
    input = <<~INPUT
      <un-standard xmlns="https://www.metanorma.org/ns/un">
      <bibdata type="standard">
        <title language="en" format="plain">Main Title</title>
        <ext><doctype>recommendation</doctype></ext>
        </bibdata>
        <sections/>
        </un-standard>
    INPUT
    doc = word_document(input, toc: true)
    expect(word_paragraphs(doc, "CoverCommittee")).to eq(["UNECE"])
    expect(word_paragraphs(doc, "Summary")).to be_empty
    expect(doc.xpath("//w:drawing")).to be_empty
  end

  it "processes plenary preface" do
    input = <<~INPUT
      <un-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata type="standard">
      <ext><doctype>plenary</doctype></ext>
      </bibdata>
        <preface>
        <foreword obligation="informative" displayorder="1">
           <title>Foreword</title>
           <p id="A">This is a preamble</p>
         </foreword>
          <introduction id="B" obligation="informative" displayorder="2"><title>Introduction</title><clause id="C" inline-header="false" obligation="informative">
           <title>Introduction Subsection</title>
         </clause>
         </introduction>
         <abstract obligation="informative" displayorder="3">
         <p id="AA">This is an abstract</p>
         </abstract>
         <clause id="H" obligation="normative" displayorder="4"><title>Terms, Definitions, Symbols and Abbreviated Terms</title><terms id="I" obligation="normative">
           <title>Normal Terms</title>
           <term id="J">
           <preferred>Term2</preferred>
         </term>
         </terms>
         <definitions id="K">
           <dl>
           <dt>Symbol</dt>
           <dd>Definition</dd>
           </dl>
         </definitions>
         </clause>
          </preface><sections/>
      </un-standard>
    INPUT
    doc = word_document(input)
    cover, front, body = word_sections(doc)
    expect(doc.xpath("//w:drawing").size).to eq(1)
    expect(cover).to include("This is an abstract")
    expect(front).not_to include("This is an abstract")
    expect_preface(doc, front)
    expect(body).to be_empty
  end

  it "omits empty front matter when the TOC is disabled" do
    input = <<~INPUT
      <un-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata type="standard">
      <ext><doctype>plenary</doctype></ext>
      </bibdata>
        <preface>
          </preface><sections/>
          </un-standard>
    INPUT
    presxml = Metanorma::UN::Presentation::XMLConvert.new(toc: true)
      .convert("test", input, true)
    doc = word_document(presxml, toc: false)
    expect(word_sections(doc).size).to eq(2)
    expect(word_paragraphs(doc, "zzContents")).to be_empty
  end

  it "keeps front matter for a TOC without a preface" do
    input = <<~INPUT
      <un-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata type="standard">
      <ext><doctype>recommendation</doctype></ext>
      </bibdata>
      <metanorma-extension><presentation-metadata><name>TOC Heading Levels</name><value>2</value></presentation-metadata><presentation-metadata><name>HTML TOC Heading Levels</name><value>2</value></presentation-metadata><presentation-metadata><name>DOC TOC Heading Levels</name><value>2</value></presentation-metadata><presentation-metadata><name>PDF TOC Heading Levels</name><value>2</value></presentation-metadata></metanorma-extension>
          <sections><clause id="A"><title depth="1">A</title></clause></sections>
          </un-standard>
    INPUT
    presxml = Metanorma::UN::Presentation::XMLConvert.new(toc: true)
      .convert("test", input, true)
    doc = word_document(presxml, toc: true)
    expect(word_sections(doc).size).to eq(3)
    expect(word_sections(doc)[1]).to include("Contents")
    expect(word_paragraphs(doc, "zzContents")).to eq(["Contents"])
  end

  it "processes recommendation preface" do
    input = <<~"INPUT"
      <un-standard xmlns="http://riboseinc.com/isoxml">
      <bibdata type="standard">
      <ext><doctype>recommendation</doctype></ext>
      </bibdata>
      #{boilerplate(Nokogiri::XML("#{BLANK_HDR}</un-standard>"))}
        <preface>
        <foreword obligation="informative" displayorder="1">
           <title>Foreword</title>
           <p id="A">This is a preamble</p>
         </foreword>
          <introduction id="B" obligation="informative" displayorder="1">
           <title>Introduction</title><clause id="C" inline-header="false" obligation="informative">
           <title>Introduction Subsection</title>
         </clause>
         </introduction>
         <abstract obligation="informative" displayorder="3">
         <title>Summary</title>
         <p id="AA">This is an abstract</p>
         </abstract>
         <clause id="H" obligation="normative" displayorder="4"><title>Terms, Definitions, Symbols and Abbreviated Terms</title><terms id="I" obligation="normative">
           <title>Normal Terms</title>
           <term id="J">
           <preferred>Term2</preferred>
         </term>
         </terms>
         <definitions id="K">
           <dl>
           <dt>Symbol</dt>
           <dd>Definition</dd>
           </dl>
         </definitions>
         </clause>
          </preface><sections/>
          </un-standard>
    INPUT
    doc = word_document(input)
    cover, front, body = word_sections(doc)
    expect(cover).not_to include("This is an abstract")
    expect(front).to include("This is an abstract", "ECE/TRADE/437",
                             "Copyright © United Nations #{Date.today.year}",
                             "All rights reserved worldwide",
                             "The designations employed and the presentation")
    expect_preface(doc, front)
    expect(body).to be_empty
  end

  def expect_abstract_and_heading(doc)
    expect(word_paragraphs(doc).count("This is an abstract")).to eq(1)
    headings = doc.xpath("//w:p[w:bookmarkStart[@w:name='H']]")
    expect(headings.map { |p| p.xpath(".//w:t").text })
      .to eq(["Terms, Definitions, Symbols and Abbreviated Terms"])
  end

  def expect_preface(doc, front)
    expect_abstract_and_heading(doc)
    expect(front).to include("Foreword", "This is a preamble",
                             "Introduction", "Introduction Subsection",
                             "Terms, Definitions, Symbols and Abbreviated Terms",
                             "Normal Terms", "Term2", "Symbol", "Definition")
    expect(doc.xpath("//w:bookmarkStart/@w:name").map(&:text))
      .to include("A", "B", "C", "H", "I", "K")
    expect_preface_structure(doc)
  end

  def expect_preface_structure(doc)
    expect(word_paragraphs(doc, "ForewordTitle")).to eq(["Foreword"])
    expect(word_paragraphs(doc, "IntroTitle")).to eq(["Introduction"])
    expect(word_paragraphs(doc, "Tablebody")).to eq(%w[Symbol Definition])
  end
end
