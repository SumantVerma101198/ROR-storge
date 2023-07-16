module ControllerMacros
	def login_admin
	    before(:each) do
	      @request.env["devise.mapping"] = Devise.mappings[:admin]
	      @admin = AdminUser.find_or_create_by(email: 'admin@example.com')
	      @admin.password = "password"
	      @admin.save
	      sign_in @admin
	    end
	end
end