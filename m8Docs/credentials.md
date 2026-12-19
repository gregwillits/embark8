# Credentials

Secrets (passwords, API keys, `secret_key_base`) are kept in Rails encrypted credentials, never in the
source. Each environment has its own encrypted file and its own key:

| Environment | Encrypted file (in git)                   | Key (never in git)                   |
|-------------|-------------------------------------------|--------------------------------------|
| development | `config/credentials/development.yml.enc`  | `config/credentials/development.key` |
| production  | `config/credentials/production.yml.enc`   | `config/credentials/production.key`  |
| test        | none (mail uses `:test`, no secrets needed) |                                    |

There is no shared `config/credentials.yml.enc` or `config/master.key`. Rails reads the file for the
current environment, and falls back to the shared one only when that file is missing.

`.gitignore` holds `/config/credentials/*.key`, so no key is ever committed. Back up each key in a
password manager (for example, the macOS Passwords app). Without the key, its file can't be read.


## Editing

```
EDITOR="bbedit --wait --resume" bin/rails credentials:edit --environment development
```

Rails decrypts the file to a temporary copy, opens it in the editor, and encrypts it again when the
editor's window closes. `--wait` makes the command wait for that. Any editor that can wait works
(`nano`, `code --wait`).

To check that an environment reads its file, without showing the values:

```
bin/rails runner 'p Rails.application.credentials.config.keys'
```

In code, read a value with `Rails.application.credentials.dig(:smtp, :password)`. It returns nil when
the value is missing.


## Production

The template ships with no production credentials, on purpose. `config.require_master_key = true` in
`config/environments/production.rb` makes the app refuse to boot without them, so a copy can't be
deployed by accident with blank secrets.

Production credentials must contain:

```yaml
secret_key_base: '<output of bin/rails secret>'

smtp:
  address: 'smtp.example.com'
  port: 587                                # optional, 587 is the default
  user_name: '<SMTP login>'
  password: '<SMTP password>'
  from: 'Example Site <no-reply@example.com>'   # must be a sender the SMTP service has verified
```

Development writes emails to files in `tmp/mails/` instead of sending them (previews are at
`/rails/mailers`). To send real email from development, set `delivery_method = :smtp` in
`config/environments/development.rb` and add the same `smtp:` keys to the development credentials
(no `secret_key_base` needed). Quote values in single quotes:
inside them everything is literal, except that a `'` is written twice (`''`).
`config/environments/development.rb` and `production.rb` read the `smtp:` keys, and `ApplicationMailer`
reads `from:`. Emails are only sent when `ALLOW_MAILERS` is true (`config/initializers/application.rb`).

On the server the key comes from `config/credentials/production.key` or `ENV["RAILS_MASTER_KEY"]`.
`.kamal/secrets` reads `config/credentials/production.key` into `RAILS_MASTER_KEY`.


## Starting a new site from this template

The copy must not reuse the template's keys.

1. Delete everything in `config/credentials/`.
2. `bin/rails credentials:edit --environment development`, and add the development values.
3. `bin/rails credentials:edit --environment production`, and add `secret_key_base` and the production
   values.
4. Back up both new keys.
