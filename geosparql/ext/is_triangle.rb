require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"isTriangle")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  return RDF::Literal(false,datatype: "http://www.w3.org/2001/XMLSchema#boolean") unless thegeom.is_a?(RGeo::Feature::Polygon)
  return RDF::Literal(false,datatype: "http://www.w3.org/2001/XMLSchema#boolean") unless thegeom.num_interior_rings.zero?
  points = thegeom.exterior_ring.points
  points = points[0...-1] if points.first == points.last
  RDF::Literal(points.size == 3,datatype: "http://www.w3.org/2001/XMLSchema#boolean")
end



