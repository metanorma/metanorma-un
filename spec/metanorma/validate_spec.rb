require "spec_helper"
require "fileutils"

RSpec.describe Metanorma::UN do
  context "when xref_error.adoc compilation" do
    around do |example|
      FileUtils.rm_f "spec/assets/xref_error.diagnostics.json"
      example.run
      Dir["spec/assets/xref_error*"].each do |file|
        next if file.match?(/adoc$/)

        FileUtils.rm_f(file)
      end
    end

    it "generates error file" do
      expect do
        mock_pdf
        begin
          Metanorma::Compile
            .new
            .compile("spec/assets/xref_error.adoc", type: "un",
                                                    install_fonts: false)
        rescue SystemExit
          # fatal errors make the compiler abort; that must not end the run
          nil
        end
      end.to(change { File.exist?("spec/assets/xref_error.diagnostics.json") }
              .from(false).to(true))
    end
  end

  context "when compiling a document with an illegal attribute" do
    let(:adoc) { "spec/assets/validate_tmp.adoc" }
    let(:err) { "spec/assets/validate_tmp.diagnostics.json" }

    def compile_with(attribute)
      File.write(adoc, <<~INPUT)
        = Document title
        Author
        :nodoc:
        :no-isobib:
        #{attribute}

        text
      INPUT
      mock_pdf
      Metanorma::Compile.new.compile(adoc, type: "un", install_fonts: false)
    end

    around do |example|
      example.run
      Dir["spec/assets/validate_tmp*"].each { |f| FileUtils.rm_f(f) }
    end

    it "Warns of illegal doctype" do
      compile_with(":doctype: pizza")
      expect(File.read(err))
        .to include("pizza is not a legal document type")
    end

    it "Warns of illegal status" do
      compile_with(":status: pizza")
      expect(File.read(err))
        .to include("pizza is not a recognised status")
    end
  end
end
