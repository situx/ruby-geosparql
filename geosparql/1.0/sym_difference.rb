require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOF+"symDifference")) do |literal, literal2|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal? and literal2.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  thegeom2, thegeomsrs2=LiteralUtils::process_literal_type_to_geom(literal2.value, literal2.datatype)
  LiteralUtils::process_geom_to_literal(thegeom.sym_difference(thegeom2),literal.datatype)
end