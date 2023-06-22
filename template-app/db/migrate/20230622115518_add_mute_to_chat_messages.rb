class AddMuteToChatMessages < ActiveRecord::Migration[6.0]
  def change
    add_column :chat_messages, :mute, :boolean, default: false
  end
end
