# frozen_string_literal: true

require_relative '../../test_helper'

describe Solace::Serializers::MessageSerializer do
  describe '#call' do
    describe 'legacy message' do
      let(:msg) { build(:legacy_message, :with_transfer_instruction) }

      before do
        @serialized_msg = Solace::Serializers::MessageSerializer.new(msg).call
      end

      it 'returns a valid binary string' do
        assert @serialized_msg.valid_encoding?
      end

      it 'has the correct structure' do
        assert_operator @serialized_msg.bytesize, :>, 0
      end

      it 'raises if blockhash is missing' do
        msg = build(:legacy_message, :with_transfer_instruction, recent_blockhash: nil)

        assert_raises(RuntimeError) do
          Solace::Serializers::MessageSerializer.new(msg).call
        end
      end
    end

    describe 'versioned message' do
      let(:msg) { build(:versioned_message, :with_transfer_instruction) }

      before do
        @serialized_msg = Solace::Serializers::MessageSerializer.new(msg).call
      end

      it 'returns a valid binary string' do
        assert @serialized_msg.valid_encoding?
      end

      it 'has the correct structure' do
        assert_operator @serialized_msg.bytesize, :>, 0
      end
    end
  end

  describe '#encode_accounts' do
    let(:accounts) { build(:legacy_message, :with_transfer_instruction).accounts }

    it 'writes the count followed by the 32 bytes of each account' do
      msg = build(:legacy_message, accounts: accounts)

      assert_equal(
        [3] + accounts.flat_map { |account| Solace::Utils::Codecs.base58_to_bytes(account) },
        Solace::Serializers::MessageSerializer.new(msg).encode_accounts.flatten
      )
    end

    it 'refuses an account that is not 32 bytes' do
      # Base58 strings that decode to 33 and 31 bytes
      ['z' * 44, '2' * 43].each do |value|
        msg = build(:legacy_message, :with_transfer_instruction, accounts: [accounts.first, value, accounts.last])

        assert_raises(ArgumentError) { Solace::Serializers::MessageSerializer.new(msg).call }
      end
    end
  end

  describe '#encode_recent_blockhash' do
    let(:msg) { build(:legacy_message, :with_transfer_instruction) }

    it 'writes the 32 bytes of the blockhash' do
      assert_equal(
        Solace::Utils::Codecs.base58_to_bytes(msg.recent_blockhash),
        Solace::Serializers::MessageSerializer.new(msg).encode_recent_blockhash
      )
    end

    it 'refuses a blockhash that is not 32 bytes' do
      # Base58 strings that decode to 33 and 31 bytes
      ['z' * 44, '2' * 43].each do |value|
        msg.recent_blockhash = value

        assert_raises(ArgumentError) { Solace::Serializers::MessageSerializer.new(msg).call }
      end
    end
  end
end
