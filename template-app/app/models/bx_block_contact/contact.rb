module BxBlockContact
  class Contact < ApplicationRecord
    belongs_to :account, class_name: 'AccountBlock::Account'
    validates :contact_number, length: { maximum: 12 }
    validates :contact_number, format: { with: /\A[\d+]+\z/, message: "should not contain alphabet characters" }
  end
end