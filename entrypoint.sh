#!/bin/bash
set -e

# Define OpenMRS Application Data Directory
OPENMRS_APP_DATA="/root/.OpenMRS"
mkdir -p "$OPENMRS_APP_DATA"

# Generate openmrs-runtime.properties
cat > "$OPENMRS_APP_DATA/openmrs-runtime.properties" <<EOF
connection.url=${OPENMRS_DB_URL}
connection.username=${OPENMRS_DB_USER}
connection.password=${OPENMRS_DB_PASSWORD}
connection.driver_class=com.mysql.cj.jdbc.Driver
auto.update.database=true
module.allow_web_admin=true
EOF

echo "Generated openmrs-runtime.properties at $OPENMRS_APP_DATA/openmrs-runtime.properties"

# Execute the passed command (usually catalina.sh run)
exec "$@"
