# frozen_string_literal: true

require 'json'
require 'yaml'
require 'rgeo'
require 'rgeo-kml'
class LiteralUtils

  GEOF = "http://www.opengis.net/def/function/geosparql/"
  GEOFEXT = "http://www.opengis.net/def/function/geosparql/ext/"
  GEOFPREFIX = "geof:"
  GEOFEXTPREFIX = "geofext:"
  GEO = "http://www.opengis.net/ont/geosparql#"
  CRS84URI = "http://www.opengis.net/def/crs/OGC/1.3/CRS84"
  WKTLiteral = "http://www.opengis.net/ont/geosparql#wktLiteral"
  GMLLiteral = "http://www.opengis.net/ont/geosparql#gmlLiteral"
  GPXLiteral = "http://www.opengis.net/ont/geosparql#gpxLiteral"
  KMLLiteral = "http://www.opengis.net/ont/geosparql#kmlLiteral"
  DGGSLiteral = "http://www.opengis.net/ont/geosparql#dggsLiteral"
  JSONFGLiteral = "http://www.opengis.net/ont/geosparql#jsonfgLiteral"
  GEOJSONLiteral = "http://www.opengis.net/ont/geosparql#geoJSONLiteral"
  GEOCODELiteral="http://www.opengis.net/ont/geosparql#geocodeLiteral"
  GEOYAMLLiteral = "http://www.opengis.net/ont/geosparql#geoYAMLLiteral"
  PLYLiteral = "http://www.opengis.net/ont/geosparql#plyLiteral"
  OBJLiteral = "http://www.opengis.net/ont/geosparql#objLiteral"
  GLTFLiteral = "http://www.opengis.net/ont/geosparql#gltfLiteral"
  SVGLiteral = "http://www.opengis.net/ont/geosparql#svgLiteral"
  WKBLiteral = "http://www.opengis.net/ont/geosparql#wkbLiteral"
  XYZLiteral = "http://www.opengis.net/ont/geosparql#xyzLiteral"
  CRS84_URI = "http://www.opengis.net/def/crs/OGC/1.3/CRS84"

  SupportedLiteralTypes= %w[http://www.opengis.net/ont/geosparql#wktLiteral http://www.opengis.net/ont/geosparql#gmlLiteral http://www.opengis.net/ont/geosparql#gpxLiteral http://www.opengis.net/ont/geosparql#kmlLiteral http://www.opengis.net/ont/geosparql#dggsLiteral http://www.opengis.net/ont/geosparql#jsonfgLiteral http://www.opengis.net/ont/geosparql#geoJSONLiteral http://www.opengis.net/ont/geosparql#geocodeLiteral http://www.opengis.net/ont/geosparql#geoYAMLLiteral http://www.opengis.net/ont/geosparql#plyLiteral http://www.opengis.net/ont/geosparql#objLiteral http://www.opengis.net/ont/geosparql#gltfLiteral http://www.opengis.net/ont/geosparql#svgLiteral http://www.opengis.net/ont/geosparql#wkbLiteral http://www.opengis.net/ont/geosparql#xyzLiteral]

  def self.set_srid(geo, srid)
    return nil if geo.nil?
    #factory = RGeo::Geos.factory(
    #  native_interface: :ffi,
    #  srid:srid.to_i
    #)
    factory = RGeo::Cartesian.preferred_factory(srid: srid.to_i,has_z_coordinate: true)
    RGeo::Feature.cast(geo, factory: factory)
  end

  # Helper to decode GeoJSON strings into RGeo Geometries
  def self.decode_geojson(geojson_string)
    parsed = JSON.parse(geojson_string)
    decoded = RGeo::GeoJSON.decode(parsed)
    # RGeo::GeoJSON.decode can return a Feature; if so, extract its geometry
    decoded.respond_to?(:geometry) ? decoded.geometry : decoded
  end

  # Helper to cleanly parse WKT string using RGeo's WKText feature
  def self.parse_wkt_string(wkt_string, srid = 4326)
    #factory = RGeo::Geos.factory(
    #  native_interface: :ffi,
    #  srid:srid.to_i
    #)
    factory = RGeo::Cartesian.preferred_factory(srid: srid.to_i,has_z_coordinate: true)

    parser = RGeo::WKRep::WKTParser.new(factory,support_ewkt: true)

    parser.parse(wkt_string)

  end

  # Helper to cleanly parse WKB using RGeo's WKB feature
  def self.parse_wkb_string(wkb_string, srid = 4326)
    #factory = RGeo::Geos.factory(
    #  native_interface: :ffi,
    #  srid:srid.to_i
    #)
    factory = RGeo::Cartesian.preferred_factory(srid: srid.to_i,has_z_coordinate: true)
    parser = RGeo::WKB::Parser.new(factory)
    parser.parse(wkb_string)
  end

  def self.process_literal_type_to_geom(literal, datatype = nil, create_3d = false, normsrs = nil)
    if !literal.is_a?(RDF::Literal) && datatype.nil?
      puts literal.to_s
      raise ArgumentError, "The #{literal} is not a literal!"
    end
    raise TypeError, "Argument must be of a supported Literal Type" unless LiteralUtils::SupportedLiteralTypes.include?datatype

    dtype = datatype.nil? ? literal.datatype.to_s : datatype.to_s
    lstring = literal.to_s.strip

    # Default factory for parsing operations
    default_factory = RGeo::Cartesian.preferred_factory(srid: 4326)

    case dtype
    when WKTLiteral
      if lstring.start_with?("<")
        idx_gt = lstring.index(">")
        srsuri = lstring[0...idx_gt].gsub("<", "").gsub(">", "")
        gstring = lstring[(idx_gt + 1)..-1].strip

        idx_slash = srsuri.rindex("/")
        srid = idx_slash ? srsuri[(idx_slash + 1)..-1] : srsuri

        if srid =~ /\A\d+\z/ # Check if numeric
          geo = parse_wkt_string(gstring, srid.to_i)
        else
          geo = parse_wkt_string(gstring, 4326)
        end

        #if !normsrs.nil?
        #  geo = Transformers.transform_to_srs(geo, srsuri, normsrs.to_s)
        #  srsuri = normsrs
        #end

        return [geo, srsuri]
      else
        geo = parse_wkt_string(lstring.to_s, 4326)
        srsuri = LiteralUtils::CRS84_URI

        #if !normsrs.nil?
        #  geo = Transformers.transform_to_srs(geo, CRS84_URI, normsrs.to_s)
        #  srsuri = normsrs
        #end

        return [geo, srsuri]
      end

    when WKBLiteral
      geo = parse_wkb_string(lstring, 4326)
      srsuri = LiteralUtils::CRS84_URI
      #if !normsrs.nil?
      #  geo = Transformers.transform_to_srs(geo, CRS84_URI, normsrs.to_s)
      #  srsuri = normsrs
      #end

      return [geo, srsuri]

    when GEOJSONLiteral
      geo = decode_geojson(lstring)
      geo = set_srid(geo, 4326)
      srsuri = LiteralUtils::CRS84_URI

      #if !normsrs.nil?
      #  geo = Transformers.transform_to_srs(geo, CRS84_URI, normsrs.to_s)
      #  srsuri = normsrs
      #end

      return [geo, srsuri]

    when GEOYAMLLiteral
      geo = decode_geojson(lstring)
      geo = set_srid(geo, 4326)
      srsuri = LiteralUtils::CRS84_URI

      #if !normsrs.nil?
      #  geo = Transformers.transform_to_srs(geo, CRS84_URI, normsrs.to_s)
      #  srsuri = normsrs
      #end

      return [YAML.dump(geo).to_s, srsuri]

    when JSONFGLiteral
      geo = decode_geojson(lstring)
      geo = set_srid(geo, 4326)
      srsuri = LiteralUtils::CRS84_URI

      #if !normsrs.nil?
      #  geo = Transformers.transform_to_srs(geo, CRS84_URI, normsrs.to_s)
      #  srsuri = normsrs
      #end

      return [geo, srsuri]

      end
  end

  def self.process_geom_to_literal(geom, literal_type, the_geom_srs = "")
    ltype = literal_type.to_s

    case ltype
    when WKTLiteral
      srs = the_geom_srs.empty? ? CRS84URI : the_geom_srs
      RDF::Literal.new(
        "<#{srs}> #{geom.as_text}",
        datatype: literal_type
      )

    when GEOJSONLiteral
      geojson = RGeo::GeoJSON.encode(geom).to_json
      RDF::Literal.new(geojson, datatype: literal_type)

    when GEOYAMLLiteral
      geojson = RGeo::GeoJSON.encode(geom).to_json
      yaml = JSON.parse(geojson).to_yaml
      RDF::Literal.new(yaml, datatype: literal_type)

    when GMLLiteral
      # Requires a GeoJSON -> GML converter.
      raise NotImplementedError, "GML serialization not implemented"

    when JSONFGLiteral
      geojson = JSON.parse(RGeo::GeoJSON.encode(geom).to_json)

      geojson["coordRefSys"] = the_geom_srs
      geojson["conformsTo"] = [
        "http://www.opengis.net/spec/json-fg-1/1.0/conf/core",
        "http://www.opengis.net/spec/json-fg-1/1.0/conf/types-schemas"
      ]

      RDF::Literal.new(JSON.generate(geojson), datatype: literal_type)

    when KMLLiteral
      RDF::Literal.new(RGeo::Kml.encode(geom),datatype: literal_type)
    when WKBLiteral
      generator = RGeo::WKRep::WKBGenerator.new(
        hex_format: true,
        type_format: :wkb
      )

      RDF::Literal.new(
        generator.generate(geom),
        datatype: literal_type
      )

    else
      raise ArgumentError, "Unsupported literal type: #{ltype}"
    end
  end
end