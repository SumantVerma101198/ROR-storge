module BxBlockContentManagement
  class Document < ApplicationRecord
    self.table_name = :documents

    belongs_to :folder, optional: true
    has_one_attached :file
    attribute :hidden, :boolean, default: false
    scope :visible, -> { where(hidden: false) }
    acts_as_taggable_on :tags
    has_many :shares, class_name: 'BxBlockContentManagement::Share'
    has_many :shared_to_accounts, through: :shares, source: :account, class_name: "AccountBlock::Account"
  end
end