FROM maven:3.9.8-eclipse-temurin-21 AS builder
WORKDIR /workspace
COPY app/backend/pom.xml app/backend/pom.xml
RUN mvn -f app/backend/pom.xml -q -DskipTests dependency:go-offline
COPY app/backend app/backend
RUN mvn -f app/backend/pom.xml -q -DskipTests clean package

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=builder /workspace/app/backend/target/devsecops-backend-0.1.0.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-jar", "/app/app.jar"]
