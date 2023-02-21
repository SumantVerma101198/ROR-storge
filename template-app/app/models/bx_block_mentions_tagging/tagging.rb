module BxBlockMentionsTagging
  class Tagging < BxBlockMentionsTagging::ApplicationRecord
    self.table_name = :mentions_taggings
    belongs_to :taggable, polymorphic: true
    belongs_to :account, class_name: 'AccountBlock::Account'
    validates :account_id, uniqueness: { scope: :taggable_id , message: 'already tagged'}
  end
end
