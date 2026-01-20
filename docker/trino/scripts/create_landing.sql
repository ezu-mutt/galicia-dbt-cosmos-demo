DROP SCHEMA IF EXISTS hive.landing CASCADE;
CREATE SCHEMA hive.landing
WITH (location = 'file:///opt/data/landing/');

CREATE TABLE IF NOT EXISTS hive.landing.products (
	"data" VARCHAR,
	"_p_year" VARCHAR,
	"_p_month" VARCHAR,
	"_p_day" VARCHAR,
	"_p_hour" VARCHAR
)
WITH (
 	external_location = 'file:///opt/data/landing/datasource/faker/products/',
  	format = 'TEXTFILE',
	partitioned_by = ARRAY['_p_year', '_p_month', '_p_day', '_p_hour']
);

CREATE TABLE IF NOT EXISTS hive.landing.purchases (
	"data" VARCHAR,
	"_p_year" VARCHAR,
	"_p_month" VARCHAR,
	"_p_day" VARCHAR,
	"_p_hour" VARCHAR
)
WITH (
 	external_location = 'file:///opt/data/landing/datasource/faker/purchases/',
  	format = 'TEXTFILE',
	partitioned_by = ARRAY['_p_year', '_p_month', '_p_day', '_p_hour']
);

CREATE TABLE IF NOT EXISTS hive.landing.users (
	"data" VARCHAR,
	"_p_year" VARCHAR,
	"_p_month" VARCHAR,
	"_p_day" VARCHAR,
	"_p_hour" VARCHAR
)
WITH (
 	external_location = 'file:///opt/data/landing/datasource/faker/users/',
  	format = 'TEXTFILE',
	partitioned_by = ARRAY['_p_year', '_p_month', '_p_day', '_p_hour']
);

USE hive.landing;
CALL system.sync_partition_metadata('landing', 'products', 'ADD');
CALL system.sync_partition_metadata('landing', 'purchases', 'ADD');
CALL system.sync_partition_metadata('landing', 'users', 'ADD');
