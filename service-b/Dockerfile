# Build Stage
FROM gradle:9.5.1-jdk17 AS builder

WORKDIR /app

COPY . .

RUN ./gradlew clean build -x test


# Runtime Stage
FROM eclipse-temurin:17-jre

WORKDIR /app

COPY --from=builder /app/build/libs/*.jar app.jar

EXPOSE 8081

ENTRYPOINT ["java", "-jar", "app.jar"]