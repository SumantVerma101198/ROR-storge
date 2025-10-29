module BxBlockContentManagement
  class Share < ApplicationRecord
    self.table_name = :shares
    belongs_to :account, class_name: "AccountBlock::Account", foreign_key: "shared_to"
    belongs_to :document, class_name: "BxBlockContentManagement::Document", foreign_key: "document_id", optional: true
    belongs_to :video, class_name: "BxBlockContentManagement::Video", foreign_key: "video_id", optional: true
  end
end