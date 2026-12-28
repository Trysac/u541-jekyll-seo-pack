# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::JekyllSeoPack::Support do
  let(:random) { Random.new(42) }

  it "cuts generated descriptions on a full word within the limit" do
    50.times do
      words = Array.new(random.rand(1..80)) { Array.new(random.rand(1..12)) { (97 + random.rand(26)).chr }.join }
      text = words.join(" ")
      out = described_class.truncate(text)
      expect(out.length).to be <= 160
      expect(text).to start_with(out)
      expect(text[out.length]).to(be_nil.or(eq(" ")))
    end
  end

  it "gives back the text after escape and unescape" do
    chars = ["&", "<", ">", "\"", "'", " ", "a", "l", "t", ";"]
    50.times do
      text = Array.new(random.rand(0..30)) { chars[random.rand(chars.length)] }.join
      expect(described_class.unescape_html(described_class.escape_html(text))).to eq(text)
    end
  end
end
