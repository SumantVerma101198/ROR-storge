module BxBlockSettings
	class  Invitation < ApplicationRecord
  belongs_to :event, class_name: 'BxBlockSettings::Event'
  belongs_to :account, class_name: 'AccountBlock::Account'

  enum status: ["pending", "accept", "decline"]
end
end
