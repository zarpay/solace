# frozen_string_literal: true

module Solace
  module Serializers
    # Serializes a Solana address lookup table to a binary format.
    #
    # @since 0.0.2
    class AddressLookupTableSerializer < Solace::Serializers::BaseSerializer
      # @!attribute steps
      #   An ordered list of methods to serialize the address lookup table
      #
      # @return [Array] The steps to serialize the address lookup table
      self.steps = %i[
        encode_account
        encode_writable_indexes
        encode_readonly_indexes
      ]

      # Encodes the account of the address lookup table
      #
      # The BufferLayout is:
      #   - [Account key (32 bytes)]
      #
      # @return [Array<Integer>] The bytes of the encoded account
      # @raise [ArgumentError] If the account is not a 32-byte public key
      def encode_account
        Solace::PublicKey.from_address(record.account).to_bytes
      end

      # Encodes the writable indexes of the address lookup table
      #
      # The BufferLayout is:
      #   - [Number of writable indexes (compact u16)]
      #   - [Writable indexes (variable length u8)]
      #
      # @return [Array<Integer>] The bytes of the encoded writable indexes
      def encode_writable_indexes
        Codecs.encode_compact_u16(record.writable_indexes.size).bytes +
          record.writable_indexes
      end

      # Encodes the readonly indexes of the address lookup table
      #
      # The BufferLayout is:
      #   - [Number of readonly indexes (compact u16)]
      #   - [Readonly indexes (variable length u8)]
      #
      # @return [Array<Integer>] The bytes of the encoded readonly indexes
      def encode_readonly_indexes
        Codecs.encode_compact_u16(record.readonly_indexes.size).bytes +
          record.readonly_indexes
      end
    end
  end
end
