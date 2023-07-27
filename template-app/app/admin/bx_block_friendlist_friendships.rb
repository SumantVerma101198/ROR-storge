ActiveAdmin.register BxBlockFriendlist::Friendship, as: 'Friendship' do
  actions :index, :show, :destroy
  permit_params :account_id, :friend_id, :status

  index do
    selectable_column
    id_column
    column :account_id do |friendship|
      friendship.account.first_name if friendship.account
    end
    column :friend_id do |friendship|
      friendship.friend.first_name if friendship.friend
    end
    column :status
    column :created_at
    column :updated_at
    actions
  end

  controller do
    def scoped_collection
      BxBlockFriendlist::Friendship.from("(SELECT DISTINCT ON (account_id) * FROM #{BxBlockFriendlist::Friendship.table_name} ORDER BY account_id, created_at DESC) AS #{BxBlockFriendlist::Friendship.table_name}")
    end
  end

  show do
    attributes_table do
      row :id
      row :account_id
      row "Account's Name" do |friendship|
        friendship.account.first_name if friendship.account
      end
    end

    panel 'Friends' do
      table_for BxBlockFriendlist::Friendship.includes(:friend).where(account_id: friendship.account_id) do
        column :friend_id do |friendship|
          link_to friendship.friend_id, admin_friendship_path(friendship)
        end
        column "Friend's Name" do |friendship|
          friendship.friend.first_name
        end
        column :status
        column :created_at
        column :updated_at
      end
    end
  end

  filter :account, as: :select, collection: AccountBlock::Account.all.order('first_name ASC').map { |a|
                                              [[a.first_name, a.last_name].join(' '), a.id]
                                            }
  filter :friend, as: :select, collection: AccountBlock::Account.all.order('first_name ASC').map { |a|
                                             [[a.first_name, a.last_name].join(' '), a.id]
                                           }
  filter :status
  filter :created_at
  filter :updated_at
end
