#============================================================================================
#
# (c) 2006-2026 Greg Willits. All rights reserved.
#
#============================================================================================

# Paths to this site's layouts, partial folders and asset folders, so views don't hard-code
# them. Each site keeps its own copy in app/models/paths, because the paths vary from site to site.
class SitePaths

  attr_accessor :layouts, :panels,
                :images, :controls, :downloads,
                :identity


  #============================================================================================
  #
  #! - Public API
  #! -
  #============================================================================================


  def initialize
    @layouts   = 'layouts/'
    @panels    = '_panels/'

    @images    = '/assets/images/'
    @identity  = '/assets/images/identity/'
    @controls  = '/assets/images/controls/'
    @downloads = '/assets/downloads/'

    # app-specific to Embark (none yet)
  end
end
