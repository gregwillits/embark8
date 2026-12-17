# app/models/paths/ groups the site's path and asset-path models. It is collapsed so the folder
# adds no namespace: app/models/paths/site_paths.rb defines SitePaths, not Paths::SitePaths.
Rails.autoloaders.main.collapse(Rails.root.join("app/models/paths"))
