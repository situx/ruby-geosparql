require 'rdf'
require 'sparql'
require 'rgeo'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"maxM")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  bbox=RGeo::Cartesian::BoundingBox.create_from_geometry(thegeom)
  RDF::Literal(bbox.max_m.to_s,datatype: "http://www.w3.org/2001/XMLSchema#double")
end