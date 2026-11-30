extends RefCounted
## Evaluates only the keywords used by our checked-in migration schema.
## Unsupported assertion keywords fail closed rather than being silently ignored.
const KEYWORDS=["$schema","$id","title","description","type","const","enum","required","properties","additionalProperties","items","minItems","maxItems","uniqueItems","contains","minLength","pattern","minimum","maximum","exclusiveMinimum","allOf","if","then","else"]
static func matches_type(value,kind):
	match kind:
		"null":return value==null
		"object":return value is Dictionary
		"array":return value is Array
		"string":return value is String
		"boolean":return value is bool
		"number":return (value is float or value is int) and is_finite(value)
		"integer":return (value is float or value is int) and is_finite(value) and value==floor(value)
	return false
static func validate(value,schema,path="$",depth=0):
	var errors=[]
	if depth>64:return [path+": schema nesting limit"]
	if not schema is Dictionary:return [path+": invalid schema"]
	for key in schema:
		if not key in KEYWORDS:errors.append(path+": unsupported schema keyword "+key)
	if schema.has("type"):
		var types=schema.type if schema.type is Array else [schema.type]
		var matched=false
		for kind in types:
			if matches_type(value,kind):matched=true
		if not matched:return errors+[path+": wrong type"]
	if schema.has("const") and value!=schema.const:errors.append(path+": const mismatch")
	if schema.has("enum") and not value in schema.enum:errors.append(path+": enum mismatch")
	if value is Dictionary:
		for key in schema.get("required",[]):
			if not value.has(key):errors.append(path+": missing "+key)
		var properties=schema.get("properties",{})
		for key in value:
			if properties.has(key):errors.append_array(validate(value[key],properties[key],path+"."+key,depth+1))
			elif schema.get("additionalProperties",true)==false:errors.append(path+": unexpected "+key)
	if value is Array:
		if value.size()<schema.get("minItems",0) or value.size()>schema.get("maxItems",2147483647):errors.append(path+": item count")
		var seen=[]
		for index in value.size():
			if schema.get("uniqueItems",false) and value[index] in seen:errors.append(path+": duplicate item")
			seen.append(value[index])
			if schema.has("items"):errors.append_array(validate(value[index],schema.items,path+"["+str(index)+"]",depth+1))
		if schema.has("contains"):
			var found=false
			for item in value:
				if validate(item,schema.contains,path,depth+1).is_empty():found=true
			if not found:errors.append(path+": required contained item missing")
	if value is String:
		if value.length()<schema.get("minLength",0):errors.append(path+": string length")
		if schema.has("pattern"):
			var regex=RegEx.new()
			if regex.compile(schema.pattern)!=OK or regex.search(value)==null:errors.append(path+": string pattern")
	if value is float or value is int:
		if value<schema.get("minimum",-INF) or value>schema.get("maximum",INF) or value<=schema.get("exclusiveMinimum",-INF):errors.append(path+": numeric range")
	for part in schema.get("allOf",[]):errors.append_array(validate(value,part,path,depth+1))
	if schema.has("if"):
		var branch="then" if validate(value,schema["if"],path,depth+1).is_empty() else "else"
		if schema.has(branch):errors.append_array(validate(value,schema[branch],path,depth+1))
	return errors
