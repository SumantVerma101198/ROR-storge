module AccountBlock
  class EmailAccount < Account
    ActiveSupport.run_load_hooks(:email_account, self)
    include Wisper::Publisher
    # byebug
    validates :email, presence: true
    # validates :terms_and_conditions
  end
end
