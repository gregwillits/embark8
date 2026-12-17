# Quick Reference

- Embark 8 Dev Environment
- login user = allow@admin.ws / rR3#mbrk
- mysql = embark / 3mB@rk613mB@rk61


# Install the Essentials

- rbenv
- Ruby 3.x (we started with 3.4.4)
- Rails 8.x (we started 8.0.2)
- mysql2

## Update rbenv

```
% brew update          // gets latest list of packages
% brew install rbenv   // updates the already installed rbenv

// NOTE "upgrade"
% brew upgrade  // updates ALL installed packages
```

# Gems

**Disable Gem Docs**

Stop the gem installers from downloading and building the local docs.

```
% echo "gem: --no-document" > ~/.gemrc
```

**Install bundler**

```
% gem install bundler
```

**Install Rails**

```
% gem install rails
```


# New Rails Project

I left all of the rails defaults except for MySQL

```
% rails new Embark8 -d mysql
```


# Additional Core Gems

Install these gems and add them to <span class="MFileName">Gemfile</span>. These are used by various gw_gems and the  Embark example application.

```ruby
# /Gemfile

gem 'activerecord-session_store'
gem 'acts_as_list'
gem 'kaminari'
```

```
% bundle install
```


# Create database, configure Rails, add core tables & seed data

Not spelling out the details here. It's the usual database stuff:

- create the DB
- configure database.yaml
- add the [ActiveRecord Sessions](#ActiveRecordSessions) (see below)
- create/import the Embark Users and ValueLists tables


<a id="ActiveRecordSessions"></a>
# ActiveRecord Sessions


https://github.com/rails/activerecord-session_store

- rails generate active_record:session_migration
- rake db:migrate

Set session store in config/initializers/session_store.rb:

- create the file if needed

```ruby
# /app/config/initializers/session_store.rb

Rails.application.config.session_store :active_record_store, :key => '_my_app_session'
```


# GW Gems vs /lib

Our Rails 6 projects used <span class="MFileName">/lib</span> to manually load the key files from the old gw_gems. However, Rails 8 has a new auto loader that gags on that.

We have to explicitly tell Rails not to autoload from our GW folders. To make that easier, first we create a single folder at <span class="MFileName">/lib/gw_gems/</span> and consolidate all old gw_gems folders into there.

Then, configure Rails to ignore that folder:

```ruby
# /app/config/application.rb

# Modify this line to include the gw_gems folder
config.autoload_lib(ignore: %w[assets tasks gw_gems])
```

