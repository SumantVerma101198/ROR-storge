require 'rails_helper'

RSpec.describe BxBlockPosts::Post, type: :model do

  let(:content_type) { 'image/jpeg' }

  describe "Association" do
    it { should belong_to(:original_post).class_name('BxBlockPosts::Post').optional }
    it { should have_many(:shared_posts).class_name('BxBlockPosts::Post').with_foreign_key('original_post_id') }
    it { should belong_to(:account).class_name('AccountBlock::Account') }
    it { should belong_to(:set_location).class_name('BxBlockAddStory::SetLocation').optional }
  end

  describe '#upload_post_images' do
    let(:image_data) do
      {
        data: 'data:image/jpeg;base64,/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAAIBAQIBAQICAgICAgICAwUDAwMDAwYEBAMFBwYHBwcGBwcICQsJCAgKCAcHCg0KCgsMDAwMBwkODw0MDgsM/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAQICAgMDAwYDAwYMCAcIDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAz/wAARCAAQABADASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAf/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFAEBAAAAAAAAAAAAAAAAAAAAAP/EABQRAQAAAAAAAAAAAAAAAAAAAAD/2gAMAwEAAhEDEQA/AO4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//Z',
        content_type: content_type,
        filename: 'image.jpg'
      }
    end
    let(:images_params) { [image_data] }
    let(:decoded_data) { Base64.decode64(image_data[:data].split(',')[1]) }
    let(:images_to_attach) do
      [
        {
          io: StringIO.new(decoded_data),
          content_type: image_data[:content_type],
          filename: image_data[:filename]
        }
      ]
    end

    it 'attaches images to the post' do
      subject.upload_post_images(images_params)
    end
  end

  describe '#media_url' do
    let(:media) { [double(service_url: 'https://example.com/image.jpg', content_type: content_type )] }
    let(:expected_result) { [{'url' => 'https://example.com/image.jpg', 'content_type' => content_type}] }

    before do
      allow(Rails.application.config.active_storage).to receive(:service_urls_expire_in).and_return(1.hour)
      allow(subject).to receive(:media).and_return(media)
    end

    it 'returns an array of hashes with media url and content type' do
      expect(subject.media_url).to eq(expected_result)
    end
  end
end