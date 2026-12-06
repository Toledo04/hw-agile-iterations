# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SponsorMatcher do
  let!(:alice) { Representative.create!(name: 'Alice Smith', bioguide_id: 'S001234') }
  let!(:bob) { Representative.create!(name: 'Robert Jones') }

  it 'matches a bioguide ID even when the name differs' do
    expect(described_class.match('bioguideId' => 'S001234', 'fullName' => 'Rep. A. Smith [D-CA]')).to eq(alice)
  end

  it 'matches names with middle initials, titles, and suffixes' do
    expect(described_class.match('fullName' => 'Rep. Jones, Robert A., Jr. [R-CA-1]')).to eq(bob)
  end

  it 'does not link an unmatched person' do
    expect(described_class.match('firstName' => 'Noah', 'lastName' => 'Unknown')).to be_nil
  end

  it 'does not guess when multiple representatives have the same normalized name' do
    Representative.create!(name: 'Robert B. Jones')
    expect(described_class.match('firstName' => 'Robert', 'lastName' => 'Jones')).to be_nil
  end

  it 'does not match a different known bioguide ID by name' do
    expect(described_class.match('bioguideId' => 'S009999', 'firstName' => 'Alice', 'lastName' => 'Smith')).to be_nil
  end
end
