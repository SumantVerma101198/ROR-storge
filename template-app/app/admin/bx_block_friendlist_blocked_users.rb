ActiveAdmin.register BxBlockFriendlist::BlockedUser, as: 'Block_user' do
  permit_params :account_id, :blocked_account_id
  actions :index, :show
  index do
    selectable_column
    id_column
    column 'Account Name' do |blocked_user|
      if blocked_user.account
        "#{blocked_user.account.first_name} #{blocked_user.account.last_name}"
      else
        'not found'
      end
    end
    column 'Blocked Account Name' do |blocked_user|
      if blocked_user.blocked_account
        "#{blocked_user.blocked_account.first_name} #{blocked_user.blocked_account.last_name}"
      else
        'not found'
      end
    end
    column :created_at
    column :updated_at
    actions
  end

  show do
    attributes_table do
      row 'Account Name' do |blocked_user|
        if blocked_user.account
          "#{blocked_user.account.first_name} #{blocked_user.account.last_name}"
        else
          'N/A'
        end
      end
      row 'Blocked Account Name' do |blocked_user|
        if blocked_user.blocked_account
          "#{blocked_user.blocked_account.first_name} #{blocked_user.blocked_account.last_name}"
        else
          'N/A'
        end
      end
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    f.semantic_errors

    f.inputs 'Block User' do
      f.input :account_id, as: :select, collection: AccountBlock::Account.all.map { |a| [a.first_name, a.id] }
      f.input :blocked_account_id, as: :select, collection: AccountBlock::Account.all.map { |a| [a.first_name, a.id] }
    end

    f.actions
  end

  filter :account, as: :select, collection: proc {
                                              AccountBlock::Account.all.order('first_name ASC').map do |a|
                                                [[a.first_name, a.last_name].join(' '), a.id]
                                              end
                                            }
  filter :blocked_account_id, as: :select, collection: proc {
                                                         AccountBlock::Account.all.order('first_name ASC').map do |a|
                                                           [[a.first_name, a.last_name].join(' '), a.id]
                                                         end
                                                       }
  filter :created_at
  filter :updated_at
end
