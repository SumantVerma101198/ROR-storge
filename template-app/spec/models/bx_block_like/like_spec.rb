# spec/models/bx_block_like/like_spec.rb

require 'rails_helper'

RSpec.describe BxBlockLike::Like, type: :model do
  describe '#create_notification' do
    it 'creates a notification with correct attributes' do
      user = create(:account) 
      post = create(:post)   
      like = create(:like)

      expect {
        like.send(:create_notification)
      }.to change(BxBlockNotifications::Notification, :count).by(1)

      created_notification = BxBlockNotifications::Notification.last
      expect(created_notification.contents).to eq("Like Your Post")
    end
  end
end
