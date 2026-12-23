# OAuth2 integration design

## Redmine integration points

Redmine 5.1 and 6.0 load `email_delivery` from `config/configuration.yml` and pass
its values to Action Mailer. Keep `delivery_method: :smtp` and the normal mail
delivery path. Add XOAUTH2 as an SMTP authentication mechanism so Redmine's
existing notifications and test email continue to use Action Mailer.

Incoming email is a separate IMAP path. Keep its configuration independent from
SMTP, but share token acquisition and SASL payload construction where practical.

## Providers

- Gmail: refresh-token grant against Google's token endpoint; use `smtp.gmail.com`
  / `imap.gmail.com` and the `https://mail.google.com/` OAuth scope at consent
  time.
- Microsoft: client-credentials grant against the tenant token endpoint; use
  `smtp.office365.com` / `outlook.office365.com` and the Outlook `.default`
  resource scope. Tenant-side Exchange permissions and mailbox authorization
  are still required.

## Compatibility and security

- Preserve existing `:plain`, `:login`, and unauthenticated SMTP behavior.
- Do not pass an already Base64-encoded XOAUTH2 string to `Net::IMAP#authenticate`;
  pass the raw SASL identity and bearer token and let Net::IMAP encode it.
- Redmine symbolises nested `email_delivery` keys, while custom top-level YAML
  sections retain string keys. Configuration access must accept either key type.
- Do not print access tokens, refresh tokens, or client secrets in errors/logs.
- Keep dependencies to Ruby standard libraries unless a dependency is bundled
  and supported across Redmine 5.x and 6.x.

## Review references

- Redmine configuration loader, 5.1: `lib/redmine/configuration.rb` on the
  `5.1-stable` branch.
- Redmine configuration loader, 6.0: `lib/redmine/configuration.rb` on the
  `6.0-stable` branch.
- Redmine SMTP settings remain under `email_delivery.smtp_settings`.
