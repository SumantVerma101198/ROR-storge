class BxBlockSettings::EventSerializer
  include JSONAPI::Serializer
  attributes(:name, :start_date, :category, :privacy, :details, :link)

  attribute "start_time" do |object|
			object.start_time.strftime("%I:%M %p")
		end
end
