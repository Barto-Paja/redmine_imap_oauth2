require 'json'
require 'net/http'
require 'uri'

module RedmineImapOauth2
  class OAuthToken
    def self.fetch(cfg)
      provider = value(cfg, :provider).to_s.downcase
      case provider
      when 'microsoft', 'microsoft365', 'office365'
        microsoft_token(cfg)
      when 'gmail', 'google'
        google_token(cfg)
      else
        raise ArgumentError, "Unsupported OAuth2 mail provider: #{provider.inspect}"
      end
    end

    def self.microsoft_token(cfg)
      tenant_id = required(cfg, :tenant_id)
      uri = URI("https://login.microsoftonline.com/#{URI.encode_www_form_component(tenant_id)}/oauth2/v2.0/token")
      request_token(uri, {
        grant_type: 'client_credentials',
        client_id: required(cfg, :client_id),
        client_secret: required(cfg, :client_secret),
        scope: value(cfg, :scope) || 'https://outlook.office365.com/.default'
      })
    end

    def self.google_token(cfg)
      uri = URI(value(cfg, :token_url) || 'https://oauth2.googleapis.com/token')
      request_token(uri, {
        grant_type: 'refresh_token',
        client_id: required(cfg, :client_id),
        client_secret: required(cfg, :client_secret),
        refresh_token: required(cfg, :refresh_token)
      })
    end

    def self.request_token(uri, form)
      raise ArgumentError, 'OAuth2 token endpoints must use HTTPS' unless uri.scheme == 'https' && uri.host

      request = Net::HTTP::Post.new(uri.request_uri)
      request.set_form_data(form)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https',
                                 open_timeout: 10, read_timeout: 20) do |http|
        http.request(request)
      end
      body = JSON.parse(response.body)
      unless response.is_a?(Net::HTTPSuccess) && body.is_a?(Hash) && body['access_token']
        error = body['error'] if body.is_a?(Hash)
        raise "OAuth2 token request failed#{error ? ": #{error}" : ''} (HTTP #{response.code})"
      end
      body['access_token']
    rescue JSON::ParserError
      raise "OAuth2 token endpoint returned an invalid response (HTTP #{response.code})"
    end

    def self.required(cfg, key)
      value(cfg, key).tap do |setting|
        raise ArgumentError, "Missing OAuth2 setting: #{key}" if setting.nil? || setting.to_s.empty?
      end
    end

    def self.value(cfg, key)
      return unless cfg.respond_to?(:[])
      cfg[key.to_s] || cfg[key.to_sym]
    end
  end
end
