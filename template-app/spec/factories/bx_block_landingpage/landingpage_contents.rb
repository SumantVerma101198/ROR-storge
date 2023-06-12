FactoryBot.define do
  factory :landingpage_contents, class: 'BxBlockLandingpage::LandingpageContent' do
    name { 'Example Page' }
    content { 'Example content for the page' }
  end
end
