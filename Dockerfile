# ---------- Stage 1: Build the Spring Boot jar ----------
FROM maven:3.9.6-eclipse-temurin-17 AS build

WORKDIR /app

# Copy pom.xml and download dependencies first (for caching)
COPY pom.xml .
RUN mvn dependency:go-offline

# Copy the source code
COPY src ./src

# Build the project (skip tests for faster builds)
RUN mvn clean package -DskipTests


# ---------- Stage 2: Run the Spring Boot app ----------
FROM openjdk:17-jdk-slim

WORKDIR /app

# Copy the jar file from the build stage (use wildcard for flexibility)
COPY --from=build /app/target/*.jar app.jar

# Expose port 8080
EXPOSE 8080

# Run the jar
ENTRYPOINT ["java", "-jar", "app.jar"]
