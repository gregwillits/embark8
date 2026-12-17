# Embark 8

A quickly "ported" version of Embark 6, but targeted for Rails 8.0.x and Ruby 3.4.x.

All my custom libraries that were gems for Rails 3 & 4 were de-gemified for Embark 6 in order to quickly create a couple new web sites.

That pattern has been maintained for Embark 8.

The custom logic code is mostly in /lib/gw_gems (a misnomer from the past), and the config for everything is in /config/initializers/application.rb.

All this should be re-gemified, and the whole PrivilegedUser and StandardAdmin "thing" desperately needs to be turned into a Rails engine.

But alas, there's never time or commercial value in doing these things.

So, it's very under-documented, but that's where we are.

-- gw (May 2025)
