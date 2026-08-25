# AIDNOS

Next.js, Spring Boot, PostgreSQL로 구성된 서비스를 Docker 기반으로 패키징하고 배포하는 과제입니다.

## Architecture

```
                    ┌──────────────┐
                    │   Frontend   │
                    │   Next.js    │
                    │   :3000      │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ API Gateway  │
                    │ Spring Boot  │
                    │   :8082      │
                    └──────┬───────┘
                           │
                  ┌────────┴────────┐
                  │                 │
                  ▼                 ▼
           ┌─────────────┐   ┌─────────────┐
           │  Service A  │   │  Service B  │
           │ Spring Boot │   │ Spring Boot │
           │    :8080    │   │    :8081    │
           └──────┬──────┘   └──────┬──────┘
                  │                 │
                  ▼                 ▼
           ┌─────────────┐   ┌─────────────┐
           │ PostgreSQL  │   │ PostgreSQL  │
           │     18      │   │     18      │
           └─────────────┘   └─────────────┘
```

## Project Structure

```
├── frontend/
├── api-gateway/
├── service-a/
├── service-b/
├── docker-compose.yml
└── README.md
```

- `frontend` : Next.js 기반 Frontend
- `api-gateway` : Spring Cloud Gateway 기반 API Gateway
- `service-a` : Task Service
- `service-b` : Board Service
- `docker-compose.yml` : 로컬 개발 및 테스트 환경 구성

## Tech Stack

### Frontend

- Next.js
- React
- TypeScript

### Backend

- Java
- Spring Boot
- Spring Cloud Gateway
- Gradle

### Database

- PostgreSQL 18

### Container

- Docker
- Docker Compose

## Release

현재 프로젝트는 애플리케이션 기능 구현을 완료한 상태이며, 이후 Docker Image와 Release 패키징을 진행합니다.

Release는 다음과 같이 버전별로 관리할 예정입니다.

```
Release v1
    ↓
releases/v1/

Release v2
    ↓
releases/v2/
```

각 Release는 해당 버전의 Docker Image와 Docker Compose 설정을 포함하여 독립적으로 배포할 수 있도록 구성합니다.