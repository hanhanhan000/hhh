# ============================
# Stage 1: Build with Maven
# ============================
FROM maven:3.8.7-amazoncorretto-8 AS build

WORKDIR /app

# 1. Copy pom.xml first (leverage Docker layer cache)
COPY pom.xml ./

# 2. Copy source code & web resources
COPY TakeOutSystem ./TakeOutSystem

# 3. Build WAR (skip tests because no test framework configured)
RUN mvn clean package -DskipTests

# ============================
# Stage 2: Tomcat Runtime
# ============================
FROM tomcat:9.0.73-jdk8-temurin-jammy

# Remove default webapps
RUN rm -rf /usr/local/tomcat/webapps/*

# Deploy WAR as ROOT (app accessible at /)
COPY --from=build /app/target/TakeOutSystem-1.0.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

CMD ["catalina.sh", "run"]
