extends RefCounted
## Renderer-only azimuthal-equidistant frame. Geographic scalars stay doubles
## until subtraction of the origin; only the final local vector is float32.
const RADIUS_KM=6371.0088
const PROJECTION_LON=13.5
const PROJECTION_LAT=41.5
var origin_lon:float
var origin_lat:float
var origin_revision:int
var label:String
var origin_projected_km:PackedFloat64Array

func _init(lon=13.5,lat=41.5,revision=0,name="campaign-local"):
	assert(is_finite(lon) and is_finite(lat) and abs(lon)<=180. and abs(lat)<=90.)
	origin_lon=lon;origin_lat=lat;origin_revision=revision;label=name
	origin_projected_km=project_precise(lon,lat)
static func project_precise(lon:float,lat:float)->PackedFloat64Array:
	var phi=deg_to_rad(lat);var phi0=deg_to_rad(PROJECTION_LAT);var dl=deg_to_rad(lon-PROJECTION_LON)
	var c=acos(clampf(sin(phi0)*sin(phi)+cos(phi0)*cos(phi)*cos(dl),-1.,1.))
	var k=1. if c<1e-10 else c/sin(c)
	return PackedFloat64Array([RADIUS_KM*k*cos(phi)*sin(dl),-RADIUS_KM*k*(cos(phi0)*sin(phi)-sin(phi0)*cos(phi)*cos(dl))])
static func unproject_precise(east:float,south:float)->Dictionary:
	var north=-south;var rho=sqrt(east*east+north*north)
	if rho<1e-8:return {"lon":PROJECTION_LON,"lat":PROJECTION_LAT}
	var c=rho/RADIUS_KM;var phi0=deg_to_rad(PROJECTION_LAT)
	var lat=asin(clampf(cos(c)*sin(phi0)+north*sin(c)*cos(phi0)/rho,-1.,1.))
	var lon=deg_to_rad(PROJECTION_LON)+atan2(east*sin(c),rho*cos(phi0)*cos(c)-north*sin(phi0)*sin(c))
	return {"lon":rad_to_deg(lon),"lat":rad_to_deg(lat)}
func geo_to_local(lon:float,lat:float,elevation_metres=0.)->Vector3:
	var p=project_precise(lon,lat)
	return Vector3((p[0]-origin_projected_km[0])*1000.,elevation_metres,(p[1]-origin_projected_km[1])*1000.)
func local_to_geo(point:Vector3)->Dictionary:
	return unproject_precise(origin_projected_km[0]+float(point.x)*.001,origin_projected_km[1]+float(point.z)*.001)
func legacy_to_local(point_km:Vector3)->Vector3:
	return Vector3((float(point_km.x)-origin_projected_km[0])*1000.,point_km.y*1000.,(float(point_km.z)-origin_projected_km[1])*1000.)
func local_to_legacy(point_m:Vector3)->Vector3:
	return Vector3(origin_projected_km[0]+float(point_m.x)*.001,point_m.y*.001,origin_projected_km[1]+float(point_m.z)*.001)
func rebased(lon:float,lat:float):return get_script().new(lon,lat,origin_revision+1,label)
func frame_id()->String:return "%s@%.12f,%.12f#%d"%[label,origin_lon,origin_lat,origin_revision]
func snapshot()->Dictionary:
	return {"id":frame_id(),"units":"metres","originLonLat":[origin_lon,origin_lat],"originRevision":origin_revision,"projectionOriginLonLat":[PROJECTION_LON,PROJECTION_LAT]}
