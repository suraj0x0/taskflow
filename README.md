TaskFlow

TaskFlow is a project and task management application built with a Spring Boot REST API, React, TypeScript, and PostgreSQL.

System Architecture

TaskFlow follows a layered architecture consisting of a React frontend, a Spring Boot backend, and a PostgreSQL database.

                    +---------------------------+
                    |       USER / BROWSER      |
                    +-------------+-------------+
                                  |
                                  v
              +---------------------------------------+
              |             FRONTEND                  |
              |                                       |
              |       React + TypeScript              |
              |       Vite (Development)              |
              +-------------------+-------------------+
                                  |
                                  | HTTP Requests
                                  | /api/*
                                  v
              +---------------------------------------+
              |          NGINX (PRODUCTION)           |
              |                                       |
              |  - Serves React application           |
              |  - Routes API requests                |
              |  - SPA routing                        |
              |  - Security headers                   |
              +-------------------+-------------------+
                                  |
                                  v
    +----------------------------------------------------------+
    |                     BACKEND                              |
    |                 Spring Boot REST API                    |
    |                                                          |
    |  +----------------------------------------------------+  |
    |  |          Spring Security + JWT                     |  |
    |  |             Authentication                         |  |
    |  +--------------------------+-------------------------+  |
    |                             |                            |
    |                             v                            |
    |  +----------------------------------------------------+  |
    |  |                REST Controllers                    |  |
    |  |              Handle API Requests                   |  |
    |  +--------------------------+-------------------------+  |
    |                             |                            |
    |                             v                            |
    |  +----------------------------------------------------+  |
    |  |                  Service Layer                     |  |
    |  |                Business Logic                      |  |
    |  +--------------------------+-------------------------+  |
    |                             |                            |
    |                             v                            |
    |  +----------------------------------------------------+  |
    |  |          Spring Data JPA / Hibernate               |  |
    |  |                  Repositories                      |  |
    |  +--------------------------+-------------------------+  |
    +------------------------------|---------------------------+
                                   |
                                   | JDBC
                                   v
              +---------------------------------------+
              |              DATABASE                 |
              |             PostgreSQL 16             |
              |                                       |
              |  +---------------------------------+  |
              |  | Users                           |  |
              |  | Projects                        |  |
              |  | Tasks                           |  |
              |  | Comments                        |  |
              |  | Activities                      |  |
              |  | Notifications                   |  |
              |  +---------------------------------+  |
              |                                       |
              |       Persistent Docker Volume        |
              +---------------------------------------+
    +----------------------------------------------------------+
    |              DEPLOYMENT & AUTOMATION                     |
    |                                                          |
    |  Docker Compose       Flyway Migrations                  |
    |  Docker Containers    Actuator Health Checks             |
    |  GitHub Actions CI                                       |
    +----------------------------------------------------------+

Architecture Components

* Frontend: React and TypeScript provide the user interface, while Vite supports local development.
* Nginx: Serves the production frontend, handles single-page application routing, and forwards API requests to the backend.
* Spring Security and JWT: Provide authentication and protect secured API endpoints.
* REST Controllers: Receive HTTP requests and return API responses.
* Service Layer: Contains business logic for managing projects, tasks, comments, and notifications.
* Spring Data JPA and Hibernate: Handle database access and object-relational mapping.
* PostgreSQL: Persistently stores users, projects, tasks, comments, activities, and notifications.
* Flyway: Manages version-controlled database schema migrations.
* Docker Compose: Runs the frontend, backend, and database as separate services.
* GitHub Actions: Automates backend and frontend verification.

Request Flow

1. The user interacts with the React frontend.
2. The frontend sends API requests to the backend. In production, Nginx forwards requests under /api/.
3. Spring Security validates authentication where required.
4. REST controllers pass requests to the service layer.
5. Services use repositories to access PostgreSQL.
6. PostgreSQL stores or retrieves the requested data.
7. The backend returns a response to the frontend.

Production Network

In production, Docker Compose manages the frontend, backend, and PostgreSQL containers. Nginx is the public-facing application service, while the backend and database communicate over a private Docker network. Only the frontend publishes a host port.

For public deployment, HTTPS should be configured through a TLS-terminating reverse proxy or load balancer.

Requirements

* Java 21
* Node.js 20 and npm
* Docker Engine with Docker Compose
* OpenSSL for generating a JWT signing key

Local Development

1. Start PostgreSQL

From the project root, run:

docker compose up -d

2. Start the backend

Open a terminal in the project root and run:

./mvnw spring-boot:run

3. Start the frontend

Open another terminal and run:

cd frontend
npm ci
npm run dev

The Vite development server proxies /api requests to http://localhost:8080. You can override the backend URL using TASKFLOW_BACKEND_URL if necessary.

The default settings in application.yml are intended for local development, not production.

Running Tests and Build Checks

Backend

From the project root:

./mvnw --batch-mode verify

Frontend

From the project root:

cd frontend
npm ci
npm run typecheck
npm test
npm run build

The PostgreSQL persistence tests are opt-in and require a disposable test database. Never enable them against a database containing data you need to preserve.

Production Deployment with Docker Compose

TaskFlow includes a production Docker Compose configuration that runs three services:

* PostgreSQL: Stores application data.
* Backend: Runs the Spring Boot API.
* Frontend: Serves the React application through Nginx and proxies API requests to the backend.

Only the frontend publishes a host port. PostgreSQL and the backend remain on the private Docker network and do not publish host ports.

Nginx also provides single-page application routing, so routes such as /projects/{id} continue to work when users refresh their browsers.

1. Create the production environment file

From the project root, run:

cp .env.production.example .env.production
chmod 600 .env.production

Edit .env.production using a secure editor and replace every placeholder with a unique production value.

Generate a Base64-encoded JWT signing key containing 32 random bytes:

openssl rand -base64 32

Copy the generated value into TASKFLOW_JWT_SECRET in .env.production.

Security requirements:

* Never commit .env.production to Git.
* Never use the example credentials in a real deployment.
* Do not paste production secrets into chat messages, logs, or support requests.
* Use unique, strong passwords for the PostgreSQL administrator and application database role.
* Store production secrets securely and restrict access to them.

The production Compose configuration explicitly activates the Spring prod profile.

2. Build the production images

Run:

docker compose -f docker-compose.production.yml --env-file .env.production build

3. Start the production services

Run:

docker compose -f docker-compose.production.yml --env-file .env.production up -d

Compose waits for PostgreSQL to become healthy before starting the backend. It also waits for the backend health check before starting the frontend.

4. Check service health

Run:

docker compose -f docker-compose.production.yml --env-file .env.production ps

To inspect recent backend and frontend logs:

docker compose -f docker-compose.production.yml --env-file .env.production logs --tail=100 backend frontend

Review logs before sharing them to ensure they do not contain sensitive information.

5. Health endpoints

The application provides these health endpoints:

* GET /api/health
* GET /actuator/health

Actuator is not exposed through the frontend’s Nginx proxy.

The backend runs as a non-root user. The frontend serves the React application and forwards /api/ requests to the backend through the private Docker network.

For this single-origin deployment, keep VITE_API_BASE_URL empty.

6. HTTPS and public access

The production Compose configuration publishes the frontend over HTTP. Before exposing TaskFlow publicly, configure a TLS-terminating reverse proxy or load balancer in front of the application.

Also:

* Restrict direct access to the application host as appropriate.
* Configure HTTPS and HSTS at the TLS termination point.
* Configure firewall rules to expose only the necessary public services.
* Keep PostgreSQL and the backend inaccessible directly from the public internet.

Nginx sets the following security headers:

* X-Content-Type-Options
* X-Frame-Options
* Referrer-Policy
* Permissions-Policy

Production Environment Variables

The production Compose configuration reads its environment variables from .env.production.

Variable	Purpose
POSTGRES_DB	PostgreSQL database name
POSTGRES_USER	PostgreSQL bootstrap administrator used during initial database initialization
POSTGRES_PASSWORD	Strong password for the PostgreSQL bootstrap administrator
TASKFLOW_DB_USERNAME	Non-superuser database role used by TaskFlow
TASKFLOW_DB_PASSWORD	Strong password for the TaskFlow database role
TASKFLOW_JWT_SECRET	Base64-encoded JWT signing key containing at least 32 random bytes
TASKFLOW_JWT_EXPIRATION_MS	JWT lifetime in milliseconds
HTTP_PORT	Optional host port used to publish the frontend; defaults to 80
VITE_API_BASE_URL	Optional frontend build-time API origin; leave empty for same-origin proxying

TASKFLOW_DB_URL is derived by Compose from the PostgreSQL service name and POSTGRES_DB.

The production Compose configuration sets SPRING_PROFILES_ACTIVE=prod.

The application connects using TASKFLOW_DB_USERNAME, not the PostgreSQL bootstrap administrator. Do not reuse local development credentials in production.

Database Schema and Migrations

Production uses Flyway for versioned database migrations and Hibernate with:

spring:
  jpa:
    hibernate:
      ddl-auto: validate

Hibernate validates the schema but does not create or update the production schema automatically.

Fresh database initialization

For a fresh database, the PostgreSQL initialization script creates a separate, non-superuser application role and grants it database connectivity and schema privileges.

When the backend starts, Flyway applies the migration in:

src/main/resources/db/migration/V1__initial_schema.sql

The migration defines the initial application schema. It was reconstructed from the current JPA entity mappings and must be reviewed against the actual database schema before being used with an existing database.

Do not point the production Compose stack at your local development database.

Using an existing database

The PostgreSQL initialization script runs only when PostgreSQL initializes a new, empty data directory. It does not automatically create the application role on an existing database volume.

Before using an existing database:

1. Take a database backup and verify that it can be restored.
2. Compare the existing tables, columns, data types, nullability, constraints, and indexes with the migration.
3. Using an appropriately privileged database administrator, create the application role if necessary and grant the required database connectivity and schema privileges.
4. Review any differences between the existing schema and the migration.
5. If the schema is compatible, manually baseline Flyway at version 1 using the Flyway CLI and the correct database connection.
6. Verify the baseline and schema before starting the application.

Never run the initial migration against a non-empty, unbaselined schema. Do not enable automatic baselining as a substitute for reviewing the database.

If the existing schema differs from the migration, prepare and review a corrective migration before starting the application.

The repository does not include an automated existing-database baseline command.

Database Persistence, Backups, and Shutdown

Production Compose stores PostgreSQL data in the named Docker volume:

taskflow-production-pgdata

A Docker volume is not a backup. Create regular database backups and test restoration before relying on them.

To stop the production services while preserving the database volume, run:

docker compose -f docker-compose.production.yml --env-file .env.production down

Do not add --volumes or -v when stopping a deployment that contains data. Those options can remove the persistent database volume.

Troubleshooting

Services are unhealthy

Check service status:

docker compose -f docker-compose.production.yml --env-file .env.production ps

Inspect relevant logs:

docker compose -f docker-compose.production.yml --env-file .env.production logs --tail=100 backend frontend postgres

Review logs before sharing them to ensure that no credentials or other sensitive values are exposed.

Backend fails schema validation

Compare the database schema against the Flyway migration and the JPA entity mappings.

Do not switch production to Hibernate ddl-auto: update to bypass a schema validation failure.

Frontend loads but API requests fail

Verify that the backend is healthy and reachable from Nginx through the private Compose network.

For the single-origin deployment, keep VITE_API_BASE_URL empty and ensure Nginx proxies /api/ requests to the backend.

Application is inaccessible externally

Verify the configured frontend HTTP port, host firewall rules, DNS configuration, and TLS-terminating reverse proxy.

Only expose the services required for public access. PostgreSQL and the backend should not be directly accessible from the public internet.

Continuous Integration

The GitHub Actions workflow at .github/workflows/ci.yml runs backend verification and frontend checks on pushes and pull requests.

It checks:

* Backend tests and packaging using Java 21.
* Frontend dependency installation.
* TypeScript type-checking.
* Frontend tests.
* Frontend production build.

Passing CI checks does not replace reviewing production secrets, database migrations, backups, firewall rules, or TLS configuration before deployment.