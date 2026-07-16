require 'rdf'
require 'sparql'
require 'rgeo'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOF+"numGeometries")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  if thegeom.is_a?(RGeo::Feature::GeometryCollection)
    return RDF::Literal(thegeom.num_geometries,datatype: "http://www.w3.org/2001/XMLSchema#integer")
  end
  RDF::Literal(1,datatype: "http://www.w3.org/2001/XMLSchema#integer")
end