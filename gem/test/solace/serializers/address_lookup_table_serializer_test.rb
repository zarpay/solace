# frozen_string_literal: true

require 'test_helper'

describe Solace::Serializers::AddressLookupTableSerializer do
  let(:account) { '2VFAhjXBhMuEbmcTtjYXAZX4oVPhr3im7yb8RmaBofU6' }

  let(:table) do
    Solace::AddressLookupTable.new.tap do |table|
      table.account          = account
      table.writable_indexes = [1, 2]
      table.readonly_indexes = [3]
    end
  end

  describe '#call' do
    it 'writes the 32-byte account followed by the indexes' do
      assert_equal(
        Solace::Utils::Codecs.base58_to_bytes(account) + [2, 1, 2] + [1, 3],
        Base64.decode64(Solace::Serializers::AddressLookupTableSerializer.new(table).call).bytes
      )
    end

    it 'refuses an account that is not 32 bytes' do
      # Base58 strings that decode to 33 and 31 bytes
      ['z' * 44, '2' * 43].each do |value|
        table.account = value

        assert_raises(ArgumentError) { Solace::Serializers::AddressLookupTableSerializer.new(table).call }
      end
    end
  end
end
