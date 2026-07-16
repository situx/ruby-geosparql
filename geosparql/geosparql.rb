# Find the directory this file lives in, then look inside the 'geosparql' subdirectory
current_dir = File.dirname(__FILE__)
geosparqlext_functions = File.join(current_dir, 'ext', '*.rb')
geosparql10_functions = File.join(current_dir, '1.0', '*.rb')
geosparql11_functions = File.join(current_dir, '1.1', '*.rb')
geosparql_utils = File.join(current_dir, 'utils', '*.rb')


# Dynamically require all .rb files inside lib/sparql/extensions/geosparql/
Dir.glob(geosparql10_functions).each do |file|
  require_relative file
end

Dir.glob(geosparql11_functions).each do |file|
  require_relative file
end

Dir.glob(geosparqlext_functions).each do |file|
  require_relative file
end

Dir.glob(geosparql_utils).each do |file|
  require_relative file
end