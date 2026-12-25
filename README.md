# EV Fleet Intelligence

Peer-to-peer EV charging platform for discovering nearby charging stations, managing availability, and booking charging time through Flutter apps and a Spring Boot API.

[![Java 21](https://img.shields.io/badge/Java-21-ED8B00?logo=openjdk&logoColor=white)](https://www.java.com/)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.1.1-6DB33F?logo=springboot&logoColor=white)](https://spring.io/projects/spring-boot)
[![Spring Security](https://img.shields.io/badge/Spring%20Security-JWT-6DB33F?logo=springsecurity&logoColor=white)](https://spring.io/projects/spring-security)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Flyway](https://img.shields.io/badge/Flyway-Migrations-CC0200)](https://flywaydb.org/)
[![Flutter](https://img.shields.io/badge/Flutter-Mobile-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![AWS](https://img.shields.io/badge/AWS-Cloud-232F3E?logo=amazonaws&logoColor=white)](https://aws.amazon.com/)
[![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-CI%2FCD-2088FF?logo=githubactions&logoColor=white)](https://github.com/features/actions)

## Architecture and key metrics

The `mobile/charging_provider` and `mobile/vehicle_user` Flutter apps call the Java 21 / Spring Boot REST API in `backend/`. The API uses PostgreSQL, with Amazon Cognito for authentication.

| Area | Implementation |
|---|---|
| API | 38 REST endpoints across 7 controllers |
| Authentication and authorization | Cognito access-token JWT validation; profile roles and resource ownership enforced by the API |
| Persistence | 7 JPA entities: users, vehicles, charging stations, availability, bookings, sessions, and station images |
| Schema | 3 Flyway migrations |
| Station images | Backend provides an optional presigned S3 PUT URL endpoint for direct-to-S3 uploads and a separate endpoint for image metadata. The mobile apps do not currently integrate this flow; S3 requires bucket and AWS configuration. |

Request flow: Flutter app → Spring Security → controller and service → JPA repository → PostgreSQL. Cognito issues access tokens; the API validates them and derives the caller identity from the token.

## CI/CD

The workflows run on pushes to `main` that change their corresponding project paths, and can also be started manually.

- **Backend — [`backend-aws.yml`](./.github/workflows/backend-aws.yml):** uses Java 21, runs `mvn clean package` with the test profile, then uploads the built JAR to the configured S3 bucket.
- **Mobile — [`mobile-flutter.yml`](./.github/workflows/mobile-flutter.yml):** builds both `charging_provider` and `vehicle_user` in a matrix. Each app produces a release APK and AAB; the four artifacts are attached to a GitHub Release.

The EC2/ECR deployment procedure is documented in the [AWS runbook](./AWS_DEPLOYMENT_GUIDE.md); it is **not** performed by the active workflows above.

## Run locally

### Backend

Requirements: Java 21 and PostgreSQL. Create a local database named `evfleetdb`, then from the repository root run:

```powershell
$env:DB_URL = "jdbc:postgresql://localhost:5432/evfleetdb"
$env:DB_USERNAME = "postgres"
$env:DB_PASSWORD = "<local-password>"
$env:COGNITO_ENABLED = "true"
$env:COGNITO_ISSUER_URI = "https://cognito-idp.<region>.amazonaws.com/<user-pool-id>"
Set-Location .\backend
.\mvnw.cmd spring-boot:run
```

Use a Cognito user pool for authenticated API calls. The backend defaults to Cognito disabled for local development; set `COGNITO_ENABLED=true` and the issuer as shown to validate Cognito tokens. The health endpoint is `http://localhost:8080/actuator/health`.

Run backend tests with `.\mvnw.cmd test` from `backend`.

### Mobile

Requirements: Flutter SDK and Android SDK. Choose either app directory and fetch its dependencies:

```powershell
Set-Location .\mobile\charging_provider
# Or: Set-Location .\mobile\vehicle_user
flutter pub get
```

For an Android emulator, start the app with the local API address and your Cognito app configuration:

```powershell
flutter run `
  --dart-define="API_BASE_URL=http://10.0.2.2:8080" `
  --dart-define="AWS_REGION=<region>" `
  --dart-define="COGNITO_USER_POOL_ID=<user-pool-id>" `
  --dart-define="COGNITO_APP_CLIENT_ID=<app-client-id>"
```

For a physical device, replace `10.0.2.2` with the development machine's LAN IP. Run `flutter analyze` and `flutter test` from the selected app directory.

## Project documentation

- [API reference](./docs/API.md)
- [Architecture details](./docs/ARCHITECTURE.md)
- [Backend setup and operations](./backend/README.md)
- [Flutter and Android setup](./FLUTTER_ANDROID_SETUP.md)
- [AWS deployment runbook](./AWS_DEPLOYMENT_GUIDE.md)
- [Project audit](./PROJECT_AUDIT.md)
