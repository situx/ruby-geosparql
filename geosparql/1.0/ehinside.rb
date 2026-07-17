require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOF+"ehInside")) do |literal, literal2|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal? and literal2.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  thegeom2, thegeomsrs2=LiteralUtils::process_literal_type_to_geom(literal2.value, literal2.datatype)
  RDF::Literal(thegeom.contains?(thegeom2) && !thegeom.touches?(thegeom2),datatype: "http://www.w3.org/2001/XMLSchema#boolean")
end
