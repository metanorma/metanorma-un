# frozen_string_literal: true

require "spec_helper"

require "kaleidl"

RSpec.describe "the metanorma-un LADL label-style profile" do
  let(:profile_path) do
    File.expand_path("../../lib/metanorma/un/label_style.lml", __dir__)
  end

  it "loads through Kaleidl.load_profile" do
    profile = Kaleidl.load_profile(profile_path).to_h
    style = profile["instances"].find { |i| i["type"] == "LabelStyle" }
    expect(style["properties"]["name"]).to eq("Un Label Style")
    expect(style["properties"]["labellers"]).not_to be_empty
  end

  describe "isodoc numbering conventions" do
    let(:instances) { Kaleidl.load_profile(profile_path).to_h["instances"] }

    def instance(name)
      instances.find { |i| i["name"] == name }["properties"]
    end

    it "numbers the notes of the foreword in their own context" do
      expect(instance("ForewordContext")["name"]).to eq("foreword")
      expect(instance("ForewordNoteLabeller")["type"]).to eq("note")
    end

    it "numbers a figure inside a figure 1-1, as isodoc does" do
      expect(instance("SubfigureLabeller")["sequence"]["ref"]).to eq("DecimalNumericSequence")
      expect(instance("SubfigureLabelTemplate")["pattern"]).to eq("{figure} %pn-%n")
    end
  end
end
