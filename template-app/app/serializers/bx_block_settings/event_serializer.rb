class BxBlockSettings::EventSerializer
  include JSONAPI::Serializer
  attributes(:name, :start_date, :category, :privacy, :details, :link, :location, :labels)

  attribute "start_time" do |object|
			object.start_time.strftime("%I:%M %p")
		end

  	attribute "friends_count" do |object,params|
  		if object.present?
  		event_id = object.id 
  		event = BxBlockSettings::Event.find_by(id: event_id)
  		accounts_attending_event = event.accounts
  		current_user = params[:current_user]
  		friend_count = accounts_attending_event.joins(:friendships).where('friendships.friend_id = ?', current_user.id).count
  		friend_count
  		end
  	end

    attribute "attending_count" do |object|
    	if object.present?
  		event_id = object.id 
  		event = BxBlockSettings::Event.find_by(id: event_id)
  		cou = event.accounts.count
  		cou
  	end
  end
end
