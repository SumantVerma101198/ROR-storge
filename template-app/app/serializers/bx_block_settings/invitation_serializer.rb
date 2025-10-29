class BxBlockSettings::InvitationSerializer
  include JSONAPI::Serializer
  attributes(:event_id, :created_at)

  attribute "events" do |object|
  	event_id = object.event_id
  	BxBlockSettings::Event.find_by(id: event_id)
  end

  attribute "account" do |object|
  	acc_id = object.account_id
  	AccountBlock::Account.find_by(id: acc_id)
  end

  attribute "start time" do |object|
  	if object.event.present?
  		event_id = object.event_id 
  		event = BxBlockSettings::Event.find_by(id: event_id) 
  		event.start_time.strftime("%I:%M %p")
  		end 
  end

    attribute "attending_count" do |object|
    	if object.event.present?
  		event_id = object.event_id 
  		event = BxBlockSettings::Event.find_by(id: event_id)
  		cou = event.accounts.count
  		cou
  	end
  end

  	attribute "friends_count" do |object,params| 
  		if object.event.present?
  		event_id = object.event_id 
  		event = BxBlockSettings::Event.find_by(id: event_id)
  		accounts_attending_event = event.accounts
  		current_user = params[:current_user]
      friend_count = accounts_attending_event.joins(:friendships).where('friendships.account_id = ? OR friendships.friend_id = ?', current_user.id, current_user.id).count
  		friend_count
    end
end

    attribute "event_host" do |object,params|
      if object.event.present?
        object.event.account
      end
    end
end
