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

    context 'when given shortcodes next to ASCII and time-like text' do
      let!(:skeb) { Fabricate(:custom_emoji, shortcode: 'skeb') }
      let!(:x4) { Fabricate(:custom_emoji, shortcode: '_x4') }
      let!(:one) { Fabricate(:custom_emoji, shortcode: '_1') }
      let!(:hello) { Fabricate(:custom_emoji, shortcode: 'shinonomekuu_hello') }
      let!(:time_emoji) { Fabricate(:custom_emoji, shortcode: '00') }
      let(:emojis) { [skeb, x4, one, hello, time_emoji] }
      let(:text) { preformat_text('テスト:skeb::_x4::_1: :shinonomekuu_hello:') }

      it 'converts permitted shortcodes and leaves time-like text unchanged' do
        expect(subject).to include('alt=":skeb:"')
        expect(subject).to include('alt=":_x4:"')
        expect(subject).to include('alt=":_1:"')
        expect(subject).to include('alt=":shinonomekuu_hello:"')
      end

      it 'handles ASCII characters next to shortcodes' do
        aggregate_failures do
          expect(described_class.new(preformat_text('tes_t:skeb:'), emojis).to_s).to include('alt=":skeb:"')
          expect(described_class.new(preformat_text('09:skeb:'), emojis).to_s).to include('alt=":skeb:"')
          expect(described_class.new(preformat_text(':skeb:test_t'), emojis).to_s).to include('alt=":skeb:"')
          expect(described_class.new(preformat_text(':skeb:09'), emojis).to_s).to include('alt=":skeb:"')
        end
      end

      it 'does not convert time-like text' do
        aggregate_failures do
          expect(described_class.new(preformat_text('4:00:0'), emojis).to_s).to_not include('alt=":00:"')
          expect(described_class.new(preformat_text('10:00:00'), emojis).to_s).to_not include('alt=":00:"')
          expect(described_class.new(preformat_text('cc:00:dd'), emojis).to_s).to_not include('alt=":00:"')
          expect(described_class.new(preformat_text('c_:00:d_'), emojis).to_s).to_not include('alt=":00:"')
          expect(described_class.new(preformat_text('ｃｃ:00:ｄｄ'), emojis).to_s).to include('alt=":00:"')
        end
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
