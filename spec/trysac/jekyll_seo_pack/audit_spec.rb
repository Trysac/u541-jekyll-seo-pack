# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllSeoPack::Audit do
  def entry(url, title, description)
    described_class::Entry.new(url: url, title: title, description: description)
  end

  it "lists repeated titles, then missing descriptions" do
    entries = [entry("/b/", "Hello", "d"), entry("/a/", "Hello", "d"), entry("/c/", "Other", nil),
               entry("/d/", nil, "d"), entry("/e/", nil, "d")]
    expect(described_class.problems(entries)).to eq(["duplicate title \"Hello\": /a/, /b/", "missing description: /c/"])
  end

  it "finds nothing on a clean site" do
    expect(described_class.problems([entry("/a/", "A", "d"), entry("/b/", "B", "d")])).to eq([])
  end
end
