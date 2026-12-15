# Accept signatures issued before the Rails 7 key derivation change.
Rails.application.config.after_initialize do |app|
  dispatch = app.config.action_dispatch
  legacy_keys = ActiveSupport::KeyGenerator.new(
    app.secret_key_base, iterations: 1000, hash_digest_class: OpenSSL::Digest::SHA1
  )

  signed_key = legacy_keys.generate_key(dispatch.signed_cookie_salt)
  encrypted_key = legacy_keys.generate_key(
    dispatch.authenticated_encrypted_cookie_salt, ActiveSupport::MessageEncryptor.key_len
  )

  dispatch.cookies_rotations.rotate :signed, signed_key
  dispatch.cookies_rotations.rotate :encrypted, encrypted_key

  # Owner links use signed GlobalIDs and have no expiration date.
  SignedGlobalID.verifier.rotate(legacy_keys.generate_key('signed_global_ids'))
end
