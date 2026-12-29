# frozen_string_literal: true

module Solace
  # Class representing a Solana Ed25519 Public Key
  #
  # This class provides utility methods for encoding, decoding, and validating public keys.
  #
  # @example
  #   # Initialize a public key from a 32-byte array
  #   pubkey = Solace::PublicKey.new(public_key_bytes)
  #
  #   # Get the address representation of the public key
  #   pubkey.to_base58
  #   pubkey.address
  #
  # @since 0.0.1
  class PublicKey
    include Solace::Utils::PDA

    # The length of a Solana public key in bytes
    LENGTH = 32

    # The maximum seed value for a Program Derived Address
    MAX_BUMP_SEED = 255

    # The marker for a Program Derived Address
    PDA_MARKER = 'ProgramDerivedAddress'

    # The bytes of the public key
    #
    # @return [Array<u8>] The bytes of the public key
    attr_reader :bytes

    # Initialize with a 32-byte array or string
    #
    # @example
    #   pubkey = Solace::PubKey.new(bytes)
    #
    # @param bytes [String, Array<Integer>] 32-byte array or string
    # @raise [ArgumentError] If the public key bytes length isn't 32 long
    # @return [PublicKey]
    def initialize(bytes)
      raise ArgumentError, "Public key must be #{LENGTH} bytes" unless bytes.length == LENGTH

      @bytes = bytes.freeze
    end

    # Return the base58 representation of the public key
    #
    # @example
    #   pubkey_str = instance.to_base58
    #
    # @return [String]
    # @since 0.0.1
    def to_base58
      Solace::Utils::Codecs.bytes_to_base58(@bytes)
    end

    # String representation (base58)
    #
    # @example
    #   pubkey_str = instance.to_s
    #
    # @return [String]
    # @since 0.0.8
    alias to_s to_base58

    # Return the address of the public key
    #
    # @example
    #   pubkey_str = instance.address
    #
    # @return [String]
    # @since 0.0.8
    alias address to_base58

    # Compare two public keys for equality
    #
    # @example
    #   pubkey1 == pubkey2
    #
    # @param other [PublicKey]
    # @return [Boolean]
    # @since 0.0.1
    def ==(other)
      other.is_a?(Solace::PublicKey) && other.bytes == bytes
    end

    # Return the public key as a byte array
    #
    # @example
    #   pubkey_bytes = instance.to_bytes
    #
    # @return [Array<Integer>]
    # @since 0.0.1
    def to_bytes
      @bytes.dup
    end

    class << self
      # Create a public key instance from a base58 address
      #
      # @example
      #   pubkey = Solace::PublicKey.from_address(address)
      #
      # @param address [String] The base58 address of the public key
      # @return [PublicKey] The public key instance
      # @raise [ArgumentError] If the address is not a valid base58 string
      #
      # @since 0.0.6
      def from_address(address)
        new(Solace::Utils::Codecs.base58_to_bytes(address))
      end

      # Encode an optional public key as an Option<publicKey>: a zero byte for
      # none, or a one byte followed by the 32 bytes of the key
      #
      # @example
      #   Solace::PublicKey.option_bytes(nil)     # => [0]
      #   Solace::PublicKey.option_bytes(address) # => [1, ...] (33 bytes)
      #
      # @param address [#to_s, PublicKey, nil] The public key in any representation, or nil
      # @return [Array<Integer>] The bytes of the encoded option
      # @raise [ArgumentError] If the address is not a 32-byte public key
      #
      # @since 0.1.10
      def option_bytes(address)
        return [0] if address.nil?

        [1] + from_address(address.to_s).to_bytes
      end
    end
  end
end
