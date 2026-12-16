SELECT VERSION() AS mysql_version;

SHOW GLOBAL VARIABLES LIKE 'local_infile';

SHOW VARIABLES LIKE 'secure_file_priv';

SELECT
    @@character_set_server AS server_character_set,
    @@collation_server AS server_collation;