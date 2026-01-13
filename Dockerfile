FROM tomcat:9.0-jdk11-openjdk-slim

RUN apt-get update && apt-get install -y wget && rm -rf /var/lib/apt/lists/*

# Environment variables
ENV OPENMRS_HOME=/root/.OpenMRS
ENV JAVA_OPTS="-Xmx2g -Xms512m -DOPENMRS_INSTALLATION_SCRIPT_DIRECTORY=/usr/local/tomcat/webapps/openmrs/WEB-INF/view/scripts -DOPENMRS_APPLICATION_DATA_DIRECTORY=$OPENMRS_HOME"

# Download OpenMRS 2.6.0 War
RUN wget https://sourceforge.net/projects/openmrs/files/releases/OpenMRS_Platform_2.6.0/openmrs.war/download -O /usr/local/tomcat/webapps/openmrs.war

# Create OpenMRS Home structure
WORKDIR $OPENMRS_HOME
RUN mkdir -p modules frontend configuration

# Copy necessary files from local context
COPY modules/ ./modules/
COPY frontend/ ./frontend/
COPY configuration/ ./configuration/
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

# Ensure script is executable
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["catalina.sh", "run"]
