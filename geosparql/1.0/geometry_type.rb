require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI("http://www.opengis.net/def/function/geosparql/geometryType")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  RDF::Literal(thegeom.geometry_type.to_s,datatype: "http://www.w3.org/2001/XMLSchema#string")
end