module AccountBlock
  class Account < AccountBlock::ApplicationRecord
    ActiveSupport.run_load_hooks(:account, self)

    self.table_name = :accounts

    include Wisper::Publisher

    has_many :group_posts, class_name: "BxBlockGroups::GroupPost"

    has_many :messages, class_name: "BxBlockChat::ChatMessage"
    has_many :contacts, class_name: "BxBlockContact::Contact"

    has_many :user_categories, class_name: "BxBlockCategories::UserCategory"
    has_many :categories, through: :user_categories, class_name: "BxBlockCategories::Category"
    has_many :blocked_by_users, class_name: 'BxBlockFriendlist::BlockedUser', foreign_key: 'blocked_account_id', dependent: :destroy
    has_many :blocked_users, class_name: 'BxBlockFriendlist::BlockedUser', foreign_key: 'account_id', dependent: :destroy
    has_many :friendships, class_name: "BxBlockFriendlist::Friendship"
    has_many :friends, through: :friendships, class_name: "AccountBlock::Account", source: :friend
    has_many :sent_friend_requests, class_name: 'BxBlockFriendRequest::FriendRequest', foreign_key: 'sender_id'
    has_many :received_friend_requests, class_name: 'BxBlockFriendRequest::FriendRequest', foreign_key: 'receiver_id'
    has_many :notifications, class_name: 'BxBlockNotifications::Notification'
    has_many :pending_friend_requests, -> { where(status: 'pending') }, class_name: 'BxBlockFriendRequest::FriendRequest', foreign_key: 'receiver_id'
    has_many :shares, class_name: "BxBlockContentManagement::Share", foreign_key: "shared_to"
    has_many :shared_videos, through: :shares, source: :video, class_name: "BxBlockContentManagement::Video"
    has_many :shared_documents, through: :shares,source: :document, class_name: "BxBlockContentManagement::Document"

    has_secure_password
    before_validation :parse_full_phone_number
    before_create :generate_api_key
    has_one :blacklist_user, class_name: "AccountBlock::BlackListUser", dependent: :destroy
    after_save :set_black_listed_user
    validates_acceptance_of :terms_and_condition
    validates :is_private, presence: true
    validates_email_realness_of :email
    validates :user_name, uniqueness: true
    has_many :reports, class_name: 'BxBlockPosts::Report', dependent: :destroy
    enum status: %i[regular suspended deleted]

    has_many :invitations, class_name: 'BxBlockSettings::Invitation', foreign_key: 'account_id'
    has_many :events, class_name: 'BxBlockSettings::Event', through: :invitations
    has_many :group_invitations, class_name: "BxBlockGroups::Invitation", dependent: :destroy
    has_many :groups, through: :group_invitations, class_name: "BxBlockGroups::Group"

    has_many :add_stories, class_name: "BxBlockAddStory::AddStory"
    has_many :create_add_stories, class_name: "BxBlockAddStory::CreateAddStory"
    has_many :chat_messages, class_name: "BxBlockChat::ChatMessage"
    has_many :chats, through: :chat_messages, class_name: "BxBlockChat::Chat"
    scope :active, -> { where(activated: true) }
    scope :existing_accounts, -> { where(status: ["regular", "suspended"]) }

    private

    def parse_full_phone_number
      phone = Phonelib.parse(full_phone_number)
      self.full_phone_number = phone.sanitized
      self.country_code = phone.country_code
      self.phone_number = phone.raw_national
    end

    def valid_phone_number
      unless Phonelib.valid?(full_phone_number)
        errors.add(:full_phone_number, "Invalid or Unrecognized Phone Number")
      end
    end

    def generate_api_key
      loop do
        @token = SecureRandom.base64.tr("+/=", "Qrt")
        break @token unless Account.exists?(unique_auth_id: @token)
      end
      self.unique_auth_id = @token
    end

    def set_black_listed_user
      if is_blacklisted_previously_changed?
        if is_blacklisted
          AccountBlock::BlackListUser.create(account_id: id)
        else
          blacklist_user.destroy
        end
      end

    end
  end
end
