class_name CustomerCatalog
extends RefCounted
## This file loads every customer definition from Data/Customers
### should not be touching this file to add/change customer data

const CUSTOMERS_DIR := "res://Data/Customers"

## Returns { id: CustomerData } for every valid customer resource in dir_path.
static func load_all(dir_path: String = CUSTOMERS_DIR) -> Dictionary[String, CustomerData]:
	var customers: Dictionary[String, CustomerData] = {}

	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_error("CustomerCatalog: cannot open '%s' (does the folder exist?)" % dir_path)
		return customers

	var file_names: Array[String] = []
	for file_name in dir.get_files():
		if file_name.get_extension() in ["tres", "res"]:
			file_names.append(file_name)
	file_names.sort()

	for file_name in file_names:
		var path := dir_path.path_join(file_name)

		var resource := ResourceLoader.load(path)
		if not resource is CustomerData:
			push_error("CustomerCatalog: %s is not a CustomerData resource, skipping" % path)
			continue
		
		
		#some checks to make sure the fields given for each customer are valid
		var customer: CustomerData = resource
		if customer.id.is_empty():
			push_error("CustomerCatalog: %s has no id, skipping" % path)
			continue
		if customer.money_given < 0:
			push_error("CustomerCatalog: %s has negative money_given, skipping" % path)
			continue
		if customer.level_requirement < 1:
			push_error("CustomerCatalog: %s has level_requirement below 1, skipping" % path)
			continue
		if customers.has(customer.id):
			push_error("CustomerCatalog: duplicate customer id '%s' in %s, skipping" % [customer.id, path])
			continue

		customers[customer.id] = customer # Add customer to the dict

	return customers
