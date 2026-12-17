# ==============================================================================
# Stage 1: Build the WAR package with Maven and Eclipse Temurin Java 21
# ==============================================================================
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Download Maven dependencies first for cleaner layer caching
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Copy application source (local db.properties is excluded via .dockerignore)
COPY src ./src
RUN mvn -B clean package -DskipTests

# ==============================================================================
# Stage 2: Run on Apache Tomcat 10.1 with Java 21
# ==============================================================================
FROM tomcat:10.1-jdk21

# Clear default Tomcat apps and deploy our WAR as ROOT.war at "/"
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app/target/MysuruTourismHub.war /usr/local/tomcat/webapps/ROOT.war

# Configure Tomcat's HTTP Connector port using a system property so Railway's
# dynamic PORT environment variable is respected at container startup
RUN sed -i 's/Connector port="8080"/Connector port="${tomcat.http.port}"/' /usr/local/tomcat/conf/server.xml

EXPOSE 8080

CMD ["sh", "-c", "export CATALINA_OPTS=\"$CATALINA_OPTS -Dtomcat.http.port=${PORT:-8080}\" && exec catalina.sh run"]
