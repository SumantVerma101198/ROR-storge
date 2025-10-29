module BxBlockMentionsTagging
  class Taggable < BxBlockMentionsTagging::ApplicationRecord
    self.table_name = :taggables

    belongs_to :account, class_name: 'AccountBlock::Account'
    has_many :taggings, as: :taggable, class_name: 'BxBlockMentionsTagging::Tagging',
             dependent: :destroy
    has_many :tagged_users, through: :taggings, source: :account, dependent: :destroy
    accepts_nested_attributes_for :taggings, allow_destroy: true
  end
end
