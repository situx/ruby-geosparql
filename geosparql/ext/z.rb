require 'rdf'
require 'sparql'
require 'rgeo'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"Z")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  if thegeom.geometry_type.to_s=="Point"
    RDF::Literal(thegeom.z,datatype: "http://www.w3.org/2001/XMLSchema#double")
  else
    raise TypeError, "Argument must represent a point geometry" unless literal.literal?
  end
end