# Redmine IMAP OAuth2

Adds OAuth2 authentication for Gmail and Microsoft mail servers while keeping
Redmine's normal SMTP delivery path. Redmine notifications and test email
continue to use `email_delivery` and Action Mailer.

## Requirements

- Redmine 5.x or 6.x
- Ruby and the `net-imap` / `net-smtp` libraries provided by the Redmine runtime
- OAuth2 client credentials configured for the chosen provider

The plugin uses Ruby standard libraries for HTTPS token requests and does not
require the `oauth2` gem.

## Outgoing email (SMTP)

Keep `delivery_method: :smtp` and set `authentication: :xoauth2` in the normal
Redmine `email_delivery.smtp_settings`. Set the password to `__OAUTH2__`; the
plugin fetches an access token when Action Mailer opens the SMTP session.

### Gmail

```yaml
default:
  email_delivery:
    delivery_method: :smtp
    smtp_settings:
      address: smtp.gmail.com
      port: 587
      domain: smtp.gmail.com
      enable_starttls_auto: true
      authentication: :xoauth2
      user_name: redmine@example.com
      password: "__OAUTH2__"

  mail_oauth2:
    provider: google
    client_id: "GOOGLE_CLIENT_ID"
    client_secret: "GOOGLE_CLIENT_SECRET"
    refresh_token: "GOOGLE_REFRESH_TOKEN"
```

The refresh token must have been granted the `https://mail.google.com/` scope.
Store real secrets in a protected configuration file or inject them through
ERB environment variables; do not commit them.

### Microsoft 365

```yaml
default:
  email_delivery:
    delivery_method: :smtp
    smtp_settings:
      address: smtp.office365.com
      port: 587
      domain: example.com
      enable_starttls_auto: true
      authentication: :xoauth2
      user_name: redmine@example.com
      password: "__OAUTH2__"

  mail_oauth2:
    provider: microsoft
    tenant_id: "MICROSOFT_TENANT_ID"
    client_id: "MICROSOFT_CLIENT_ID"
    client_secret: "MICROSOFT_CLIENT_SECRET"
    # Optional; defaults to https://outlook.office365.com/.default
    # scope: https://outlook.office365.com/.default
```

The Microsoft app registration and Exchange Online tenant must grant the
required SMTP application permission and mailbox authorization. Tenant policy
must also allow SMTP AUTH for the mailbox.

## Incoming email (IMAP)

Set the incoming email password to `__OAUTH2__` and configure `imap_oauth2` in
`config/configuration.yml`. The settings use the same provider fields as above.
For example, Gmail uses `provider: google`, its client ID, client secret, and
refresh token. Microsoft uses `provider: microsoft`, tenant ID, client ID, and
client secret. Keep IMAP host, port, TLS, mailbox, and polling options in
Redmine's usual incoming email command/configuration.

OAuth2 credentials for SMTP and IMAP can differ. Configure `mail_oauth2` for
SMTP and `imap_oauth2` for IMAP when separate apps or mailboxes are used.

## Compatibility notes

- Normal SMTP authentication methods remain delegated to Redmine and
  `Net::SMTP` unchanged.
- OAuth2 token values are never written to logs by this plugin.
- The OAuth2 flows currently implemented are Gmail refresh-token and Microsoft
  client-credentials grants.
- Gmail refresh tokens must be created with suitable IMAP/SMTP scopes and
  mailbox access. Microsoft app-only access must be enabled and authorized in
  Exchange Online.
