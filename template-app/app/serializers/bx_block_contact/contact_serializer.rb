module BxBlockContact
  class ContactSerializer < BuilderBase::BaseSerializer
    attributes :id, :full_name, :email, :contact_number, :subject, :details

    # attributes :contents do |object|
    #   BxBlockContentManagement::ContentSerializer.new(object.contents)
    # end
  end
end
