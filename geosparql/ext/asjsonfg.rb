require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"asJSONFG")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  if literal.datatype == LiteralUtils::JSONFGLiteral
    return literal
  end
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  LiteralUtils::process_geom_to_literal(thegeom,LiteralUtils::JSONFGLiteral)
end