# Apache ManifoldCF SDK (`1.1.0-SNAPSHOT`)

Official Software Development Kit for extending **Apache ManifoldCF** with custom connectors (repository, output, authority, transformation, mapping, and notification) using **Java 25 LTS**, **Apache Maven**, and **Docker**.

Supports both **Apache ManifoldCF 2.31** (Classic Jetty 12.1 distribution) and **Apache ManifoldCF 2.32+** (unified Spring Boot 4.2 executable WAR with Modern Admin Console, REST API v2, OpenAPI 3.x / Swagger UI, GitOps, and Actuator health probes).

---

## Prerequisites

- **Java 25 LTS** or higher (`java -version`)
- **Docker** & **Docker Compose** (`docker compose version`)
- **Apache Maven 3.8+** (or use the included Maven Wrapper `./mvnw` / `mvnw.cmd`)

---

## Quick Start (Docker Compose)

### 1. Classic Jetty Distribution (Default — ManifoldCF `2.31`)

```bash
./run-compose.sh build_start
```

- **Crawler-UI:** `http://localhost:8345/mcf-crawler-ui` (default credentials: `admin` / `admin`)
- **REST API v1:** `http://localhost:8345/mcf-api-service/json/`
- **Remote JVM Debug (JDWP):** `localhost:5005` (enabled by default in Compose via `MCF_DEBUG=true`)

### 2. Spring Boot Distribution (ManifoldCF `2.32+`)

```bash
./run-compose.sh --spring-boot build_start
```

Or with Maven directly:

```bash
./mvnw clean install -Pspring-boot -Dmanifoldcf.version=2.32-SNAPSHOT -DskipTests
docker compose -f target/docker-compose/docker-compose.yml up --build -d
```

- **Modern Admin Console UI:** `http://localhost:8345/ui/`
- **Swagger UI (OpenAPI 3.x):** `http://localhost:8345/mcf-api-service/swagger-ui`
- **REST API v2:** `http://localhost:8345/api/v2/`
- **Actuator Health:** `http://localhost:8345/actuator/health`
- **Classic Crawler-UI:** `http://localhost:8345/index.jsp`
- **Remote JVM Debug (JDWP):** `localhost:5005`

You can seed a running 2.32+ Spring Boot container declaratively using the included GitOps example:

```bash
curl -u admin:admin -H "Content-Type: application/yaml" \
  --data-binary @mcf-docker-overlay/src/main/docker/spring-boot/gitops-seed.yaml \
  http://localhost:8345/api/v2/config/apply
```

### Fast Redeploy & Lifecycle Commands

| Command (Linux / macOS) | Windows | Description |
|---|---|---|
| `./run-compose.sh build_start` | `run-compose.bat build_start` | Build extensions + overlay and start ManifoldCF + PostgreSQL 17 |
| `./run-compose.sh --spring-boot build_start` | `run-compose.bat --spring-boot build_start` | Same using the Spring Boot 2.32+ image variant |
| `./run-compose.sh reload_mcf` | `run-compose.bat reload_mcf` | Rebuild and recreate only the ManifoldCF container (keeps PostgreSQL running) |
| `./run-compose.sh unittests` | `run-compose.bat unittests` | Run JUnit 5 connector unit tests |
| `./run-compose.sh stop` | `run-compose.bat stop` | Stop containers |
| `./run-compose.sh purge` | `run-compose.bat purge` | Stop containers and remove the PostgreSQL Docker volume |

---

## Project Structure

- **`mcf-extensions-jar/`**: Your custom connector module. Includes a working reference `CustomRepositoryConnector` with Velocity UI templates, i18n resource bundle (`Messages.java` + `common_en_US.properties`), and JUnit 5 + Mockito unit tests. Any third-party Maven runtime dependencies added here are automatically bundled into `/usr/share/manifoldcf/connector-lib/`.
- **`mcf-docker-overlay/`**: Docker overlays (`hub/`, `spring-boot/`, `local/`) and Docker Compose template (`docker-compose/docker-compose.yml`) with PostgreSQL `17-alpine` and remote debugging on port `5005`.

---

## Building from Local ManifoldCF Source Code (Optional Contributor Workflow)

```bash
./run.sh init 2.31 ga
./run.sh build_start_local
```

Or against a local checkout:

```bash
./run.sh init 2.32-SNAPSHOT local /path/to/manifoldcf
./run.sh build_start_local
```

---

## Release Packaging & Signing (ASF Committers)

Release archive packaging and GPG/SHA-512 signing are opt-in via the `release` profile (no personal signing identity is hardcoded):

```bash
./mvnw clean verify -Prelease -Dgpg.keyname=yourid@apache.org
```

This generates `.tar.gz`, `.zip`, `.asc`, and `.sha512` artifacts under `target/`.
