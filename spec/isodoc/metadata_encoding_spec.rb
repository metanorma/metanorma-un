# frozen_string_literal: true

require "spec_helper"

# The metadata hash is Liquid-facing: every string leaf must stay
# UTF-8-tagged, and the bibdata round-trip must hand back the source's
# own whitespace verbatim. The round-trip lane (isodoc metadata_bibdata
# -> lutaml BibdataConfig -> AdapterElement#to_xml -> moxml) re-serializes
# the parsed bibdata; a serializer that applies its default indent there
# compounds onto the source's whitespace-only text nodes ("<version>\n  "
# round-tripping as "<version>\n    ") and both the content and the
# encoding annotations of the affected values drift.
RSpec.describe "IsoDoc::UN metadata encoding class" do
  let(:csdc) { IsoDoc::UN::WordConvert.new({ toc: true }) }

  let(:input) do
    <<~"INPUT"
      <un-standard xmlns="https://www.metanorma.org/ns/un">
      <bibdata type="standard">
        <title type="main" language="en" format="plain">Main Title</title>
        <title type="subtitle" language="en" format="plain">Subtitle</title>
        <docidentifier>1000A</docidentifier>
        <docnumber>1000</docnumber>
        <contributor>
          <role type="author"/>
          <organization>
            <name>#{Metanorma::UN::ORGANIZATION_NAME_LONG}</name>
            <abbreviation>#{Metanorma::UN::ORGANIZATION_NAME_SHORT}</abbreviation>
          </organization>
        </contributor>
        <version>
        <revision-date>2000-01-01</revision-date>
        <draft>3.4</draft>
        </version>
        <note type="title-footnote"><p>ABC</p></note>
        <language>en</language>
        <language>fr</language>
        <script>Latn</script>
        <status><stage>working-draft</stage></status>
        <ext>
        <doctype>recommendation</doctype>
        <editorialgroup>
          <committee type="A">TC</committee>
        </editorialgroup>
        <security>Client Confidential</security>
        </ext>
      </bibdata>
      <sections/>
      </un-standard>
    INPUT
  end

  let(:session_input) do
    <<~"INPUT"
      <un-standard xmlns="https://www.metanorma.org/ns/un">
      <bibdata type="standard">
        <title type="main" language="en" format="plain">Main Title</title>
        <docidentifier>1000(wd)</docidentifier>
        <language>en</language>
        <script>Latn</script>
        <ext>
        <doctype>plenary</doctype>
        <session>
        <number>3</number>
        <date>2001-01-01</date>
        </session>
        </ext>
      </bibdata>
      <sections/>
      </un-standard>
    INPUT
  end

  def string_leaves(obj, found = [])
    case obj
    when Hash then obj.each { |_, v| string_leaves(v, found) }
    when Array then obj.each { |v| string_leaves(v, found) }
    when String then found << obj
    end
    found
  end

  it "returns session numbers UTF-8-tagged" do
    docxml, = csdc.convert_init(session_input, "test", true)
    csdc.info(docxml, nil)
    number = csdc.instance_variable_get(:@meta).get[:session_number]
    expect(number).to eq("Third")
    expect(number.encoding).to eq(Encoding::UTF_8)
  end

  it "keeps every metadata string leaf UTF-8-tagged" do
    docxml, = csdc.convert_init(input, "test", true)
    leaves = string_leaves(csdc.info(docxml, nil))
    expect(leaves).not_to be_empty
    expect(leaves.map(&:encoding)).to all(eq(Encoding::UTF_8))
  end

  it "round-trips bibdata whitespace verbatim, without compounding" do
    docxml, = csdc.convert_init(input, "test", true)
    version = csdc.info(docxml, nil)[:bibdata][:version]
    # The source <version> block's own text nodes, verbatim: a serializer
    # that applies its default indent on top compounds these to
    # "\n    " and the fixtures drift.
    expect(version).to eq([{ content: "[\"\\n  \", \"\\n  \", \"\\n  \"]" }])
  end
end
