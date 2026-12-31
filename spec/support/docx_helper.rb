# frozen_string_literal: true

require "tmpdir"
require "zip"

module DocxHelper
  def word_document(xml, **options)
    Dir.mktmpdir do |dir|
      path = File.join(dir, "example.docx")
      Metanorma::UN::Docx::Converter.new(options)
        .convert("example.presentation.xml", xml, false, path)
      Zip::File.open(path) do |zip|
        Nokogiri::XML(zip.read("word/document.xml"), &:strict)
      end
    end
  end

  def word_paragraphs(document, style = nil)
    paragraphs = document.xpath("//w:p")
    if style
      paragraphs = document.xpath("//w:p[w:pPr/w:pStyle[@w:val='#{style}']]")
    end
    paragraphs.map do |p|
      p.xpath(".//w:t").map(&:text).join.gsub(/[[:space:]]+/, " ").strip
    end.reject(&:empty?)
  end

  def word_sections(document)
    sections = [[]]
    document.xpath("//w:body/*").each do |block|
      if block.at_xpath("w:pPr/w:sectPr")
        sections << []
      else
        sections.last.concat(block.xpath(".//w:t").map(&:text))
      end
    end
    sections.map(&:join)
  end
end
