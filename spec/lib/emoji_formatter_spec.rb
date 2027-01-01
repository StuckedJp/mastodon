# frozen_string_literal: true

require 'rails_helper'

RSpec.describe EmojiFormatter do
  let!(:emoji) { Fabricate(:custom_emoji, shortcode: 'coolcat') }

  def preformat_text(str)
    TextFormatter.new(str).to_s
  end

  describe '#to_s' do
    subject { described_class.new(text, emojis).to_s }

    let(:emojis) { [emoji] }

    context 'when given text that is not marked as html-safe' do
      let(:text) { 'Foo' }

      it 'raises an argument error' do
        expect { subject }.to raise_error ArgumentError
      end
    end

    context 'when given text with an emoji shortcode at the start' do
      let(:text) { preformat_text(':coolcat: Beep boop') }

      it 'converts the shortcode to an image tag' do
        expect(subject).to include('<img rel="emoji" draggable="false" width="16" height="16" class="emojione custom-emoji" alt=":coolcat:"')
      end
    end

    context 'when given text with an emoji shortcode in the middle' do
      let(:text) { preformat_text('Beep :coolcat: boop') }

      it 'converts the shortcode to an image tag' do
        expect(subject).to include('Beep <img rel="emoji" draggable="false" width="16" height="16" class="emojione custom-emoji" alt=":coolcat:"')
      end
    end

    context 'when given text with adjacent emoji shortcodes' do
      let!(:second_emoji) { Fabricate(:custom_emoji, shortcode: '_x4') }
      let!(:third_emoji) { Fabricate(:custom_emoji, shortcode: '_1') }
      let(:emojis) { [emoji, second_emoji, third_emoji] }
      let(:text) { preformat_text(':coolcat::_x4::_1:') }

      it 'converts each shortcode to an image tag' do
        expect(subject).to include('alt=":coolcat:"')
        expect(subject).to include('alt=":_x4:"')
        expect(subject).to include('alt=":_1:"')
      end
    end

    context 'when given time-like and boundary text' do
      let!(:time_emoji) { Fabricate(:custom_emoji, shortcode: '00') }
      let(:emojis) { [time_emoji] }
      let(:text) { preformat_text('10:00:00 cc:00:dd c_:00:d_ ｃｃ:00:ｄｄ') }

      it 'uses only the permitted left boundary' do
        expect(subject).to include('10:00:00 cc:00:dd c_:00:d_ ｃｃ<img')
        expect(subject.scan('alt=":00:"').size).to eq(1)
      end
    end

    context 'when given text with an emoji shortcode at the end' do
      let(:text) { preformat_text('Beep boop :coolcat:') }

      it 'converts the shortcode to an image tag' do
        expect(subject).to include('boop <img rel="emoji" draggable="false" width="16" height="16" class="emojione custom-emoji" alt=":coolcat:"')
      end
    end
  end
end
