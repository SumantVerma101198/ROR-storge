module BxBlockContact
  class Contact < ApplicationRecord
    before_validation :remove_spaces_from_contact_number

    belongs_to :account, class_name: 'AccountBlock::Account'
    validate :validate_contact_number_length
    validates :contact_number, format: { with: /\A[\d+]+\z/, message: "should not contain alphabet characters" }

    private

    def remove_spaces_from_contact_number
      self.contact_number = contact_number.gsub(/\s+/, "") if contact_number.present?
    end

    def validate_contact_number_length
      if contact_number.present?
        unless contact_number.start_with?('+')
          errors.add(:contact_number, "must start with country code")
          return
        end

        if contact_number.length > 13
          errors.add(:contact_number, "can not be longer than 12 characters")
        end
      end
    end
  end
end