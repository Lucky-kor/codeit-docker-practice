# Spring Boot와 PostgreSQL로 배우는 Docker Compose

같은 `POST /messages` 요청을 보내도 로컬에서는 H2에, Compose에서는 PostgreSQL에 저장할 수 있습니다. 이 예제의 목표는 **Java 코드를 그대로 두고 실행 환경에 따라 저장소가 바뀌는 과정**을 설명할 수 있게 되는 것입니다.

먼저 `/hello`로 앱에 요청이 도달하는지 확인하고, 다음에는 `/messages`로 저장한 내용을 PostgreSQL에서 직접 찾아봅니다. 두 결과를 비교하면 HTTP 응답을 받는 것과 원하는 DB에 저장되는 것을 구분할 수 있습니다.

> **실습 전 주의** · 두 프로필 모두 `ddl-auto: create`입니다. 앱이 시작될 때 Hibernate가 매핑된 테이블을 삭제하고 다시 만듭니다. Docker 볼륨을 유지해도 앱을 재시작하면 기존 메시지가 사라질 수 있습니다. `prod`에는 실습 전용 DB만 연결하세요.

## 추천 학습 순서

| 순서 | 열어 볼 파일 | 중점적으로 볼 부분 |
| --- | --- | --- |
| 1 | [HelloController.java](src/main/java/com/codeit/codeitdockerpractice/HelloController.java) → [MessageController.java](src/main/java/com/codeit/codeitdockerpractice/message/controller/MessageController.java) | 어떤 요청이 DB를 사용하나요? 응답을 바로 만드는 경로와 서비스에 처리를 맡기는 경로를 비교합니다. |
| 2 | [MessageService.java](src/main/java/com/codeit/codeitdockerpractice/message/service/MessageService.java) → [MessageRepository.java](src/main/java/com/codeit/codeitdockerpractice/message/repository/MessageRepository.java) → [Message.java](src/main/java/com/codeit/codeitdockerpractice/message/entiry/Message.java) | `save()`로 전달한 내용이 어느 테이블에 들어가는지 `@Table`에서 찾습니다. DB 주소가 Java 코드에 없는 이유를 다음 단계에서 확인합니다. |
| 3 | [application.yml](src/main/resources/application.yml) → [application-dev.yml](src/main/resources/application-dev.yml) → [application-prod.yml](src/main/resources/application-prod.yml) | 기본 프로필을 찾고 두 파일의 `datasource.url`, `ddl-auto`, `show-sql`을 나란히 비교합니다. [build.gradle](build.gradle)에서 두 DB 드라이버도 확인합니다. |
| 4 | [Dockerfile](Dockerfile) | 맨 위의 주석은 호스트에서 JAR를 미리 만드는 방식입니다. 실제로 실행되는 두 `FROM`을 찾아 `bootJar` 결과물이 `COPY --from=builder`를 거쳐 `/app/app.jar`가 되는 과정을 따라갑니다. |
| 5 | 프로젝트 루트의 `.env` → [docker-compose.yml](docker-compose.yml) → [application-prod.yml](src/main/resources/application-prod.yml) | `SPRING_PROFILE`과 `POSTGRES_DB`가 각각 어떤 이름과 값으로 앱에 전달되는지 확인합니다. 마지막으로 두 서비스가 공유하는 `backend` 네트워크를 찾습니다. |

### 설정값 하나를 끝까지 따라가기

예를 들어 `.env`에 `POSTGRES_DB=practice`를 쓰면 Compose는 이 값을 두 곳에 사용합니다.

1. `postgres` 컨테이너는 빈 볼륨을 처음 초기화할 때 `practice` DB를 만듭니다.
2. `app` 컨테이너는 `DATASOURCE_URL=jdbc:postgresql://postgres:5432/practice`를 받습니다.
3. `SPRING_PROFILE=prod`가 Compose를 거쳐 `SPRING_PROFILES_ACTIVE=prod`로 전달되면 Spring은 `application-prod.yml`의 `spring.datasource.url`에 위 주소를 넣습니다.

| 접속하는 곳 | 목적지 | 사용할 주소 |
| --- | --- | --- |
| 내 PC의 브라우저 | Spring Boot | `http://localhost:8080` |
| 내 PC의 DB 도구 | PostgreSQL | `localhost:15432` |
| 앱 컨테이너 | PostgreSQL | `postgres:5432` |

앱 컨테이너에서 `localhost`는 앱 컨테이너 자신을 가리킵니다. 같은 Compose 네트워크에 있는 DB를 찾을 때는 서비스 이름 `postgres`를 씁니다. `15432:5432`에서 왼쪽 포트만 바꿔도 앱의 JDBC 주소는 그대로입니다.

## 실행하고 확인하기

Docker와 Docker Compose를 준비하고 프로젝트 루트에서 진행합니다. Compose로 실행하면 Dockerfile이 JAR까지 빌드합니다.

### 1. 실습 환경 준비

기존 `.env`가 있으면 그대로 두고 아래 네 항목과 프로필만 확인하세요. 파일이 없다면 아래 예시를 바탕으로 만들고 비밀번호를 직접 정하세요. 실제 비밀번호가 담긴 파일은 커밋하지 마세요.

```dotenv
SPRING_PROFILE=prod
POSTGRES_DB=practice
POSTGRES_USER=practice_user
POSTGRES_PASSWORD=replace_with_a_local_password
```

```sh
docker compose config --quiet
docker compose up -d --build
docker compose ps
docker compose logs --tail=50 app
```

로그에서 활성 프로필이 `prod`인지, `Started CodeitDockerPracticeApplication`이 출력됐는지 확인합니다. `version`이 오래된 항목이라는 경고가 나올 수 있습니다. 최신 Compose는 이 값을 무시합니다.

### 2. HTTP 응답과 메시지 저장 확인

```sh
curl -i http://localhost:8080/hello
curl -i -X POST http://localhost:8080/messages \
  -H 'Content-Type: application/json' \
  -d '{"content":"도커 실습 첫 메시지"}'
curl -i http://localhost:8080/messages
```

순서대로 `200 OK`와 `Hello World`, `201 Created`와 저장된 메시지, `200 OK`와 메시지 배열을 확인합니다. 생성 응답의 `id`, `content`, `createdAt`이 목록에도 있는지 비교하세요.

공통 YAML에 `management` 설정이 있지만 현재 [build.gradle](build.gradle)에는 Actuator 스타터가 없어 이 실습에서는 `/hello`로 응답을 확인합니다.

### 3. PostgreSQL에서 같은 메시지 찾기

```sh
docker compose exec postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT id, content FROM messages ORDER BY id;"'
```

위 명령은 DB 컨테이너 안에서 사용자명과 DB 이름을 읽어 조회합니다. 생성 응답과 같은 ID와 내용이 보이면 앱이 PostgreSQL에 저장한 것입니다.

- **앱이 처음에 DB 연결 오류로 종료됐다면** `docker compose logs postgres`에서 DB 준비 완료를 확인한 뒤 `docker compose up -d app`으로 앱을 다시 시작하세요. `depends_on`은 시작 순서만 정합니다.
- **API는 동작하는데 PostgreSQL에 메시지가 없다면** 앱 시작 로그에서 활성 프로필을 확인하세요. `dev`라면 PostgreSQL 컨테이너가 떠 있어도 앱은 H2를 사용합니다.
- **기존 볼륨에서 인증 오류가 난다면** 처음 DB를 만들 때의 계정과 현재 `.env`를 비교하세요. 기존 DB 계정은 환경변수만 바꿔도 자동으로 갱신되지 않습니다.

### 4. 종료하고 로컬 실행과 비교하기

```sh
docker compose down
```

컨테이너와 네트워크가 제거되고 이름이 있는 볼륨은 남습니다. `down -v`는 볼륨 데이터까지 지우므로 실습 데이터를 모두 버릴 때만 사용하세요.

로컬에 JDK 17이 있다면 같은 포트를 쓰는 Compose 앱을 종료한 뒤 아래 명령으로 실행해 보세요.

```sh
./gradlew bootRun --args='--spring.profiles.active=dev'
```

다른 터미널에서 2단계의 요청을 반복합니다. PostgreSQL 없이 저장과 조회가 되고 콘솔에는 SQL이 출력됩니다. H2는 메모리에 데이터를 보관하므로 `Ctrl+C`로 앱을 종료하면 메시지도 사라집니다.
