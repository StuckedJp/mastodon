# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CustomEmoji, :attachment_processing do
  describe '#search' do
    subject { described_class.search(search_term) }

    let(:custom_emoji) { Fabricate(:custom_emoji, shortcode: shortcode) }

    context 'when shortcode is exact' do
      let(:shortcode) { 'blobpats' }
      let(:search_term) { 'blobpats' }

      it 'finds emoji' do
        expect(subject).to include(custom_emoji)
      end
    end

    context 'when shortcode is partial' do
      let(:shortcode) { 'blobpats' }
      let(:search_term) { 'blob' }

      it 'finds emoji' do
        expect(subject).to include(custom_emoji)
      end
    end
  end

  describe '#local?' do
    subject { custom_emoji.local? }

    let(:custom_emoji) { Fabricate(:custom_emoji, domain: domain) }

    context 'when domain is nil' do
      let(:domain) { nil }

      it 'returns true' do
        expect(subject).to be true
      end
    end

    context 'when domain is present' do
      let(:domain) { 'example.com' }

      it 'returns false' do
        expect(subject).to be false
      end
    end
  end

  describe '#object_type' do
    it 'returns :emoji' do
      custom_emoji = Fabricate(:custom_emoji)
      expect(custom_emoji.object_type).to be :emoji
    end
  end

  describe '.from_text' do
    subject { described_class.from_text(text, nil) }

    let!(:emojo) { Fabricate(:custom_emoji, shortcode: 'coolcat') }

    context 'with plain text' do
      let(:text) { 'Hello :coolcat:' }

      it 'returns records used via shortcodes in text' do
        expect(subject).to include(emojo)
      end
    end

    context 'with html' do
      let(:text) { '<p>Hello :coolcat:</p>' }

      it 'returns records used via shortcodes in text' do
        expect(subject).to include(emojo)
      end
    end

    context 'with a full-width character next to a shortcode' do
      let(:text) { 'あ:coolcat:' }

      it 'returns records used via shortcodes in text' do
        expect(subject).to include(emojo)
      end
    end

    context 'with adjacent shortcodes' do
      let!(:skeb) { Fabricate(:custom_emoji, shortcode: 'skeb') }
      let!(:x4) { Fabricate(:custom_emoji, shortcode: '_x4') }
      let!(:one) { Fabricate(:custom_emoji, shortcode: '_1') }
      let(:text) { ':skeb::_x4::_1:' }

      it 'returns each shortcode as a separate record' do
        expect(subject).to contain_exactly(skeb, x4, one)
      end
    end

    context 'with shortcodes next to ASCII and time-like text' do
      let!(:skeb) { Fabricate(:custom_emoji, shortcode: 'skeb') }
      let!(:x4) { Fabricate(:custom_emoji, shortcode: '_x4') }
      let!(:one) { Fabricate(:custom_emoji, shortcode: '_1') }
      let!(:hello) { Fabricate(:custom_emoji, shortcode: 'shinonomekuu_hello') }
      let!(:time_emojo) { Fabricate(:custom_emoji, shortcode: '00') }

      it 'returns shortcodes while excluding time-like substrings' do
        expect(described_class.from_text('テスト:skeb::_x4::_1: :shinonomekuu_hello:', nil)).to contain_exactly(skeb, x4, one, hello)
        expect(described_class.from_text('tes_t:skeb:', nil)).to contain_exactly(skeb)
        expect(described_class.from_text('09:skeb:', nil)).to contain_exactly(skeb)
        expect(described_class.from_text(':skeb:test_t', nil)).to contain_exactly(skeb)
        expect(described_class.from_text(':skeb:09', nil)).to contain_exactly(skeb)
        expect(described_class.from_text('4:00:0', nil)).to be_empty
        expect(described_class.from_text('10:00:00', nil)).to be_empty
        expect(described_class.from_text('cc:00:dd', nil)).to be_empty
        expect(described_class.from_text('c_:00:d_', nil)).to be_empty
        expect(described_class.from_text('ｃｃ:00:ｄｄ', nil)).to contain_exactly(time_emojo)
      end
    end
  end

  describe 'Normalizations' do
    describe 'domain' do
      it { is_expected.to normalize(:domain).from('  www.mastodon.host   ').to('www.mastodon.host') }
      it { is_expected.to normalize(:domain).from('wWw.MaStOdOn.CoM').to('www.mastodon.com') }
      it { is_expected.to normalize(:domain).from(nil).to(nil) }
    end
  end

  describe 'Validations' do
    subject { Fabricate.build :custom_emoji }

    it { is_expected.to validate_uniqueness_of(:shortcode).scoped_to(:domain) }
    it { is_expected.to validate_length_of(:shortcode).is_at_least(described_class::MINIMUM_SHORTCODE_SIZE).is_at_most(described_class::MAX_SHORTCODE_SIZE) }
    it { is_expected.to allow_values('cats').for(:shortcode) }
    it { is_expected.to_not allow_values('@#$@#$', 'X').for(:shortcode) }

    context 'when remote' do
      subject { Fabricate.build :custom_emoji, domain: 'host.example' }

      it { is_expected.to validate_length_of(:shortcode).is_at_most(described_class::MAX_FEDERATED_SHORTCODE_SIZE) }
    end
  end
end
