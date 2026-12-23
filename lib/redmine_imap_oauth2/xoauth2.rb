require 'base64'

module RedmineImapOauth2
  class Xoauth2
    def self.build(email, token)
      "user=#{email}\x01auth=Bearer #{token}\x01\x01"
    end

    def self.encode(email, token)
      Base64.strict_encode64(build(email, token))
    end
  end
end
