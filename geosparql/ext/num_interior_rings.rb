require 'rdf'
require 'sparql'
require 'rgeo'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"numInteriorRing")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  if thegeom.is_a?(RGeo::Feature::Polygon)
    RDF::Literal(thegeom.num_interior_rings,datatype: "http://www.w3.org/2001/XMLSchema#integer")
  end
  raise TypeError, "Argument must be Polygon"
end