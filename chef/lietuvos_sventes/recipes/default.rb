#
# Cookbook:: lietuvos_sventes
# Recipe:: default
#
# Installs the Lithuanian public holiday and memorial day list as JSON and CSV files.

dir = node['lietuvos_sventes']['dir']

directory dir do
  recursive true
end

%w(lietuvos-sventes.json lietuvos-sventes.csv).each do |f|
  cookbook_file ::File.join(dir, f) do
    source f
    mode '0644' unless platform_family?('windows')
  end
end
