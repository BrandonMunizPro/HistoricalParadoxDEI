extends "res://tools/native-numidia-east-shore-controls.gd"
## Independently fetch each interpolation corner from its original source tile,
## including a cell spanning adjacent original point-lattice crops.
func original_relief(geo,layers):
	var step=layers[0].meta.pixelStepLonLat;var west=INF;var north=-INF
	for layer in layers:west=minf(west,layer.meta.firstSampleLonLat[0]);north=maxf(north,layer.meta.firstSampleLonLat[1])
	var px=(geo.lon-west)/step[0];var py=(geo.lat-north)/step[1];var x=floori(px);var y=floori(py);var u=px-x;var v=py-y;var values=[]
	for offset in [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
		var lon=west+(x+offset.x)*step[0];var lat=north+(y+offset.y)*step[1];var value=NAN
		for layer in layers:
			var m=layer.meta;var sx=(lon-m.firstSampleLonLat[0])/step[0];var sy=(lat-m.firstSampleLonLat[1])/step[1];var ix=roundi(sx);var iy=roundi(sy)
			if ix>=0 and iy>=0 and ix<int(m.width) and iy<int(m.height) and absf(sx-ix)<.00001 and absf(sy-iy)<.00001:value=layer.values[iy*int(m.width)+ix];break
		if not is_finite(value):return NAN
		values.append(value)
	return 1.5*lerpf(lerpf(values[0],values[1],u),lerpf(values[2],values[3],u),v)
