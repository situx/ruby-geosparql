require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"startPoint")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  thepoint=nil
  case thegeom.geometry_type.type_name
  when "Point"
    thepoint=thegeom
  when "LineString", "LinearRing"
    thepoint=thegeom.point_n(0)
  when "Polygon"
    thepoint=thegeom.exterior_ring.point_n(0)
  when "MultiPoint", "MultiLineString", "MultiPolygon", "GeometryCollection"
    thepoint=first_point(thegeom.geometry_n(0))
  end
  LiteralUtils::process_geom_to_literal(thepoint,literal.datatype)
end