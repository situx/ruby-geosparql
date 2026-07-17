require 'rdf'
require 'sparql'
require_relative '../utils/geoutils'

SPARQL::Algebra::Expression.register_extension(RDF::URI(LiteralUtils::GEOFEXT+"isClosed")) do |literal|
  raise TypeError, "Argument must be an RDF Literal" unless literal.literal?
  thegeom, thegeomsrs=LiteralUtils::process_literal_type_to_geom(literal.value, literal.datatype)
  result=false
  case thegeom
  when RGeo::Feature::LineString
    return RDF::Literal(thegeom.closed?,datatype: "http://www.w3.org/2001/XMLSchema#boolean")
  when RGeo::Feature::Polygon
    return false unless thegeom.exterior_ring.closed?
    thegeom.num_interior_rings.times.all? do |i|
      unless thegeom.interior_ring_n(i).closed?
        return RDF::Literal(false,datatype: "http://www.w3.org/2001/XMLSchema#boolean")
      end
    end
    return RDF::Literal(true,datatype: "http://www.w3.org/2001/XMLSchema#boolean")
  end
  RDF::Literal(false,datatype: "http://www.w3.org/2001/XMLSchema#boolean")
end


