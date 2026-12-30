## 1) 베이스 이미지 선택 (OpenJDK 17)
#FROM eclipse-temurin:17-jdk
#
## 2) 작업 디렉토리 설정
#WORKDIR /app
#
## 3) 애플리케이션 파일 복사
#COPY build/libs/codeit-docker-practice-0.0.1-SNAPSHOT.jar app.jar
#
## 4) 포트 노출 (Spring Boot 기본 포트)
#EXPOSE 8080
#
## 5) 컨테이너 실행 시 명령어 지정
#ENTRYPOINT ["java", "-jar", "app.jar"]

# 빌드 단계: 도구/캐시 전용
FROM gradle:9.9-jdk17 AS builder
WORKDIR /build

# 1) 변경 빈도 낮은 Gradle 메타만 먼저 복사 → 의존성 캐시 적중률↑
COPY gradlew gradlew
COPY gradle gradle
COPY settings.gradle settings.gradle
COPY build.gradle build.gradle
RUN ./gradlew --no-daemon build -x test || true \
 && ./gradlew --no-daemon dependencies || true

# 2) 소스는 나중에 복사 → 코드 변경에도 의존성 재다운로드 방지
COPY src ./src
RUN ./gradlew --no-daemon clean bootJar -x test

# 실행 단계: 경량 런타임만 포함
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=builder /build/build/libs/*.jar app.jar
EXPOSE 8080
ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"
ENTRYPOINT ["sh", "-lc", "exec java $JAVA_OPTS -jar app.jar"]