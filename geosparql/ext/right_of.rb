require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"rightOf")) do |literal, literal2|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal? and literal2.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  thegeom2, thegeomsrs2=LiteralUtils::process_literal_type_to_geom(literal2.value, literal2.datatype)
  bb1=RGeo::Cartesian::BoundingBox.create_from_geometry(thegeom)
  bb2=RGeo::Cartesian::BoundingBox.create_from_geometry(thegeom2)
  RDF::Literal(bb1.min_x > bb2.max_x,datatype: "http://www.w3.org/2001/XMLSchema#boolean")
end