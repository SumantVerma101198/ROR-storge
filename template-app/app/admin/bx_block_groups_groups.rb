ActiveAdmin.register BxBlockGroups::Group, as: 'Group' do
  actions :index, :show, :destroy
  permit_params :name, :admin

  show do
    attributes_table do
      row :id
      row :name
      row 'Group members' do |group|
        invited_accounts = group.accounts.joins(:group_invitations).where('group_invitations.status = ?', 1).distinct
        invited_accounts.map { |account| "#{account.first_name} #{account.last_name}" }.join(', ')
      end          
      row :created_at
      row :updated_at
      row 'Image' do |group|
        if group.image.attached?
          image_tag(url_for(group.image), style: 'max-width: 100px; max-height: 70px;')
        else
          'No image available'
        end
      end
      row 'Group Posts' do
        table_for resource.group_posts do
          column :id
          column :content
          column :account_id
          column 'Images' do |group_post|
            group_post.images.map do |image|
                image_tag(url_for(image), style: 'max-width: 100px; max-height: 100px;')
            end
          end
          column 'Videos' do |group_post|
            group_post.videos.map do |video|
                video_tag url_for(video), controls: true, width: '120', height: '80'
            end
          end
        end
      end
    end
  end

  index do
    selectable_column
    id_column
    column :name
    column 'image' do |obj|
      if obj.image.attached?
        image_tag(url_for(obj.image), style: 'max-width: 50px; max-height: 50px;')
      else
        'No image available'
      end
    end
    
    column 'group_admin' do |group|
      admin_account = group.accounts.joins(:group_invitations).find_by('group_invitations.status = ? AND group_invitations.is_admin = ?', 1, true)
      "#{admin_account&.first_name} #{admin_account&.last_name}" if admin_account
    end
     
    column :created_at
    column :updated_at
    actions
  end

  filter :name
  filter :group_invitations, as: :select,
  collection: proc { BxBlockGroups::Invitation.all.order('id ASC').map { |i| [[i.account.first_name ,i.account.last_name].join(' '), i.id] } }

  filter :accounts, as: :select,
      collection: proc { AccountBlock::Account.joins(:group_invitations).where('group_invitations.status = ?', 1).distinct.order('first_name ASC').map { |a| [[a.first_name,a.last_name].join(' '), a.id] } }    

  filter :created_at
  filter :updated_at
end
