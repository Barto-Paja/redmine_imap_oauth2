require 'net/imap'
require 'net/smtp'
require 'redmine_imap_oauth2/ms_token'
require 'redmine_imap_oauth2/xoauth2'

module RedmineImapOauth2
  module SmtpExtensions
    def check_auth_args(type, *args, **kwargs)
      return if type.to_s.casecmp('xoauth2').zero?
      super
    end

    def authenticate(user, secret, authtype = DEFAULT_AUTH_TYPE)
      return RedmineImapOauth2::SmtpAuthenticator.new(self).authenticate(user) if authtype.to_s.casecmp('xoauth2').zero?
      super
    end
  end

  class SmtpAuthenticator
    def initialize(smtp)
      @smtp = smtp
    end

    def authenticate(username)
      config = Redmine::Configuration['mail_oauth2']
      token = OAuthToken.fetch(config || {})
      payload = Xoauth2.encode(username, token)
      response = @smtp.get_response("AUTH XOAUTH2 #{payload}")
      response = @smtp.get_response('') if response.continue?
      raise Net::SMTPAuthenticationError, response.message unless response.status == '235'
      response
    end
  end

  module ImapExtensions
    OAUTH2_PASSWORD = '__OAUTH2__'.freeze

    def login(user, password)
      return super unless password == OAUTH2_PASSWORD

      settings = Redmine::Configuration['imap_oauth2'] || Redmine::Configuration['mail_oauth2'] || {}
      token = OAuthToken.fetch(settings)
      authenticate('XOAUTH2', user, token)
    end
  end
end

Net::SMTP.prepend(RedmineImapOauth2::SmtpExtensions) unless
  Net::SMTP.ancestors.include?(RedmineImapOauth2::SmtpExtensions)

Net::IMAP.prepend(RedmineImapOauth2::ImapExtensions) unless
  Net::IMAP.ancestors.include?(RedmineImapOauth2::ImapExtensions)
