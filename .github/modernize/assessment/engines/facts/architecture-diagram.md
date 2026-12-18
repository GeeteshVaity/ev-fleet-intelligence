# Architecture Diagram

This document describes the code currently in the repository, including how requests, identity, and persisted data move between files and services. The diagrams aggregate related source files for readability; the inventories below name the runtime source files and explain their inputs, outputs, and connections.

## Application Architecture

<!-- mermaid-checked: no \n, no em-dash/en-dash, no {} in labels, subgraphs are id["label"], arrows are -->|"label"|, all subgraphs closed by end, ids unique -->
```mermaid
flowchart TD
    subgraph MobileClients["Mobile clients"]
        ProviderApp["Charging provider Flutter app"]
        VehicleDemo["Vehicle user Flutter starter demo"]
        MobileAuth["Auth repository and Amplify SDK"]
        SecureStore[("Device secure token storage")]
        Riverpod["Riverpod state and feature providers"]
        Dio["Dio API client"]
    end
    subgraph ApiRuntime["Backend API runtime"]
        ApiSecurity["Spring Security JWT validation"]
        Controllers["REST controllers and error handler"]
        Services["Domain services"]
        Platform["PlatformService business rules"]
        Repositories["Spring Data JPA repositories"]
    end
    subgraph PersistentData["Persistence and schema"]
        Database[("PostgreSQL")]
        Flyway["Flyway schema migrations"]
    end
    subgraph ExternalSystems["External identity and object storage"]
        Cognito["Amazon Cognito User Pool"]
        Presigner["Conditional S3 presigner"]
        S3[("Amazon S3 bucket")]
    end

    ProviderApp -->|"screens and user input"| Riverpod
    Riverpod -->|"feature requests"| Dio
    SecureStore -->|"access token read"| Dio
    MobileAuth -->|"sign up sign in verify and reset"| Cognito
    Cognito -->|"access token"| MobileAuth
    MobileAuth -->|"save token after sign in"| SecureStore
    Dio -->|"HTTPS JSON and bearer token"| ApiSecurity
    Cognito -->|"issuer keys and token claims"| ApiSecurity
    ApiSecurity -->|"authorized request"| Controllers
    Controllers -->|"dispatch"| Services
    Services -->|"business rules and ownership checks"| Platform
    Platform -->|"queries and writes"| Repositories
    Repositories -->|"JPA SQL"| Database
    Flyway -->|"versioned schema changes"| Database
    Controllers -->|"request signed image PUT URL"| Services
    Services -->|"presign image upload"| Presigner
    Presigner -->|"signed URL and object key"| Services
    Controllers -->|"JSON responses and upload URL"| Dio
    Dio -->|"direct image byte PUT"| S3
```

### Technology Stack Summary

| Layer | Technology | Version | Purpose |
|---|---|---|---|
| Charging-provider client | Flutter, Dart, Riverpod, GoRouter | Flutter not pinned in package; Dart SDK `^3.13.7` | Provider UI, navigation, and asynchronous feature state |
| Client networking and identity | Dio, Amplify Auth Cognito, Flutter Secure Storage | `pubspec.yaml` constraints | HTTPS JSON calls, Cognito flows, and access-token storage |
| Vehicle-user client | Flutter starter app | Package `1.0.0+1`; Dart SDK `^3.13.7` | Currently only displays and updates a local demo counter; no API integration |
| API runtime | Java, Spring Boot, Spring Web, Spring Security | Java 21, Spring Boot 4.1.1 | REST API, conditional Cognito JWT validation, request handling |
| Business and persistence | Spring Data JPA, Hibernate, PostgreSQL JDBC | Managed by `backend/pom.xml` | Domain operations, ORM persistence, and database access |
| Schema management | Flyway and PostgreSQL migration support | Managed by `backend/pom.xml` | Applies SQL schema migrations |
| Identity | Amazon Cognito User Pool | Configured at runtime | Registration, verification, sign-in, password reset, and JWT issuer |
| Station image storage | AWS SDK S3 and presigner | AWS SDK 2.31.63 | Optional presigned image uploads; activated by S3 configuration |

### Data Storage & External Services

PostgreSQL stores user profiles, vehicles, charging stations, availability windows, bookings, charging sessions, and station-image object keys. Flyway scripts define the database schema; JPA repositories perform application reads and writes. Cognito is the identity provider: the mobile app authenticates directly with Cognito, stores the access token in device secure storage, and sends it to the API, which validates its issuer, signature, expiry, token use, and configured client ID. S3 support is conditional: when enabled and configured, the API issues a short-lived presigned PUT URL and the client uploads image bytes directly to the bucket; the API stores the returned object key in PostgreSQL. The provider client currently does not expose image operations through `ProviderApi`, so that upload path is not connected end to end from the provider workspace. The repository documents deployment separately; deployment topology is not inferred as implemented infrastructure from the source tree.

### Key Architectural Decisions

- The API separates controllers, thin domain services, `PlatformService` business rules, Spring Data repositories, and JPA entities.
- Cognito owns authentication while the backend derives identity from the validated JWT subject and enforces application ownership and role rules.
- The provider client has two potential API paths in source, but the routed workspace uses `DioClient` through `provider_api_providers.dart`; `ApiClient` and `provider_providers.dart` are not on that active route.

## Component Relationships

The left-to-right graph follows a request from the provider UI through its state and HTTP client, then through the API and persistence layers. Cross-cutting security and error handling are shown separately.

<!-- mermaid-checked: no \n, no em-dash/en-dash, no {} in labels, subgraphs are id["label"], arrows are -->|"label"|, all subgraphs closed by end, ids unique -->
```mermaid
flowchart LR
    subgraph ClientComposition["Provider client composition"]
        cMain["main.dart"]
        cApp["ChargingProviderApp"]
        cRouter["GoRouter routes"]
        cScreens["Routed screens and workspace"]
        cRiverpod["Riverpod controllers and providers"]
        cFeatureData["Feature repositories and API services"]
        cProviderApi["ProviderApi"]
        cDio["DioClient"]
        cTokenStore[("SecureStorageService")]
        cAuthRepo["AuthRepository"]
        cCognitoService["CognitoAuthService"]
    end
    subgraph ApiComponents["Spring API components"]
        cSecurity["SecurityConfig"]
        cControllers["Auth User Vehicle Station Booking Session Image controllers"]
        cUseCaseServices["User Vehicle Station Booking Session Image services"]
        cPlatform["PlatformService"]
        cRepositories["Seven Spring Data repositories"]
        cEntities["Seven JPA entity models"]
        cDatabase[("PostgreSQL tables")]
    end
    subgraph CrossCutting["Cross cutting"]
        cErrors["ApiExceptionHandler"]
        cFlyway["V1 V2 V3 Flyway migrations"]
    end

    cMain -->|"starts"| cApp
    cApp -->|"installs routes and theme"| cRouter
    cRouter -->|"builds and guards"| cScreens
    cScreens -->|"reads state and sends actions"| cRiverpod
    cRiverpod -->|"loads profile station and onboarding data"| cFeatureData
    cRiverpod -->|"loads provider stations bookings and sessions"| cProviderApi
    cFeatureData -->|"HTTP through shared client"| cDio
    cProviderApi -->|"HTTP through shared client"| cDio
    cTokenStore -->|"bearer token read"| cDio
    cDio -->|"JSON request and bearer token"| cSecurity
    cRiverpod -->|"auth commands and state"| cAuthRepo
    cAuthRepo -->|"Amplify auth operations"| cCognitoService
    cAuthRepo -->|"persist and clear token"| cTokenStore
    cSecurity -->|"validates and authorizes"| cControllers
    cControllers -->|"JSON response"| cDio
    cControllers -->|"delegates endpoint work"| cUseCaseServices
    cUseCaseServices -->|"calls shared business rules"| cPlatform
    cPlatform -->|"queries and saves"| cRepositories
    cRepositories -->|"maps entities"| cEntities
    cEntities -->|"persisted records"| cDatabase
    cErrors -.->|"normalizes API failures"| cControllers
    cFlyway -->|"creates and constrains schema"| cDatabase
```

### Component Inventory

| Component | Layer | Type | Responsibility |
|---|---|---|---|
| `main.dart`, `app.dart`, `router.dart` | Provider client | Bootstrap, app shell, router | Configure Amplify, Riverpod scope, theme, routes, and protected route checks |
| Auth screens and auth providers | Provider client | UI and state | Collect auth input, call auth controller/repository, and render success or errors |
| `AuthRepository`, `CognitoAuthService` | Provider client | Data/auth service | Call Cognito operations and save or clear the access token |
| Profile and onboarding providers/repositories/services | Provider client | Feature data | Read or update `/api/users/me` and onboarding state |
| Station model, repository, station providers | Provider client | Data model and state | Parse public station responses and provide the station API test screen data |
| `ProviderApi`, `provider_api_providers.dart` | Provider client | API adapter and state | Call provider station, availability, booking, and session endpoints; aggregate bookings across owned stations |
| `DioClient`, `SecureStorageService` | Provider client | Network and local storage | Set base URL/timeouts, attach bearer token, store the token |
| Provider workspace and feature screens | Provider client | Presentation | Display provider flows and invoke providers/API operations where wired |
| `vehicle_user/lib/main.dart` | Vehicle client | Demo UI | Local counter only; does not call the backend or persist app data |
| `SecurityConfig`, `CurrentUser` | Backend cross-cutting | Security configuration/helper | Configure CORS, stateless access-token validation, routes, and principal subject extraction |
| `AuthController`, `UserController`, `VehicleController`, `StationController`, `BookingController`, `SessionController`, `StationImageController` | Backend API | REST controllers | Map HTTP paths, validate/dispatch request values, and return model/DTO responses |
| `UserService`, `VehicleService`, `StationService`, `BookingService`, `SessionService`, `StationImageService`, `StationImageUploadService` | Backend business | Services | Route domain work to `PlatformService`; conditionally presign supported image uploads |
| `PlatformService` | Backend business | Domain service | Enforce role, ownership, availability, booking, session, and profile rules |
| Repository interfaces | Backend data access | Spring Data JPA | Query and persist the seven entity types |
| Entity models | Backend data | JPA entities | Map user, vehicle, station, availability, booking, session, and image-key records |
| `ApiExceptionHandler` | Backend cross-cutting | REST advice | Convert validation, status, argument, and integrity errors into JSON error responses |
| `V1`, `V2`, `V3` migrations | Backend schema | Flyway SQL | Create tables, add provider profile columns, then add relational and data integrity constraints |

## End-to-End Data Pipelines

### Provider sign-in and API request

1. `mobile/charging_provider/lib/main.dart` configures Amplify Cognito and runs `ChargingProviderApp` inside a Riverpod `ProviderScope`.
2. `app/router.dart` builds auth and provider routes. Auth screens pass user input to the auth controller/provider.
3. `AuthRepository` delegates registration, verification, sign-in, and password reset to `CognitoAuthService`. On successful sign-in, it retrieves the access token and saves it through `SecureStorageService`.
4. `DioClient` reads the token from secure storage for each request and adds `Authorization: Bearer ...`; `AppConfig` supplies `API_BASE_URL`.
5. `SecurityConfig` validates the Cognito JWT and configures public versus authenticated endpoints. `CurrentUser.subject` passes the token subject to controllers/services.
6. Controllers call feature services, which call `PlatformService`; repositories load or save JPA entities in PostgreSQL. The backend returns JSON to the client.
7. Riverpod exposes data/loading/error state to screens. Backend errors are shaped by `ApiExceptionHandler`; client calls propagate Dio failures for the screen/workspace to display.

### Profile and onboarding

`ProviderEntryScreen` coordinates the provider setup flow. Profile reads/writes pass through `profile_providers.dart` → `ProfileRepository` → `ProfileApiService` → `DioClient` → `UserController` → `UserService` → `PlatformService` → `AppUserRepository` → `AppUser`. Onboarding completion passes through `onboarding_providers.dart` → `OnboardingRepository` → `OnboardingApiService` to `PUT /api/users/me/onboarding`; the backend checks that provider prerequisites exist before recording completion.

### Station, availability, booking, and session lifecycle

The provider workspace calls `ProviderApi` via `provider_api_providers.dart`. Station CRUD/status calls go to `StationController` → `StationService` → `PlatformService` → `ChargingStationRepository` → `ChargingStation`. Availability calls use the same path and `ChargerAvailabilityRepository`. Booking requests and provider decisions are sent to `BookingController`/`StationController` → `BookingService` → `PlatformService` → booking, vehicle, station, and availability repositories. Session start/completion calls use `SessionController` → `SessionService` → `PlatformService` → `ChargingSessionRepository`; resulting JSON is displayed by provider state/screens. The vehicle-user demo currently does not participate in this pipeline.

### Database bootstrap and schema changes

`backend/pom.xml` supplies Spring Boot, JPA, PostgreSQL, and Flyway dependencies. `application.properties` supplies local defaults and environment-variable-backed settings; `application-prod.properties` switches Hibernate to schema validation, disables Flyway baseline-on-migrate, enables Cognito, and enables S3 by default. Flyway applies `V1__create_initial_schema.sql`, `V2__add_provider_profile_fields.sql`, and `V3__add_integrity_constraints.sql`. JPA repositories then read/write the tables represented by the entity classes.

### Image upload path and gap

When enabled, `StationImageController` authorizes an upload request and delegates to `StationImageUploadService`; `S3Config` creates the AWS client and presigner. The API returns a time-limited URL and object key, the client uploads bytes directly to S3, and a later API call stores the key as a `StationImage` row. This is only partially connected in the mobile app: `station_image_picker.dart` is UI, while `ProviderApi` currently has no image upload/list/delete methods.

## File-Level Inventory

Paths are relative to the repository root. The following inventory covers the backend runtime source, mobile Dart application source, and runtime/build/schema configuration. Generated platform scaffolding, build output, and test files are not on the production request path and are intentionally not expanded here. In the tables, “connected to” names the next source component in the request/data flow; purely presentational files return widget trees to their parent and do not persist data.

### Backend Java source

For compactness in this table, `.../` expands to `backend/src/main/java/com/evfleet/backend/`.

| File | Takes in / stores / performs | Connected to |
|---|---|---|
| `backend/src/main/java/com/evfleet/backend/BackendApplication.java` | Starts the Spring Boot application and component scanning | Spring configuration, controllers, services |
| `.../config/OpenApiConfig.java` | Builds OpenAPI metadata and endpoint documentation | Springdoc and REST controllers |
| `.../config/S3Config.java` | Reads S3 bucket, region, expiry; conditionally creates SDK client, presigner, and validated properties | `StationImageUploadService`, AWS S3 |
| `.../security/SecurityConfig.java` | Reads Cognito issuer/client and CORS origin; configures stateless JWT security, CORS, docs/health/public route access | Cognito issuer keys, `AuthController` and all secured controllers |
| `.../security/CurrentUser.java` | Extracts the authenticated Cognito subject from Spring Security authentication | Controllers; `UserService`, `PlatformService` |
| `.../controller/AuthController.java` | Reads authenticated token claims for `GET /api/auth/me`; returns token/profile status | `UserService` → `PlatformService` → `AppUserRepository` |
| `.../controller/UserController.java` | Receives profile and onboarding JSON for `/api/users/me` | `UserService` → `PlatformService` → profile and role repositories |
| `.../controller/VehicleController.java` | Receives vehicle create/update IDs and JSON; exposes vehicle CRUD | `VehicleService` → `PlatformService` → `VehicleRepository` |
| `.../controller/StationController.java` | Receives station CRUD/status, nearby coordinates, availability, and provider booking requests | `StationService`, `BookingService` → `PlatformService` |
| `.../controller/BookingController.java` | Receives booking create/list/get/cancel/confirm/reject requests | `BookingService` → `PlatformService` |
| `.../controller/SessionController.java` | Receives session start/get/complete and booking-session requests | `SessionService`, `UserService` → `PlatformService` |
| `.../controller/StationImageController.java` | Receives image metadata, upload URL, and delete requests | `StationImageService`, optional `StationImageUploadService` |
| `.../controller/ApiExceptionHandler.java` | Receives validation, status, argument, and database-integrity exceptions; builds timestamp/status/message/details JSON | Spring MVC error responses returned to client |
| `.../service/UserService.java` | Delegates profile, onboarding, vehicle, station, and session lookups | `PlatformService` |
| `.../service/VehicleService.java` | Delegates vehicle CRUD operations | `PlatformService` |
| `.../service/StationService.java` | Delegates station discovery, CRUD, status, and availability operations | `PlatformService` |
| `.../service/BookingService.java` | Delegates booking lifecycle and station booking listing | `PlatformService` |
| `.../service/SessionService.java` | Delegates session start/read/complete operations | `PlatformService` |
| `.../service/StationImageService.java` | Delegates image metadata listing/add/delete and ownership authorization | `PlatformService`, `StationImageRepository` |
| `.../service/StationImageUploadService.java` | Validates image MIME type, creates unique object key, presigns PUT URL and expiry | `S3Presigner`, `S3Properties`, `StationImageController` |
| `.../service/PlatformService.java` | Applies profile, onboarding, role/ownership, station/availability, booking, and session rules; coordinates persistence | All seven repository interfaces |
| `.../repository/AppUserRepository.java` | Reads/writes users and resolves Cognito subject/email | `AppUser`; `PlatformService` |
| `.../repository/VehicleRepository.java` | Reads/writes vehicles, including owner-scoped queries | `Vehicle`; `PlatformService` |
| `.../repository/ChargingStationRepository.java` | Reads/writes stations, including active/owner-scoped queries | `ChargingStation`; `PlatformService` |
| `.../repository/ChargerAvailabilityRepository.java` | Reads/writes station availability windows and overlap lookups | `ChargerAvailability`; `PlatformService` |
| `.../repository/BookingRepository.java` | Reads/writes seeker/station bookings and time-overlap lookups | `Booking`; `PlatformService` |
| `.../repository/ChargingSessionRepository.java` | Reads/writes sessions by session ID or booking ID | `ChargingSession`; `PlatformService` |
| `.../repository/StationImageRepository.java` | Reads/writes station image metadata by station | `StationImage`; `PlatformService` |
| `.../model/AppUser.java` | Maps profile, Cognito subject, role, provider profile, and onboarding fields | `users` table; `AppUserRepository` |
| `.../model/Vehicle.java` | Maps vehicle details and owner ID | `vehicles` table; `VehicleRepository`, booking validation |
| `.../model/ChargingStation.java` | Maps station details, coordinates, connector, price, owner, and active state | `charging_stations` table; `ChargingStationRepository` |
| `.../model/ChargerAvailability.java` | Maps station time windows and availability status | `charger_availability` table; `ChargerAvailabilityRepository` |
| `.../model/Booking.java` | Maps seeker, vehicle, station, interval, status, and estimated cost | `bookings` table; `BookingRepository` |
| `.../model/ChargingSession.java` | Maps booking, actual times, energy, final cost, and status | `charging_sessions` table; `ChargingSessionRepository` |
| `.../model/StationImage.java` | Maps station ID and S3 object key metadata | `station_images` table; `StationImageRepository` |

### Provider mobile Dart source

For compactness in this table, `.../` expands to `mobile/charging_provider/lib/`.

| File or exact file group | Takes in / stores / performs | Connected to |
|---|---|---|
| `mobile/charging_provider/lib/main.dart` | Initializes Flutter, Amplify Cognito plugin/config, and Riverpod scope | `amplify_config.dart`, `app.dart` |
| `.../app/app.dart`, `.../app/router.dart` | Builds Material app, theme and GoRouter; creates auth/provider screens and guards protected screens | Auth providers, provider entry/workspace and presentation screens |
| `.../core/config/app_config.dart`, `.../core/config/amplify_config.dart` | Reads compile-time API/Cognito/region values; builds Amplify plugin JSON | `DioClient`, Amplify Cognito |
| `.../core/constants/app_constants.dart`, `.../core/utils/validators.dart` | Supplies shared constants and input validation | Feature screens/forms that import them |
| `.../core/network/dio_client.dart` | Creates Dio with API base URL/timeouts and bearer-token interceptor | `SecureStorageService`; profile/onboarding/station/provider APIs |
| `.../core/network/api_client.dart` | Creates a second bare Dio client using the same API base URL; no references from the active routed app were found | Currently disconnected from active feature providers |
| `.../core/storage/secure_storage_service.dart` | Reads, writes, deletes `access_token` using Flutter Secure Storage | `AuthRepository`, `DioClient` |
| `.../core/theme/app_colors.dart`, `.../core/theme/app_text_styles.dart`, `.../core/theme/app_theme.dart` | Defines presentation palette, text styles, and light/dark theme | `app.dart` and UI screens/widgets |
| `.../shared/providers/app_providers.dart` | Provides shared secure storage and `DioClient` instances through Riverpod | Auth, profile, onboarding, station, and provider data providers |
| `.../shared/widgets/app_button.dart`, `.../shared/widgets/app_empty_state.dart`, `.../shared/widgets/app_error_widget.dart`, `.../shared/widgets/app_loader.dart`, `.../shared/widgets/app_text_field.dart`, `.../shared/widgets/provider_bottom_navigation.dart` | Reusable presentation widgets; receive display values/callbacks and do not own durable data | Screens/workspace that compose them |
| `.../features/auth/data/models/auth_user_model.dart`, `.../features/auth/data/models/auth_state_model.dart` | Hold mapped Cognito user details and auth/UI state | `AuthRepository`, `AuthController`, auth screens |
| `.../features/auth/data/services/cognito_auth_service.dart` | Invokes Amplify Cognito sign-up, confirmation, sign-in, password reset, and current-user operations | `AuthRepository` |
| `.../features/auth/data/repositories/auth_repository.dart` | Orchestrates Cognito auth and secure-token persistence/cleanup | `CognitoAuthService`, `SecureStorageService`, `AuthController` |
| `.../features/auth/presentation/providers/auth_providers.dart`, `.../features/auth/presentation/providers/auth_controller.dart` | Wires auth dependencies and exposes async auth actions/state | Auth repository, router and auth screens |
| `.../features/auth/presentation/screens/login_screen.dart`, `.../features/auth/presentation/screens/register_screen.dart`, `.../features/auth/presentation/screens/forgot_password_screen.dart`, `.../features/auth/presentation/screens/verify_email_screen.dart`, `.../features/auth/presentation/screens/reset_password_screen.dart` | Collect credentials, verification codes, and password reset input; render state passed by router | `router.dart` callbacks → auth controller |
| `.../features/auth/presentation/widgets/auth_header.dart`, `.../features/auth/presentation/widgets/auth_text_field.dart`, `.../features/auth/presentation/widgets/social_auth_button.dart` | Reusable auth presentation elements | Auth screens |
| `.../features/onboarding/data/models/onboarding_model.dart` | Serializes provider role/completion/step | Onboarding API service |
| `.../features/onboarding/data/services/onboarding_api_service.dart` | Sends `PUT /api/users/me/onboarding` through `DioClient` | Onboarding repository and backend `UserController` |
| `.../features/onboarding/data/repositories/onboarding_repository.dart`, `.../features/onboarding/presentation/providers/onboarding_providers.dart` | Wraps onboarding API and exposes `saveProgress` async state | Provider entry/workspace screens |
| `.../features/onboarding/presentation/screens/provider_entry_screen.dart`, `.../features/onboarding/presentation/screens/provider_setup_screen.dart` | Provider setup/profile/station entry screens; entry screen coordinates profile, station, and onboarding providers | Profile/station/provider API state and router |
| `.../features/profile/data/models/provider_profile_model.dart` | Maps profile JSON and serializes editable profile fields | Profile API service/repository and profile screens |
| `.../features/profile/data/services/profile_api_service.dart` | Reads/creates/updates `/api/users/me`; treats 404 profile as absent | Profile repository and backend `UserController` |
| `.../features/profile/data/repositories/profile_repository.dart`, `.../features/profile/presentation/providers/profile_providers.dart` | Wraps profile API and provides async load/save/refresh controller | Provider entry/workspace and profile screens |
| `.../features/profile/presentation/screens/edit_provider_profile_screen.dart`, `.../features/profile/presentation/screens/profile_screen.dart`, `.../features/profile/presentation/screens/settings_screen.dart`, `.../features/profile/presentation/widgets/profile_header.dart` | Profile/settings presentation; model or callbacks are supplied by parent | Provider workspace and profile providers where composed |
| `.../features/provider/data/provider_api.dart` | Sends provider station, availability, booking decision, and session HTTP calls; maps JSON maps/lists | `DioClient`; backend station/booking/session controllers |
| `.../features/provider/data/provider_api_providers.dart` | Provides `ProviderApi`, owned-station async state, and station-by-station booking aggregation | `DioClient`; provider workspace |
| `.../features/provider/data/provider_providers.dart` | Defines a second provider API provider and similar station/booking state | Not referenced by the routed workspace; parallel/unconnected provider wiring |
| `.../features/provider/presentation/screens/provider_workspace_screen.dart` | Composes provider dashboard/station/booking/availability/profile screens and invokes provider API operations | Router, provider API providers, profile/onboarding providers |
| `.../features/stations/models/station_model.dart` | Parses public station JSON into a typed station model | Station repository/provider |
| `.../features/stations/repositories/station_repository.dart` | Fetches and parses public `GET /api/stations` response | `DioClient`; `station_providers.dart` |
| `.../features/stations/providers/station_providers.dart` | Exposes public station repository/provider state | `StationApiTestScreen` |
| `.../features/stations/presentation/station_api_test_screen.dart` | Displays public station data from station provider | Router → station providers → repository → `DioClient` |
| `.../features/stations/presentation/screens/add_edit_station_screen.dart`, `.../features/stations/presentation/screens/my_stations_screen.dart`, `.../features/stations/presentation/screens/station_details_screen.dart`, `.../features/stations/presentation/screens/station_form_screen.dart` | Station form/list/detail UI; parent workspace supplies navigation and state/action wiring | Provider workspace and station API where explicitly connected |
| `.../features/stations/presentation/widgets/availability_selector.dart`, `.../features/stations/presentation/widgets/charger_type_selector.dart`, `.../features/stations/presentation/widgets/connector_selector.dart`, `.../features/stations/presentation/widgets/station_card.dart`, `.../features/stations/presentation/widgets/station_image_picker.dart` | Reusable station form/list controls; image picker currently has no matching image method in `ProviderApi` | Station screens; image picker upload flow is not connected |
| `.../features/availability/presentation/screens/station_availability_screen.dart` | Availability presentation | Provider workspace; API-backed actions are currently coordinated from workspace |
| `.../features/bookings/presentation/screens/bookings_screen.dart`, `.../features/bookings/presentation/screens/booking_details_screen.dart`, `.../features/bookings/presentation/widgets/booking_card.dart`, `.../features/bookings/presentation/widgets/booking_status_badge.dart` | Booking list/detail/card/status presentation | Provider workspace and `ProviderApi` booking state/actions |
| `.../features/dashboard/presentation/screens/provider_dashboard_screen.dart`, `.../features/dashboard/presentation/widgets/dashboard_header.dart`, `.../features/dashboard/presentation/widgets/earnings_card.dart`, `.../features/dashboard/presentation/widgets/quick_action_card.dart`, `.../features/dashboard/presentation/widgets/recent_booking_card.dart`, `.../features/dashboard/presentation/widgets/statistics_card.dart` | Dashboard and summary presentation widgets | Provider workspace supplies display state and handlers |
| `.../features/sessions/presentation/screens/sessions_screen.dart`, `.../features/sessions/presentation/screens/session_details_screen.dart`, `.../features/sessions/presentation/widgets/session_card.dart` | Session presentation | `ProviderApi` has start/complete/retrieve-by-booking methods; session screens are not among the workspace's direct imports |
| `.../features/splash/presentation/screens/splash_screen.dart` | Splash/loading presentation | Standalone presentation; not in the GoRouter route list |

### Vehicle-user mobile source

| File | Takes in / stores / performs | Connected to |
|---|---|---|
| `mobile/vehicle_user/lib/main.dart` | Runs Flutter's starter counter app; counter is in widget state only | Flutter framework only; no API, Cognito, Riverpod, or persistence connection |

### Runtime, build, and schema files

| File | Inputs or effect | Connected to |
|---|---|---|
| `backend/pom.xml` | Declares Java 21, Spring Boot 4.1.1, web/security/JPA, PostgreSQL, Flyway, AWS S3, and test dependencies | Backend compile/runtime and Flyway |
| `backend/src/main/resources/application.properties` | Local defaults plus environment-variable-backed datasource, Cognito, S3, CORS, health, and error settings | Spring Boot, `SecurityConfig`, `S3Config`, JPA and Flyway |
| `backend/src/main/resources/application-prod.properties` | Production overrides: Hibernate validate, Flyway baseline disabled, Cognito enabled, S3 enabled by default | Spring production profile |
| `backend/src/main/resources/db/migration/V1__create_initial_schema.sql` | Creates core user, vehicle, station, availability, booking, session, and image metadata tables/indexes | Flyway → PostgreSQL |
| `backend/src/main/resources/db/migration/V2__add_provider_profile_fields.sql` | Adds provider business name, provider type, and address columns | Flyway → `users` |
| `backend/src/main/resources/db/migration/V3__add_integrity_constraints.sql` | Adds foreign keys, checks, status constraints, and cascade rules | Flyway → PostgreSQL tables |
| `mobile/charging_provider/pubspec.yaml` | Declares Flutter/Dart package and client dependencies | Flutter package resolution/build |
| `mobile/vehicle_user/pubspec.yaml` | Declares the separate vehicle-user Flutter package | Flutter package resolution/build; currently only starter UI |

### Persistence relationships and records

| Table / entity | Stored information | Main connections |
|---|---|---|
| `users` / `AppUser` | Cognito subject, contact/profile, role, provider fields, onboarding state | Referenced by vehicles, stations, and bookings |
| `vehicles` / `Vehicle` | Vehicle type/model/connector and owner ID | Owned by user; referenced by bookings |
| `charging_stations` / `ChargingStation` | Station ownership, location, connector, price, active state | Referenced by availability, bookings, and image metadata |
| `charger_availability` / `ChargerAvailability` | Station time windows and status | Belongs to a station; checked before booking |
| `bookings` / `Booking` | Seeker, vehicle, station, requested interval, status, estimate | Joins user/vehicle/station; may have one charging session |
| `charging_sessions` / `ChargingSession` | Booking, start/end timestamps, energy, final cost, status | Unique booking reference |
| `station_images` / `StationImage` | Station ID and S3 object key, not image bytes | Station metadata; image bytes live in S3 only when enabled |

## Disconnected or Partial Connections

- Some existing overview documentation refers to a `frontend/` directory; the current client source is under `mobile/charging_provider/`. This diagram follows the checked-in source tree rather than that older path description.
- The app in `mobile/vehicle_user` is the stock local counter demo, not the vehicle-owner client described in some repository documentation.
- `mobile/charging_provider/lib/core/network/api_client.dart` and `features/provider/data/provider_providers.dart` are not used by the active routed provider flow; the workspace uses `DioClient` and `provider_api_providers.dart`.
- The provider client has no image API methods, so `station_image_picker.dart` is not wired to backend presigning/metadata endpoints.
- The backend exposes session APIs and the provider API adapter has several session methods, but the current workspace does not directly import the session screens.
- S3 is conditional and requires bucket/role configuration; the flow should be treated as available only when the production/runtime prerequisites are satisfied.
