# ==========================================
# Етап 1: Збирання (Builder stage)
# ==========================================
FROM maven:3.9.6-eclipse-temurin-17 AS builder

# Робоча директорія всередині контейнера
WORKDIR /app

# Крок 1: копіюємо ТІЛЬКИ pom.xml (щоб Docker закешував шар із залежностями)
COPY pom.xml .

# Крок 2: завантажуємо залежності
RUN mvn dependency:go-offline -B

# Крок 3: копіюємо вихідний код і збираємо проєкт
COPY src ./src
RUN mvn clean package -DskipTests

# ==========================================
# Етап 2: Виконання (Runtime stage)
# ==========================================
FROM eclipse-temurin:17-jre-alpine

# Зв'язок образу з репозиторієм GitHub (для GHCR)
LABEL org.opencontainers.image.source="https://github.com/naagarajii/gitops-manifests"

WORKDIR /app

# БЕЗПЕКА: непривілейований користувач (не root)
RUN addgroup -S springgroup && adduser -S springuser -G springgroup
USER springuser:springgroup

# Копіюємо готовий .jar з Етапу 1
COPY --from=builder /app/target/*.jar app.jar

# Порт застосунку (документаційний характер)
EXPOSE 8080

# Точка входу
ENTRYPOINT ["java", "-jar", "app.jar"]
