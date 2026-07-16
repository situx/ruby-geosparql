require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"endPoint")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  thepoint=nil
  case thegeom.geometry_type.type_name
  when "Point"
    thepoint=thegeom
  when "LineString", "LinearRing"
    thepoint=thegeom.point_n(thegeom.num_points - 1)
  when "Polygon"
    ring = thegeom.exterior_ring
    thepoint=ring.point_n(ring.num_points - 1)
  when "MultiPoint"
    thepoint=thegeom.geometry_n(thegeom.num_geometries - 1)
  when "MultiLineString"
    line = thegeom.geometry_n(thegeom.num_geometries - 1)
    thepoint=line.point_n(line.num_points - 1)
  when "MultiPolygon"
    poly = thegeom.geometry_n(thegeom.num_geometries - 1)
    ring = poly.exterior_ring
    thepoint=ring.point_n(ring.num_points - 1)
  end
  LiteralUtils::process_geom_to_literal(thepoint,literal.datatype)
end