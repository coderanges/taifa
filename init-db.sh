#!/bin/bash
# Script to initialize database AFTER OpenMRS has created the schema
# Usage: ./init-db.sh

echo "======================================================================="
echo "                 KenyaEMR 3.x Database Initializer"
echo "======================================================================="

DB_CONTAINER=$(docker-compose ps -q db)
if [ -z "$DB_CONTAINER" ]; then
    echo "Error: DB container is not running. Please run 'docker-compose up -d db' first."
    exit 1
fi

echo "Detected DB Container: $DB_CONTAINER"

# Credentials
USER="root"
PASS="test"
DB="openmrs"

EXEC_MYSQL="docker exec -i $DB_CONTAINER mysql -u$USER -p$PASS $DB"

echo "Using Database: $DB"

echo "-----------------------------------------------------------------------"
echo "1. Checking if Schema exists (looking for role_role table)..."
# Check if a core table exists
$EXEC_MYSQL -e "SELECT count(*) FROM role_role;" > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "ERROR: Table 'role_role' not found. OpenMRS has NOT initialized the schema yet."
    echo "Please start the 'openmrs' container and wait for it to complete startup before running this script."
    exit 1
else
    echo "Schema detected. Proceeding..."
fi

echo "-----------------------------------------------------------------------"
echo "2. Applying Concept Dictionary..."
# Note: Concept dump creates tables if they don't exist, drops them if they do.
cat ./dictionary/kenyaemr_FW_concepts_dump-2024-08-29.sql | $EXEC_MYSQL
echo "Done."

echo "-----------------------------------------------------------------------"
echo "3. Updating Drugs..."
cat ./scripts/drugs/drugFW_updated_22_08_2024.sql | $EXEC_MYSQL
echo "Done."

echo "-----------------------------------------------------------------------"
echo "4. Importing Stock..."
cat ./scripts/stock/import_stock_30_08_2024.sql | $EXEC_MYSQL
echo "Done."

echo "-----------------------------------------------------------------------"
echo "5. Cleaning up Roles..."
cat ./scripts/o3roles/roles_cleanup.sql | $EXEC_MYSQL
echo "Done."

echo "-----------------------------------------------------------------------"
echo "6. Applying Global Properties..."
cat ./scripts/global_properties/global_properties.sql | $EXEC_MYSQL
echo "Done."

echo "-----------------------------------------------------------------------"
echo "7. Applying IL Configs..."
cat ./scripts/kenyaemr_il/kenyaemr_il_configs.sql | $EXEC_MYSQL
echo "Done."

echo "-----------------------------------------------------------------------"
echo "8. Applying Address Hierarchy..."
cat ./scripts/address_hierarchy/address_hierarchy.sql | $EXEC_MYSQL
echo "Done."

echo "======================================================================="
echo "Database Initialization Completed Successfully!"
echo "You may now restart the OpenMRS container to ensure all caches are cleared:"
echo "  docker-compose restart openmrs"
echo "======================================================================="
