module BxBlockContact
  class Contact < ApplicationRecord
    belongs_to :account, class_name: 'AccountBlock::Account'
    validates :contact_number, length: { maximum: 12 }
  end
end