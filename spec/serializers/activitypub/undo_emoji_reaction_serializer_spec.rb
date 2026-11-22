# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ActivityPub::UndoEmojiReactionSerializer do
  subject(:serialized_undo) { serialized_record_json(emoji_reaction, described_class, adapter: ActivityPub::Adapter) }

  let(:emoji) { Fabricate(:custom_emoji, aliases: ['かわいい'], license: 'hoge') }
  let(:account) { Fabricate(:account) }
  let(:status) { Fabricate(:status) }
  let(:emoji_reaction) { EmojiReaction.new(id: 51, account: account, status: status, custom_emoji: emoji, name: emoji.shortcode) }

  it 'signs undo data with custom emoji metadata' do
    expect(serialized_undo.dig('object', 'tag', 0)).to include(
      'isSensitive' => false,
      'keywords' => ['かわいい'],
      'license' => 'hoge',
      '_misskey_license' => { 'freeText' => 'hoge' }
    )
    expect { ActivityPub::LinkedDataSignature.new(serialized_undo).sign!(account) }.to_not raise_error
  end
end
