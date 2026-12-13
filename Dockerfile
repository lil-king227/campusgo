# CampusGo - Campus Event Publishing and Registration System
# Runs the built WAR on Tomcat 11 with Java 21, the same versions as the
# Eclipse project at home.
FROM tomcat:11-jre21-temurin-noble

# keep the JVM inside the memory the free plan gives the service
ENV JAVA_OPTS="-Xmx300m -Xms128m"

# By default Tomcat writes application errors to a file inside the
# container (logs/localhost.<date>.log) and only startup messages to the
# console, so a servlet exception never reaches the hosting dashboard.
# This replaces the logging settings with a console-only version, so
# everything - exceptions included - is visible in the platform's logs.
RUN printf '%s\n' \
    'handlers = java.util.logging.ConsoleHandler' \
    '.handlers = java.util.logging.ConsoleHandler' \
    'java.util.logging.ConsoleHandler.level = FINE' \
    'java.util.logging.ConsoleHandler.formatter = org.apache.juli.OneLineFormatter' \
    > /usr/local/tomcat/conf/logging.properties

# remove Tomcat's own example pages
RUN rm -rf /usr/local/tomcat/webapps/*

# ROOT.war makes the application answer at / instead of /campusgo
COPY campusgo.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
