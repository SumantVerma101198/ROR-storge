FactoryBot.define do
  factory :landingpage_images, class: 'BxBlockLandingpage::LandingpageImage' do
    image { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/image1.png'), 'image/png') }
  end
end
