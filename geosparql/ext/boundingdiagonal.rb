require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"boundingDiagonal")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  bbox=RGeo::Cartesian::BoundingBox.create_from_geometry(thegeom)
  factory = thegeom.factory
  LiteralUtils::process_geom_to_literal(factory.line_string([factory.point(bbox.min_x,bbox.min_y),factory.point(bbox.max_x,bbox.max_y)]),literal.datatype)
end