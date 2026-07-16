require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"isCollection")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  RDF::Literal(thegeom.is_a?(RGeo::Feature::GeometryCollection),datatype: "http://www.w3.org/2001/XMLSchema#boolean")
end

