class_name CatCatalog
extends RefCounted
## this loads every cat definition from res://Data/Cats/

const CATS_DIR := "res://Data/Cats"


## Returns dict in the key-value format: { id: CatData } for every cat in the path
static func load_all(dir_path: String = CATS_DIR) -> Dictionary[String, CatData]:
	var cats: Dictionary[String, CatData] = {}

	var dir := DirAccess.open(dir_path)
	if dir == null: #Check if path exists 
		push_error("CatCatalog: cannot open '%s' (does the folder exist?)" % dir_path)
		return cats

	var file_names: Array[String] = []
	for file_name in dir.get_files():
		if file_name.get_extension() in ["tres", "res"]:
			file_names.append(file_name)
	file_names.sort()

	for file_name in file_names:
		var path := dir_path.path_join(file_name)

		var resource := ResourceLoader.load(path)
		if not resource is CatData:
			push_error("CatCatalog: %s is not a CatData resource, skipping" % path)
			continue

		var cat: CatData = resource
		if cat.id.is_empty():
			push_error("CatCatalog: %s has no id, skipping" % path)
			continue
		if cat.money_per_second < 0.0:
			push_error("CatCatalog: %s has negative money_per_second, skipping" % path)
			continue
		if cats.has(cat.id):
			push_error("CatCatalog: duplicate cat id '%s' in %s, skipping" % [cat.id, path])
			continue

		cats[cat.id] = cat

	return cats
