require "spec_helper"
require "fileutils"

RSpec.describe Metanorma::UN do
  it "processes a blank document" do
    input = <<~"INPUT"
      #{ASCIIDOC_BLANK_HDR}
    INPUT

    output = Xml::C14n.format(<<~"OUTPUT")
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <status>
         <stage>published</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <metanorma-extension>
      <semantic-metadata>
         <stage-published>true</stage-published>
      </semantic-metadata>
      <presentation-metadata>
         <toc-heading-levels>2</toc-heading-levels>
         <html-toc-heading-levels>2</html-toc-heading-levels>
         <doc-toc-heading-levels>2</doc-toc-heading-levels>
         <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
      </presentation-metadata>
   </metanorma-extension>
   <boilerplate>
      <copyright-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_" anchor="boilerplate-ECEhdr">ECE/TRADE/437</p>
            <p id="_">
               Copyright © United Nations #{Date.today.year}
               <br/>
               All rights reserved worldwide
               <br/>
               United Nations publication issued by the Economic Commission for Europe
            </p>
         </clause>
      </copyright-statement>
      <license-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_">None of the materials provided on this web site may be used, reproduced or transmitted, in whole or in part, in any form or by any means, electronic or mechanical, including photocopying, recording or the use of any information storage and retrieval system, except as provided for in the Terms and Conditions of Use of United Nations Web Sites, without permission in writing from the publisher.</p>
            <p id="_">News-related material can be used as long as the appropriate credit is given and the United Nations is advised.</p>
            <p id="_">
               To request such permission or for further enquires, please visit:
               <link target="https://shop.un.org/rights-permissions">United Nations Publications: Rights and Permissions.</link>
            </p>
         </clause>
      </license-statement>
      <legal-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Note</title>
               <p id="_">The designations employed and the presentation of the material in this publication do not imply the expression of any opinion whatsoever on the part of the Secretariat of the United Nations concerning the legal status of any country, territory, city or area, or of its authorities, or concerning the delimitation of its frontiers or boundaries.</p>
            </clause>
         </clause>
      </legal-statement>
      <feedback-statement>
         <p id="_" anchor="boilerplate-feedback-name">UN Economic Commission for Europe: Information Service</p>
         <p id="_" anchor="boilerplate-feedback-address">
            Palais des Nations
            <br/>
            CH-1211 Geneva 10
            <br/>
            Switzerland
            <br/>
            <br/>
            <link target="tel:+41(0)229171234">+41 (0) 22 917 12 34 (switchboard)</link>
            <br/>
         </p>
         <p id="_">
            <link target="mailto:unece_info@un.org">
               unece_info@un.org
               <br/>
               <link target="link:++https://www.unece.org/">www.unece.org/</link>
               ++[]
            </link>
         </p>
      </feedback-statement>
   </boilerplate>
   <sections> </sections>
</metanorma>
    OUTPUT

    expect(Xml::C14n.format(strip_guid(Asciidoctor.convert(input, *OPTIONS))))
      .to be_xml_equivalent_to output
  end

  it "converts a blank document" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :novalid:

      = Clause
    INPUT

    output = Xml::C14n.format(<<~"OUTPUT")
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <status>
         <stage>published</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <metanorma-extension>
      <semantic-metadata>
         <stage-published>true</stage-published>
      </semantic-metadata>
      <presentation-metadata>
         <toc-heading-levels>2</toc-heading-levels>
         <html-toc-heading-levels>2</html-toc-heading-levels>
         <doc-toc-heading-levels>2</doc-toc-heading-levels>
         <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
      </presentation-metadata>
   </metanorma-extension>
   <boilerplate>
      <copyright-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_" anchor="boilerplate-ECEhdr">ECE/TRADE/437</p>
            <p id="_">
               Copyright © United Nations #{Date.today.year}
               <br/>
               All rights reserved worldwide
               <br/>
               United Nations publication issued by the Economic Commission for Europe
            </p>
         </clause>
      </copyright-statement>
      <license-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_">None of the materials provided on this web site may be used, reproduced or transmitted, in whole or in part, in any form or by any means, electronic or mechanical, including photocopying, recording or the use of any information storage and retrieval system, except as provided for in the Terms and Conditions of Use of United Nations Web Sites, without permission in writing from the publisher.</p>
            <p id="_">News-related material can be used as long as the appropriate credit is given and the United Nations is advised.</p>
            <p id="_">
               To request such permission or for further enquires, please visit:
               <link target="https://shop.un.org/rights-permissions">United Nations Publications: Rights and Permissions.</link>
            </p>
         </clause>
      </license-statement>
      <legal-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Note</title>
               <p id="_">The designations employed and the presentation of the material in this publication do not imply the expression of any opinion whatsoever on the part of the Secretariat of the United Nations concerning the legal status of any country, territory, city or area, or of its authorities, or concerning the delimitation of its frontiers or boundaries.</p>
            </clause>
         </clause>
      </legal-statement>
      <feedback-statement>
         <p id="_" anchor="boilerplate-feedback-name">UN Economic Commission for Europe: Information Service</p>
         <p id="_" anchor="boilerplate-feedback-address">
            Palais des Nations
            <br/>
            CH-1211 Geneva 10
            <br/>
            Switzerland
            <br/>
            <br/>
            <link target="tel:+41(0)229171234">+41 (0) 22 917 12 34 (switchboard)</link>
            <br/>
         </p>
         <p id="_">
            <link target="mailto:unece_info@un.org">
               unece_info@un.org
               <br/>
               <link target="link:++https://www.unece.org/">www.unece.org/</link>
               ++[]
            </link>
         </p>
      </feedback-statement>
   </boilerplate>
   <sections>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Clause</title>
      </clause>
   </sections>
</metanorma>
    OUTPUT

    FileUtils.rm_f "test.html"
    FileUtils.rm_f "test.doc"
    FileUtils.rm_f "test.pdf"
    expect(Xml::C14n.format(strip_guid(Asciidoctor.convert(input, *OPTIONS))))
      .to be_xml_equivalent_to output
    expect(File.exist?("test.html")).to be true
    expect(File.exist?("test.doc")).to be true
    expect(File.exist?("test.pdf")).to be true
  end

  it "processes default metadata" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :docnumber: 1000
      :doctype: standard
      :edition: 2
      :revdate: 2000-01-01
      :draft: 3.4
      :committee: TC
      :committee-number: 1
      :committee-type: A
      :committee_2: TC1
      :committee-number_2: 1
      :committee-type_2: B
      :subcommittee: SC
      :subcommittee-number: 2
      :subcommittee-type: B
      :workgroup: WG
      :workgroup-number: 3
      :workgroup-type: C
      :secretariat: SECRETARIAT
      :copyright-year: 2001
      :status: working-draft
      :iteration: 3
      :language: en
      :title: Main Title
      :subtitle: Subtitle
      :session: Session
      :session-date: 2000-01-01
      :item-footnote: A/123
      :item-number: 123, 456
      :item-name: ABC, DEF
      :subitem-name: EGH, IJK
      :collaborator: WHO
      :agenda-id: WHO 1
      :distribution: public
    INPUT
    output = Xml::C14n.format(<<~"OUTPUT")
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Main Title</title>
      <title type="subtitle" language="en" format="text/plain">Subtitle</title>
      <docidentifier primary="true">1000(wd)</docidentifier>
      <docnumber>1000</docnumber>
      <date type="updated">
         <on>2000-01-01</on>
      </date>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <edition>2</edition>
      <version>3.4</version>
      <language>en</language>
      <script>Latn</script>
      <status>
         <stage>working-draft</stage>
         <iteration>3</iteration>
      </status>
      <copyright>
         <from>2001</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <distribution>public</distribution>
         <session>
            <number>Session</number>
            <date>2000-01-01</date>
            <item-number>123</item-number>
            <item-number>456</item-number>
            <item-name>ABC</item-name>
            <item-name>DEF</item-name>
            <subitem-name>EGH</subitem-name>
            <subitem-name>IJK</subitem-name>
            <collaborator>WHO</collaborator>
            <id>WHO 1</id>
            <item-footnote>A/123</item-footnote>
         </session>
      </ext>
   </bibdata>
   <boilerplate>
      <copyright-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_" anchor="boilerplate-ECEhdr">ECE/TRADE/437</p>
            <p id="_">
               Copyright © United Nations 2001
               <br/>
               All rights reserved worldwide
               <br/>
               United Nations publication issued by the Economic Commission for Europe
            </p>
         </clause>
      </copyright-statement>
      <license-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_">None of the materials provided on this web site may be used, reproduced or transmitted, in whole or in part, in any form or by any means, electronic or mechanical, including photocopying, recording or the use of any information storage and retrieval system, except as provided for in the Terms and Conditions of Use of United Nations Web Sites, without permission in writing from the publisher.</p>
            <p id="_">News-related material can be used as long as the appropriate credit is given and the United Nations is advised.</p>
            <p id="_">
               To request such permission or for further enquires, please visit:
               <link target="https://shop.un.org/rights-permissions">United Nations Publications: Rights and Permissions.</link>
            </p>
         </clause>
      </license-statement>
      <legal-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Note</title>
               <p id="_">The designations employed and the presentation of the material in this publication do not imply the expression of any opinion whatsoever on the part of the Secretariat of the United Nations concerning the legal status of any country, territory, city or area, or of its authorities, or concerning the delimitation of its frontiers or boundaries.</p>
            </clause>
         </clause>
      </legal-statement>
      <feedback-statement>
         <p id="_" anchor="boilerplate-feedback-name">UN Economic Commission for Europe: Information Service</p>
         <p id="_" anchor="boilerplate-feedback-address">
            Palais des Nations
            <br/>
            CH-1211 Geneva 10
            <br/>
            Switzerland
            <br/>
            <br/>
            <link target="tel:+41(0)229171234">+41 (0) 22 917 12 34 (switchboard)</link>
            <br/>
         </p>
         <p id="_">
            <link target="mailto:unece_info@un.org">
               unece_info@un.org
               <br/>
               <link target="link:++https://www.unece.org/">www.unece.org/</link>
               ++[]
            </link>
         </p>
      </feedback-statement>
   </boilerplate>
   <sections> </sections>
</metanorma>
    OUTPUT

    xml = Nokogiri::XML(Asciidoctor.convert(input, *OPTIONS))
    xml.xpath("//xmlns:metanorma-extension").each(&:remove)
    expect(Xml::C14n.format(strip_guid(xml.to_xml)))
      .to be_xml_equivalent_to Xml::C14n.format(output)
  end

  it "processes committee-draft, languages" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :docnumber: 1000
      :status: committee-draft
      :language: eo, tlh
      :submissionlanguage: de, jp
    INPUT
    output = <<~OUTPUT
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <docidentifier primary="true">1000(cd)</docidentifier>
      <docnumber>1000</docnumber>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>eo</language>
      <language>tlh</language>
      <script>Latn</script>
      <status>
         <stage>committee-draft</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
         <submissionlanguage>de</submissionlanguage>
         <submissionlanguage>jp</submissionlanguage>
      </ext>
   </bibdata>
   <sections> </sections>
</metanorma>
    OUTPUT
    xml = Nokogiri::XML(Asciidoctor.convert(input, *OPTIONS))
    xml.xpath("//xmlns:boilerplate | //xmlns:metanorma-extension")
      .each(&:remove)
    expect(Xml::C14n.format(strip_guid(xml.to_xml)))
      .to be_xml_equivalent_to Xml::C14n.format(output)
  end

  it "processes draft-standard" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :docnumber: 1000
      :status: draft-standard
    INPUT
    output = <<~OUTPUT
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <docidentifier primary="true">1000(d)</docidentifier>
      <docnumber>1000</docnumber>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <status>
         <stage>draft-standard</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <sections> </sections>
</metanorma>
    OUTPUT
    xml = Nokogiri::XML(Asciidoctor.convert(input, *OPTIONS))
    xml.xpath("//xmlns:boilerplate | //xmlns:metanorma-extension")
      .each(&:remove)
    expect(Xml::C14n.format(strip_guid(xml.to_xml)))
      .to be_xml_equivalent_to Xml::C14n.format(output)
  end

  it "processes override docidentifier" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :docnumber: 1000
      :docidentifier: OVERRIDE
      :status: draft-standard
    INPUT
    output = <<~OUTPUT
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <docidentifier primary="true">OVERRIDE</docidentifier>
      <docnumber>1000</docnumber>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <status>
         <stage>draft-standard</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <sections> </sections>
</metanorma>
    OUTPUT
    xml = Nokogiri::XML(Asciidoctor.convert(input, *OPTIONS))
    xml.xpath("//xmlns:boilerplate | //xmlns:metanorma-extension")
      .each(&:remove)
    expect(Xml::C14n.format(strip_guid(xml.to_xml)))
      .to be_xml_equivalent_to Xml::C14n.format(output)
  end

  it "warns when type used other than recommendation or plenary" do
    input = <<~INPUT
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :docnumber: 1000
      :doctype: cheese
    INPUT
    expect { Asciidoctor.convert(input, *OPTIONS) }
      .to output(/is not a legal document type/).to_stderr
  end

  it "processes abstracts" do
    input = <<~"INPUT"
      #{ASCIIDOC_BLANK_HDR}

      Preamble

      [abstract]
      == Section
      Abstract
    INPUT

    output = Xml::C14n.format(<<~"OUTPUT")
<?xml version="1.0" encoding="UTF-8"?>


<preface>
   <abstract id="_">
      <title id="_">Summary</title>
      <p id="_">Abstract</p>
   </abstract>
   <foreword id="_" obligation="informative">
      <title id="_">Foreword</title>
      <p id="_">Preamble</p>
   </foreword>
</preface>
    OUTPUT

    expect(Xml::C14n.format(strip_guid(Asciidoctor.convert(input, *OPTIONS))
      .sub(/^.*<preface/m, "<preface")
      .sub(%r{</preface>.*$}m, "</preface>")))
      .to be_xml_equivalent_to output
  end

  it "processes notes" do
    input = <<~INPUT
      #{ASCIIDOC_BLANK_HDR}

      [NOTE]
      .The United Nations Centre for Trade Facilitation and e-Business
      ====
      Only use paddy or parboiled rice for the determination of husked rice yield.
      ====
    INPUT
    output = <<~OUTPUT
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <status>
         <stage>published</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <metanorma-extension>
      <semantic-metadata>
         <stage-published>true</stage-published>
      </semantic-metadata>
      <presentation-metadata>
         <toc-heading-levels>2</toc-heading-levels>
         <html-toc-heading-levels>2</html-toc-heading-levels>
         <doc-toc-heading-levels>2</doc-toc-heading-levels>
         <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
      </presentation-metadata>
   </metanorma-extension>
   <boilerplate>
      <copyright-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_" anchor="boilerplate-ECEhdr">ECE/TRADE/437</p>
            <p id="_">
               Copyright © United Nations #{Date.today.year}
               <br/>
               All rights reserved worldwide
               <br/>
               United Nations publication issued by the Economic Commission for Europe
            </p>
         </clause>
      </copyright-statement>
      <license-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_">None of the materials provided on this web site may be used, reproduced or transmitted, in whole or in part, in any form or by any means, electronic or mechanical, including photocopying, recording or the use of any information storage and retrieval system, except as provided for in the Terms and Conditions of Use of United Nations Web Sites, without permission in writing from the publisher.</p>
            <p id="_">News-related material can be used as long as the appropriate credit is given and the United Nations is advised.</p>
            <p id="_">
               To request such permission or for further enquires, please visit:
               <link target="https://shop.un.org/rights-permissions">United Nations Publications: Rights and Permissions.</link>
            </p>
         </clause>
      </license-statement>
      <legal-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Note</title>
               <p id="_">The designations employed and the presentation of the material in this publication do not imply the expression of any opinion whatsoever on the part of the Secretariat of the United Nations concerning the legal status of any country, territory, city or area, or of its authorities, or concerning the delimitation of its frontiers or boundaries.</p>
            </clause>
         </clause>
      </legal-statement>
      <feedback-statement>
         <p id="_" anchor="boilerplate-feedback-name">UN Economic Commission for Europe: Information Service</p>
         <p id="_" anchor="boilerplate-feedback-address">
            Palais des Nations
            <br/>
            CH-1211 Geneva 10
            <br/>
            Switzerland
            <br/>
            <br/>
            <link target="tel:+41(0)229171234">+41 (0) 22 917 12 34 (switchboard)</link>
            <br/>
         </p>
         <p id="_">
            <link target="mailto:unece_info@un.org">
               unece_info@un.org
               <br/>
               <link target="link:++https://www.unece.org/">www.unece.org/</link>
               ++[]
            </link>
         </p>
      </feedback-statement>
   </boilerplate>
   <sections>
      <note id="_">
         <p id="_">Only use paddy or parboiled rice for the determination of husked rice yield.</p>
      </note>
   </sections>
</metanorma>
    OUTPUT
    expect(Xml::C14n.format(strip_guid(Asciidoctor.convert(input, *OPTIONS))))
      .to be_xml_equivalent_to Xml::C14n.format(output)
  end

  it "processes simple admonitions with Asciidoc names" do
    input = <<~INPUT
      #{ASCIIDOC_BLANK_HDR}

      [IMPORTANT%unnumbered,subsequence=A]
      .The United Nations Centre for Trade Facilitation and e-Business
      ====
      Only use paddy or parboiled rice for the determination of husked rice yield.
      ====
    INPUT
    output = <<~OUTPUT
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <status>
         <stage>published</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <metanorma-extension>
      <semantic-metadata>
         <stage-published>true</stage-published>
      </semantic-metadata>
      <presentation-metadata>
         <toc-heading-levels>2</toc-heading-levels>
         <html-toc-heading-levels>2</html-toc-heading-levels>
         <doc-toc-heading-levels>2</doc-toc-heading-levels>
         <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
      </presentation-metadata>
   </metanorma-extension>
   <boilerplate>
      <copyright-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_" anchor="boilerplate-ECEhdr">ECE/TRADE/437</p>
            <p id="_">
               Copyright © United Nations #{Date.today.year}
               <br/>
               All rights reserved worldwide
               <br/>
               United Nations publication issued by the Economic Commission for Europe
            </p>
         </clause>
      </copyright-statement>
      <license-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_">None of the materials provided on this web site may be used, reproduced or transmitted, in whole or in part, in any form or by any means, electronic or mechanical, including photocopying, recording or the use of any information storage and retrieval system, except as provided for in the Terms and Conditions of Use of United Nations Web Sites, without permission in writing from the publisher.</p>
            <p id="_">News-related material can be used as long as the appropriate credit is given and the United Nations is advised.</p>
            <p id="_">
               To request such permission or for further enquires, please visit:
               <link target="https://shop.un.org/rights-permissions">United Nations Publications: Rights and Permissions.</link>
            </p>
         </clause>
      </license-statement>
      <legal-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Note</title>
               <p id="_">The designations employed and the presentation of the material in this publication do not imply the expression of any opinion whatsoever on the part of the Secretariat of the United Nations concerning the legal status of any country, territory, city or area, or of its authorities, or concerning the delimitation of its frontiers or boundaries.</p>
            </clause>
         </clause>
      </legal-statement>
      <feedback-statement>
         <p id="_" anchor="boilerplate-feedback-name">UN Economic Commission for Europe: Information Service</p>
         <p id="_" anchor="boilerplate-feedback-address">
            Palais des Nations
            <br/>
            CH-1211 Geneva 10
            <br/>
            Switzerland
            <br/>
            <br/>
            <link target="tel:+41(0)229171234">+41 (0) 22 917 12 34 (switchboard)</link>
            <br/>
         </p>
         <p id="_">
            <link target="mailto:unece_info@un.org">
               unece_info@un.org
               <br/>
               <link target="link:++https://www.unece.org/">www.unece.org/</link>
               ++[]
            </link>
         </p>
      </feedback-statement>
   </boilerplate>
   <sections>
      <admonition id="_" type="important" unnumbered="true" subsequence="A">
         <name id="_">The United Nations Centre for Trade Facilitation and e-Business</name>
         <p id="_">Only use paddy or parboiled rice for the determination of husked rice yield.</p>
      </admonition>
   </sections>
</metanorma>
    OUTPUT
    expect(Xml::C14n.format(strip_guid(Asciidoctor.convert(input, *OPTIONS))))
      .to be_xml_equivalent_to Xml::C14n.format(output)
  end

  it "adds paragraph numbering" do
    input = <<~"INPUT"
      #{ASCIIDOC_BLANK_HDR}

      == Section 1
      Para 1

      * A
      * B
      * C

      Para 2

      [appendix]
      == Annex
      Para 3

      Para 4
    INPUT

    output = Xml::C14n.format(<<~"OUTPUT")
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <status>
         <stage>published</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <metanorma-extension>
      <semantic-metadata>
         <stage-published>true</stage-published>
      </semantic-metadata>
      <presentation-metadata>
         <toc-heading-levels>2</toc-heading-levels>
         <html-toc-heading-levels>2</html-toc-heading-levels>
         <doc-toc-heading-levels>2</doc-toc-heading-levels>
         <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
      </presentation-metadata>
   </metanorma-extension>
   <boilerplate>
      <copyright-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_" anchor="boilerplate-ECEhdr">ECE/TRADE/437</p>
            <p id="_">
               Copyright © United Nations #{Date.today.year}
               <br/>
               All rights reserved worldwide
               <br/>
               United Nations publication issued by the Economic Commission for Europe
            </p>
         </clause>
      </copyright-statement>
      <license-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_">None of the materials provided on this web site may be used, reproduced or transmitted, in whole or in part, in any form or by any means, electronic or mechanical, including photocopying, recording or the use of any information storage and retrieval system, except as provided for in the Terms and Conditions of Use of United Nations Web Sites, without permission in writing from the publisher.</p>
            <p id="_">News-related material can be used as long as the appropriate credit is given and the United Nations is advised.</p>
            <p id="_">
               To request such permission or for further enquires, please visit:
               <link target="https://shop.un.org/rights-permissions">United Nations Publications: Rights and Permissions.</link>
            </p>
         </clause>
      </license-statement>
      <legal-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Note</title>
               <p id="_">The designations employed and the presentation of the material in this publication do not imply the expression of any opinion whatsoever on the part of the Secretariat of the United Nations concerning the legal status of any country, territory, city or area, or of its authorities, or concerning the delimitation of its frontiers or boundaries.</p>
            </clause>
         </clause>
      </legal-statement>
      <feedback-statement>
         <p id="_" anchor="boilerplate-feedback-name">UN Economic Commission for Europe: Information Service</p>
         <p id="_" anchor="boilerplate-feedback-address">
            Palais des Nations
            <br/>
            CH-1211 Geneva 10
            <br/>
            Switzerland
            <br/>
            <br/>
            <link target="tel:+41(0)229171234">+41 (0) 22 917 12 34 (switchboard)</link>
            <br/>
         </p>
         <p id="_">
            <link target="mailto:unece_info@un.org">
               unece_info@un.org
               <br/>
               <link target="link:++https://www.unece.org/">www.unece.org/</link>
               ++[]
            </link>
         </p>
      </feedback-statement>
   </boilerplate>
   <sections>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Section 1</title>
         <p id="_">Para 1</p>
         <ul id="_">
            <li>
               <p id="_">A</p>
            </li>
            <li>
               <p id="_">B</p>
            </li>
            <li>
               <p id="_">C</p>
            </li>
         </ul>
         <p id="_">Para 2</p>
      </clause>
   </sections>
   <annex id="_" inline-header="false" obligation="normative">
      <title id="_">Annex</title>
      <p id="_">Para 3</p>
      <p id="_">Para 4</p>
   </annex>
</metanorma>
    OUTPUT

    expect(Xml::C14n.format(strip_guid(Asciidoctor.convert(input, *OPTIONS))))
      .to be_xml_equivalent_to output
  end

  it "does not add paragraph numbering to an agenda" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :doctype: agenda

      == Section 1
      Para 1

      * A
      * B
      * C

      Para 2

      [appendix]
      == Annex
      Para 3

      Para 4
    INPUT

    output = Xml::C14n.format(<<~"OUTPUT")
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <status>
         <stage>published</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>agenda</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <metanorma-extension>
      <semantic-metadata>
         <stage-published>true</stage-published>
      </semantic-metadata>
      <presentation-metadata>
         <toc-heading-levels>2</toc-heading-levels>
         <html-toc-heading-levels>2</html-toc-heading-levels>
         <doc-toc-heading-levels>2</doc-toc-heading-levels>
         <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
      </presentation-metadata>
   </metanorma-extension>
   <boilerplate>
      <copyright-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_" anchor="boilerplate-ECEhdr">ECE/TRADE/437</p>
            <p id="_">
               Copyright © United Nations #{Date.today.year}
               <br/>
               All rights reserved worldwide
               <br/>
               United Nations publication issued by the Economic Commission for Europe
            </p>
         </clause>
      </copyright-statement>
      <license-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_">None of the materials provided on this web site may be used, reproduced or transmitted, in whole or in part, in any form or by any means, electronic or mechanical, including photocopying, recording or the use of any information storage and retrieval system, except as provided for in the Terms and Conditions of Use of United Nations Web Sites, without permission in writing from the publisher.</p>
            <p id="_">News-related material can be used as long as the appropriate credit is given and the United Nations is advised.</p>
            <p id="_">
               To request such permission or for further enquires, please visit:
               <link target="https://shop.un.org/rights-permissions">United Nations Publications: Rights and Permissions.</link>
            </p>
         </clause>
      </license-statement>
      <legal-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Note</title>
               <p id="_">The designations employed and the presentation of the material in this publication do not imply the expression of any opinion whatsoever on the part of the Secretariat of the United Nations concerning the legal status of any country, territory, city or area, or of its authorities, or concerning the delimitation of its frontiers or boundaries.</p>
            </clause>
         </clause>
      </legal-statement>
      <feedback-statement>
         <p id="_" anchor="boilerplate-feedback-name">UN Economic Commission for Europe: Information Service</p>
         <p id="_" anchor="boilerplate-feedback-address">
            Palais des Nations
            <br/>
            CH-1211 Geneva 10
            <br/>
            Switzerland
            <br/>
            <br/>
            <link target="tel:+41(0)229171234">+41 (0) 22 917 12 34 (switchboard)</link>
            <br/>
         </p>
         <p id="_">
            <link target="mailto:unece_info@un.org">
               unece_info@un.org
               <br/>
               <link target="link:++https://www.unece.org/">www.unece.org/</link>
               ++[]
            </link>
         </p>
      </feedback-statement>
   </boilerplate>
   <sections>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Section 1</title>
         <p id="_">Para 1</p>
         <ul id="_">
            <li>
               <p id="_">A</p>
            </li>
            <li>
               <p id="_">B</p>
            </li>
            <li>
               <p id="_">C</p>
            </li>
         </ul>
         <p id="_">Para 2</p>
      </clause>
   </sections>
   <annex id="_" inline-header="false" obligation="normative">
      <title id="_">Annex</title>
      <p id="_">Para 3</p>
      <p id="_">Para 4</p>
   </annex>
</metanorma>
    OUTPUT

    expect(Xml::C14n.format(strip_guid(Asciidoctor.convert(input, *OPTIONS))))
      .to be_xml_equivalent_to output
  end

  it "uses default fonts" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :novalid:
      :no-pdf:
    INPUT

    FileUtils.rm_f "test.html"
    Asciidoctor.convert(input, *OPTIONS)

    html = File.read("test.html", encoding: "utf-8")
    expect(html).to match(%r[\bpre[^{]+\{[^}]+font-family: "Courier New", monospace;]m)
    expect(html).to match(%r[ div[^{]+\{[^}]+font-family: "Times New Roman", serif]m)
    expect(html).to match(%r[h1,\sh2,\sh3,\sh4,\sh5,\sh6,\s\.h2Annex[^}]+font-family: "Times New Roman", serif]m)
  end

  it "uses Chinese fonts" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :novalid:
      :script: Hans
      :no-pdf:
    INPUT

    FileUtils.rm_f "test.html"
    Asciidoctor.convert(input, *OPTIONS)

    html = File.read("test.html", encoding: "utf-8")
    expect(html).to match(%r[\bpre[^{]+\{[^}]+font-family: "Courier New", monospace;]m)
    expect(html).to match(%r[ div[^{]+\{[^}]+font-family: "Source Han Sans", serif;]m)
    expect(html).to match(%r[h1,\sh2,\sh3,\sh4,\sh5,\sh6,\s\.h2Annex[^}]+font-family: "Source Han Sans", sans-serif;]m)
  end

  it "uses specified fonts" do
    input = <<~"INPUT"
      = Document title
      Author
      :docfile: test.adoc
      :novalid:
      :script: Hans
      :body-font: Zapf Chancery
      :header-font: Comic Sans
      :monospace-font: Andale Mono
      :no-pdf:
    INPUT

    FileUtils.rm_f "test.html"
    Asciidoctor.convert(input, *OPTIONS)

    html = File.read("test.html", encoding: "utf-8")
    expect(html).to match(%r[\bpre[^{]+\{[^{]+font-family: "Andale Mono";]m)
    expect(html).to match(%r[ div[^{]+\{[^}]+font-family: "Zapf Chancery";]m)
    expect(html).to match(%r[h1,\sh2,\sh3,\sh4,\sh5,\sh6,\s\.h2Annex[^}]+font-family: "Comic Sans";]m)
  end

  it "processes sections" do
    input = <<~INPUT
      #{ASCIIDOC_BLANK_HDR}
      .Foreword1

      Text

      == Foreword

      [abstract]
      == Abstract

      Text

      == Introduction

      === Introduction Subsection

      == Acknowledgements

      [.preface]
      == Dedication

      == Scope

      Text

      == Normative References

      == Terms and Definitions

      === Term1

      == Terms, Definitions, Symbols and Abbreviated Terms

      [.nonterm]
      === Introduction

      ==== Intro 1

      === Intro 2

      [.nonterm]
      ==== Intro 3

      === Intro 4

      ==== Intro 5

      ===== Term1

      === Normal Terms

      ==== Term2

      === Symbols and Abbreviated Terms

      [.nonterm]
      ==== General

      ==== Symbols 1

      == Abbreviated Terms

      == Clause 4
      === Introduction

      === Clause 4.2

      == Terms and Definitions

      [appendix]
      == Annex

      === Annex A.1

      == Bibliography

      === Bibliography Subsection
    INPUT
    output = <<~OUTPUT
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <abstract>
         <p>Text</p>
      </abstract>
      <status>
         <stage>published</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <metanorma-extension>
      <semantic-metadata>
         <stage-published>true</stage-published>
      </semantic-metadata>
      <presentation-metadata>
         <toc-heading-levels>2</toc-heading-levels>
         <html-toc-heading-levels>2</html-toc-heading-levels>
         <doc-toc-heading-levels>2</doc-toc-heading-levels>
         <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
      </presentation-metadata>
   </metanorma-extension>
   <boilerplate>
      <copyright-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_" anchor="boilerplate-ECEhdr">ECE/TRADE/437</p>
            <p id="_">
               Copyright © United Nations #{Date.today.year}
               <br/>
               All rights reserved worldwide
               <br/>
               United Nations publication issued by the Economic Commission for Europe
            </p>
         </clause>
      </copyright-statement>
      <license-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_">None of the materials provided on this web site may be used, reproduced or transmitted, in whole or in part, in any form or by any means, electronic or mechanical, including photocopying, recording or the use of any information storage and retrieval system, except as provided for in the Terms and Conditions of Use of United Nations Web Sites, without permission in writing from the publisher.</p>
            <p id="_">News-related material can be used as long as the appropriate credit is given and the United Nations is advised.</p>
            <p id="_">
               To request such permission or for further enquires, please visit:
               <link target="https://shop.un.org/rights-permissions">United Nations Publications: Rights and Permissions.</link>
            </p>
         </clause>
      </license-statement>
      <legal-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Note</title>
               <p id="_">The designations employed and the presentation of the material in this publication do not imply the expression of any opinion whatsoever on the part of the Secretariat of the United Nations concerning the legal status of any country, territory, city or area, or of its authorities, or concerning the delimitation of its frontiers or boundaries.</p>
            </clause>
         </clause>
      </legal-statement>
      <feedback-statement>
         <p id="_" anchor="boilerplate-feedback-name">UN Economic Commission for Europe: Information Service</p>
         <p id="_" anchor="boilerplate-feedback-address">
            Palais des Nations
            <br/>
            CH-1211 Geneva 10
            <br/>
            Switzerland
            <br/>
            <br/>
            <link target="tel:+41(0)229171234">+41 (0) 22 917 12 34 (switchboard)</link>
            <br/>
         </p>
         <p id="_">
            <link target="mailto:unece_info@un.org">
               unece_info@un.org
               <br/>
               <link target="link:++https://www.unece.org/">www.unece.org/</link>
               ++[]
            </link>
         </p>
      </feedback-statement>
   </boilerplate>
   <preface>
      <abstract id="_">
         <title id="_">Summary</title>
         <p id="_">Text</p>
      </abstract>
      <foreword id="_" obligation="informative">
         <title id="_">Foreword</title>
         <p id="_">Text</p>
      </foreword>
      <clause id="_" inline-header="false" obligation="informative">
         <title id="_">Dedication</title>
      </clause>
      <acknowledgements id="_" obligation="informative">
         <title id="_">Acknowledgements</title>
      </acknowledgements>
   </preface>
   <sections>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Foreword</title>
      </clause>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Introduction</title>
         <clause id="_" inline-header="false" obligation="normative">
            <title id="_">Introduction Subsection</title>
         </clause>
      </clause>
      <clause id="_" type="scope" inline-header="false" obligation="normative">
         <title id="_">Scope</title>
         <p id="_">Text</p>
      </clause>
      <terms id="_" obligation="normative">
         <title id="_">Terms and definitions</title>
         <p id="_">For the purposes of this document, the following terms and definitions apply.</p>
         <term id="_" anchor="term-Term1">
            <preferred>
               <expression>
                  <name>Term1</name>
               </expression>
            </preferred>
         </term>
      </terms>
      <clause id="_" obligation="normative" type="terms">
         <title id="_">Terms, definitions, symbols and abbreviated terms</title>
         <p id="_">For the purposes of this document, the following terms and definitions apply.</p>
         <clause id="_" inline-header="false" obligation="normative">
            <title id="_">Introduction</title>
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Intro 1</title>
            </clause>
         </clause>
         <terms id="_" obligation="normative">
            <title id="_">Intro 2</title>
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Intro 3</title>
            </clause>
         </terms>
         <clause id="_" obligation="normative" type="terms">
            <title id="_">Intro 4</title>
            <terms id="_" obligation="normative">
               <title id="_">Intro 5</title>
               <term id="_" anchor="term-Term1-1">
                  <preferred>
                     <expression>
                        <name>Term1</name>
                     </expression>
                  </preferred>
               </term>
            </terms>
         </clause>
         <terms id="_" obligation="normative">
            <title id="_">Normal Terms</title>
            <term id="_" anchor="term-Term2">
               <preferred>
                  <expression>
                     <name>Term2</name>
                  </expression>
               </preferred>
            </term>
         </terms>
         <definitions id="_" obligation="normative">
            <title id="_">Symbols and Abbreviated Terms</title>
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">General</title>
            </clause>
            <definitions id="_" obligation="normative">
               <title id="_">Symbols 1</title>
            </definitions>
         </definitions>
      </clause>
      <definitions id="_" type="abbreviated_terms" obligation="normative">
         <title id="_">Abbreviated Terms</title>
      </definitions>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Clause 4</title>
         <clause id="_" inline-header="false" obligation="normative">
            <title id="_">Introduction</title>
         </clause>
         <clause id="_" inline-header="false" obligation="normative">
            <title id="_">Clause 4.2</title>
         </clause>
      </clause>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Terms and Definitions</title>
      </clause>
   </sections>
   <annex id="_" inline-header="false" obligation="normative">
      <title id="_">Annex</title>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Annex A.1</title>
      </clause>
   </annex>
   <bibliography>
      <references id="_" normative="true" obligation="informative">
         <title id="_">Normative references</title>
         <p id="_">There are no normative references in this document.</p>
      </references>
      <clause id="_" obligation="informative">
         <title id="_">Bibliography</title>
         <references id="_" normative="false" obligation="informative">
            <title id="_">Bibliography Subsection</title>
         </references>
      </clause>
   </bibliography>
</metanorma>
    OUTPUT
    expect(Xml::C14n.format(strip_guid(Asciidoctor.convert(input, *OPTIONS))))
      .to be_xml_equivalent_to Xml::C14n.format(output)
  end

  it "processes sections with do-not-number-subheadings" do
    input = <<~INPUT
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :do-not-number-subheadings:

      .Foreword1

      Text

      == Foreword

      [abstract]
      == Abstract

      Text

      == Introduction

      === Introduction Subsection

      == Acknowledgements

      [.preface]
      == Dedication

      == Scope

      Text

      == Normative References

      == Terms and Definitions

      === Term1

      == Terms, Definitions, Symbols and Abbreviated Terms

      [.nonterm]
      === Introduction

      ==== Intro 1

      === Intro 2

      [.nonterm]
      ==== Intro 3

      === Intro 4

      ==== Intro 5

      ===== Term1

      === Normal Terms

      ==== Term2

      === Symbols and Abbreviated Terms

      [.nonterm]
      ==== General

      ==== Symbols 1

      == Abbreviated Terms

      == Clause 4
      === Introduction

      === Clause 4.2

      == Terms and Definitions

      [appendix]
      == Annex

      === Annex A.1

      == Bibliography

      === Bibliography Subsection
    INPUT
    output = <<~OUTPUT
<?xml version="1.0" encoding="UTF-8"?>


<metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="#{Metanorma::UN::VERSION}" flavor="un">
   <bibdata type="standard">
      <title type="main" language="en" format="text/plain">Document title</title>
      <contributor>
         <role type="author"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <contributor>
         <role type="publisher"/>
         <organization>
            <name>United Nations</name>
         </organization>
      </contributor>
      <language>ar</language>
      <language>ru</language>
      <language>en</language>
      <language>fr</language>
      <language>zh</language>
      <language>es</language>
      <script>Latn</script>
      <abstract>
         <p>Text</p>
      </abstract>
      <status>
         <stage>published</stage>
      </status>
      <copyright>
         <from>#{Date.today.year}</from>
         <owner>
            <organization>
               <name>United Nations</name>
            </organization>
         </owner>
      </copyright>
      <ext>
         <doctype>standard</doctype>
         <flavor>un</flavor>
         <session/>
      </ext>
   </bibdata>
   <metanorma-extension>
      <semantic-metadata>
         <stage-published>true</stage-published>
      </semantic-metadata>
      <presentation-metadata>
         <toc-heading-levels>2</toc-heading-levels>
         <html-toc-heading-levels>2</html-toc-heading-levels>
         <doc-toc-heading-levels>2</doc-toc-heading-levels>
         <pdf-toc-heading-levels>2</pdf-toc-heading-levels>
      </presentation-metadata>
   </metanorma-extension>
   <boilerplate>
      <copyright-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_" anchor="boilerplate-ECEhdr">ECE/TRADE/437</p>
            <p id="_">
               Copyright © United Nations #{Date.today.year}
               <br/>
               All rights reserved worldwide
               <br/>
               United Nations publication issued by the Economic Commission for Europe
            </p>
         </clause>
      </copyright-statement>
      <license-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <p id="_">None of the materials provided on this web site may be used, reproduced or transmitted, in whole or in part, in any form or by any means, electronic or mechanical, including photocopying, recording or the use of any information storage and retrieval system, except as provided for in the Terms and Conditions of Use of United Nations Web Sites, without permission in writing from the publisher.</p>
            <p id="_">News-related material can be used as long as the appropriate credit is given and the United Nations is advised.</p>
            <p id="_">
               To request such permission or for further enquires, please visit:
               <link target="https://shop.un.org/rights-permissions">United Nations Publications: Rights and Permissions.</link>
            </p>
         </clause>
      </license-statement>
      <legal-statement>
         <clause id="_" inline-header="false" obligation="normative">
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Note</title>
               <p id="_">The designations employed and the presentation of the material in this publication do not imply the expression of any opinion whatsoever on the part of the Secretariat of the United Nations concerning the legal status of any country, territory, city or area, or of its authorities, or concerning the delimitation of its frontiers or boundaries.</p>
            </clause>
         </clause>
      </legal-statement>
      <feedback-statement>
         <p id="_" anchor="boilerplate-feedback-name">UN Economic Commission for Europe: Information Service</p>
         <p id="_" anchor="boilerplate-feedback-address">
            Palais des Nations
            <br/>
            CH-1211 Geneva 10
            <br/>
            Switzerland
            <br/>
            <br/>
            <link target="tel:+41(0)229171234">+41 (0) 22 917 12 34 (switchboard)</link>
            <br/>
         </p>
         <p id="_">
            <link target="mailto:unece_info@un.org">
               unece_info@un.org
               <br/>
               <link target="link:++https://www.unece.org/">www.unece.org/</link>
               ++[]
            </link>
         </p>
      </feedback-statement>
   </boilerplate>
   <preface>
      <abstract id="_">
         <title id="_">Summary</title>
         <p id="_">Text</p>
      </abstract>
      <foreword id="_" obligation="informative">
         <title id="_">Foreword</title>
         <p id="_">Text</p>
      </foreword>
      <clause id="_" inline-header="false" obligation="informative">
         <title id="_">Dedication</title>
      </clause>
      <acknowledgements id="_" obligation="informative">
         <title id="_">Acknowledgements</title>
      </acknowledgements>
   </preface>
   <sections>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Foreword</title>
      </clause>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Introduction</title>
         <clause id="_" inline-header="false" obligation="normative">
            <title id="_">Introduction Subsection</title>
         </clause>
      </clause>
      <clause id="_" type="scope" inline-header="false" obligation="normative">
         <title id="_">Scope</title>
         <p id="_">Text</p>
      </clause>
      <terms id="_" obligation="normative">
         <title id="_">Terms and definitions</title>
         <p id="_">For the purposes of this document, the following terms and definitions apply.</p>
         <term id="_" anchor="term-Term1">
            <preferred>
               <expression>
                  <name>Term1</name>
               </expression>
            </preferred>
         </term>
      </terms>
      <clause id="_" obligation="normative" type="terms">
         <title id="_">Terms, definitions, symbols and abbreviated terms</title>
         <p id="_">For the purposes of this document, the following terms and definitions apply.</p>
         <clause id="_" inline-header="false" obligation="normative">
            <title id="_">Introduction</title>
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Intro 1</title>
            </clause>
         </clause>
         <terms id="_" obligation="normative">
            <title id="_">Intro 2</title>
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">Intro 3</title>
            </clause>
         </terms>
         <clause id="_" obligation="normative" type="terms">
            <title id="_">Intro 4</title>
            <terms id="_" obligation="normative">
               <title id="_">Intro 5</title>
               <term id="_" anchor="term-Term1-1">
                  <preferred>
                     <expression>
                        <name>Term1</name>
                     </expression>
                  </preferred>
               </term>
            </terms>
         </clause>
         <terms id="_" obligation="normative">
            <title id="_">Normal Terms</title>
            <term id="_" anchor="term-Term2">
               <preferred>
                  <expression>
                     <name>Term2</name>
                  </expression>
               </preferred>
            </term>
         </terms>
         <definitions id="_" obligation="normative">
            <title id="_">Symbols and Abbreviated Terms</title>
            <clause id="_" inline-header="false" obligation="normative">
               <title id="_">General</title>
            </clause>
            <definitions id="_" obligation="normative">
               <title id="_">Symbols 1</title>
            </definitions>
         </definitions>
      </clause>
      <definitions id="_" type="abbreviated_terms" obligation="normative">
         <title id="_">Abbreviated Terms</title>
      </definitions>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Clause 4</title>
         <clause id="_" inline-header="false" obligation="normative">
            <title id="_">Introduction</title>
         </clause>
         <clause id="_" inline-header="false" obligation="normative">
            <title id="_">Clause 4.2</title>
         </clause>
      </clause>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Terms and Definitions</title>
      </clause>
   </sections>
   <annex id="_" inline-header="false" obligation="normative">
      <title id="_">Annex</title>
      <clause id="_" inline-header="false" obligation="normative">
         <title id="_">Annex A.1</title>
      </clause>
   </annex>
   <bibliography>
      <references id="_" normative="true" obligation="informative">
         <title id="_">Normative references</title>
         <p id="_">There are no normative references in this document.</p>
      </references>
      <clause id="_" obligation="informative">
         <title id="_">Bibliography</title>
         <references id="_" normative="false" obligation="informative">
            <title id="_">Bibliography Subsection</title>
         </references>
      </clause>
   </bibliography>
</metanorma>
    OUTPUT
    expect(Xml::C14n.format(strip_guid(Asciidoctor.convert(input, *OPTIONS))))
      .to be_xml_equivalent_to Xml::C14n.format(output)
  end
end
