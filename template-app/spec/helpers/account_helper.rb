def login(account)
  account
  allow(controller).to receive(:validate_json_web_token).and_return(true)
end