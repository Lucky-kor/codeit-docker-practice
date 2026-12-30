# 단일 단계 예시 (비활성) — 먼저 호스트에서 ./gradlew bootJar로 JAR를 만들어 둔다.
# 아래 COPY의 파일명은 build.gradle의 version이 바뀌면 함께 수정해야 한다.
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

# 1단계 — JDK 17로 소스를 빌드한다. builder는 다음 단계에서 참조할 이름이다.
# ./gradlew를 호출하므로 실제 Gradle 버전은 gradle-wrapper.properties에서 정한다.
FROM gradle:9.9-jdk17 AS builder
WORKDIR /build

# 소스보다 Wrapper와 빌드 설정을 먼저 복사한다. 이 파일들이 그대로면
# 소스만 바꿔 다시 빌드할 때 아래 RUN까지의 Docker 캐시를 재사용할 수 있다.
COPY gradlew gradlew
COPY gradle gradle
COPY settings.gradle settings.gradle
COPY build.gradle build.gradle
# 아직 소스가 없어 build가 실패할 수 있다. dependencies로 의존성 해석도 미리 시도한다.
# 두 명령의 실패를 || true로 무시하므로 이 단계의 성공만으로는 빌드 성공을 판단할 수 없다.
RUN ./gradlew --no-daemon build -x test || true \
 && ./gradlew --no-daemon dependencies || true

# Java 코드와 프로필별 YAML을 함께 복사한다. 이후 작업 경로는 /build다.
COPY src ./src
# clean으로 이전 산출물을 지우고 bootJar로 실행 가능한 JAR를 만든다.
# -x test는 테스트를 제외한다. 이 명령이 실패하면 이미지 빌드도 중단된다.
RUN ./gradlew --no-daemon clean bootJar -x test

# 2단계 — 새 이미지에서 시작하므로 첫 단계의 소스와 Gradle 캐시는 포함되지 않는다.
FROM eclipse-temurin:17-jre
WORKDIR /app
# 작업 경로 /build 아래의 Gradle 출력 폴더가 build/libs다. JAR 한 개를 /app/app.jar로 복사한다.
COPY --from=builder /build/build/libs/*.jar app.jar
# 앱이 사용할 포트를 표시한다. 호스트에 공개할 포트는 Compose의 ports에서 지정한다.
EXPOSE 8080
# JVM이 컨테이너의 자원 제한을 인식하고 가용 메모리의 75%를 최대 힙 산정에 사용한다.
# 힙 외에도 스레드 스택 등에서 메모리를 사용한다.
ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"
# 셸이 JAVA_OPTS를 펼친 뒤 exec로 셸을 Java 프로세스로 교체해 종료 신호를 직접 받게 한다.
ENTRYPOINT ["sh", "-lc", "exec java $JAVA_OPTS -jar app.jar"]