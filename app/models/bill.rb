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
class Bill < ApplicationRecord
  has_many :bill_sponsorships, dependent: :destroy
  has_many :representatives, through: :bill_sponsorships

  validates :title, :congress, :number, :original_chamber, :bill_type, :summary, presence: true
  validates :number, uniqueness: { scope: %i[congress bill_type] }
end
