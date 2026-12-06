# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BillSponsorship do
  let(:bill) do
    Bill.create!(title: 'Test bill', congress: 119, number: 123,
                 original_chamber: 'House', bill_type: 'hr', summary: 'Test summary')
  end
  let(:representative) { Representative.create!(name: 'Test Representative') }

  it 'prevents duplicate sponsorships' do
    described_class.create!(bill: bill, representative: representative)

    expect do
      described_class.create!(bill: bill, representative: representative)
    end.to raise_error(ActiveRecord::RecordNotUnique)
  end
end
