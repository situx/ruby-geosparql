require 'rdf'
require 'sparql'
require 'rgeo'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOF+"numPoints")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  thenumber=-1
  case thegeom
  when RGeo::Feature::LineString
    thenumber=geom.num_points
  when RGeo::Feature::Polygon
    thenumber=geom.exterior_ring.num_points
  when RGeo::Feature::Point
    thenumber=1
  when RGeo::Feature::MultiPoint
    thenumber=geom.num_geometries
  end
  RDF::Literal(thenumber,datatype: "http://www.w3.org/2001/XMLSchema#double")
end