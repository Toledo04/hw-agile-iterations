# frozen_string_literal: true

# == Schema Information
#
# Table name: bills
#
#  id               :integer          not null, primary key
#  bill_type        :string
#  congress         :integer
#  number           :integer
#  original_chamber :string
#  summary          :text
#  title            :string
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_bills_on_congress_and_bill_type_and_number  (congress,bill_type,number) UNIQUE
#
require 'rails_helper'

describe Bill do
  let(:attributes) do
    {
      title: 'A test bill',
      congress: 119,
      number: 123,
      original_chamber: 'House',
      bill_type: 'hr',
      summary: 'A summary of the bill.'
    }
  end

  describe 'sponsoring representatives' do
    let(:bill) { described_class.create!(attributes) }
    let(:first_rep) { Representative.create!(name: 'First Representative') }
    let(:second_rep) { Representative.create!(name: 'Second Representative') }

    it 'allows a bill to have multiple representatives' do
      bill.representatives << [first_rep, second_rep]
      expect(bill.reload.representatives).to contain_exactly(first_rep, second_rep)
    end

    it 'allows a representative to sponsor multiple bills' do
      second_bill = described_class.create!(attributes.merge(number: 456))
      first_rep.bills << [bill, second_bill]
      expect(first_rep.reload.bills).to contain_exactly(bill, second_bill)
    end

    it 'makes the association accessible from both models' do
      bill.representatives << first_rep
      expect(first_rep.reload.bills).to include(bill)
    end
  end

  it 'saves the bill details' do
    bill = described_class.create!(attributes)

    expect(bill.reload).to have_attributes(attributes)
  end

  it 'does not allow the same bill to be saved twice' do
    described_class.create!(attributes)
    duplicate = described_class.new(attributes)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:number]).to be_present
  end

  %i[title congress number original_chamber bill_type summary].each do |attribute|
    it "requires #{attribute}" do
      bill = described_class.new(attributes.except(attribute))

      expect(bill).not_to be_valid
      expect(bill.errors[attribute]).to be_present
    end
  end
end
