require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"translate")) do |literal, dx, dy, dz|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  transform = RGeo::Feature::Instance::Transform.new(
    thegeom.factory,
    [1, 0, dx,
     0, 1, dy]
  )
  LiteralUtils::process_geom_to_literal(transform.call(thegeom),literal.datatype)
end

