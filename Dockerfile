# ---------- Stage 1: build the JAR ----------
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

# Cache dependencies first (faster rebuilds)
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

# Copy source and build (tests are skipped; they run locally in Eclipse)
COPY src ./src
RUN mvn -B clean package -DskipTests

# ---------- Stage 2: run the app ----------
FROM eclipse-temurin:17-jre
WORKDIR /app

# Run as a non-root user
RUN useradd --system --create-home spring
COPY --from=build /app/target/*.jar app.jar
USER spring

# "prod" profile reads the database settings from environment variables
ENV SPRING_PROFILES_ACTIVE=prod
# Keep memory small enough for Render's free 512 MB instance
ENV JAVA_OPTS="-Xmx350m -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -Xss512k"

# Render sets PORT automatically; the app reads it (default 8080)
EXPOSE 8080
ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar app.jar"]
