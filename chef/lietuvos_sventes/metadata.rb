name 'lietuvos_sventes'
maintainer 'Dovanos su vardu'
maintainer_email 'labas@dovanasuvardu.lt'
license 'MIT'
description 'Lithuanian public holidays and memorial days: installs the list as JSON and CSV and offers working day helpers'
version '1.0.0'
chef_version '>= 15.0'
source_url 'https://github.com/ello-lithuania/lietuvos-sventes'
issues_url 'https://github.com/ello-lithuania/lietuvos-sventes/issues'

%w(ubuntu debian redhat centos almalinux rocky amazon fedora mac_os_x windows).each do |os|
  supports os
end
