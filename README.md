# AIDNOS

Next.js, Spring Boot, PostgreSQL로 구성된 서비스를 Docker 기반으로 패키징하고 Linux 서버 환경에 배포하기 위한 프로젝트입니다.

AIDNOS는 Docker Image와 Docker Compose 기반으로 서비스를 구성하며, Release 단위의 배포 패키지를 생성하여 별도의 Source Code나 Build 환경 없이 서비스를 실행할 수 있도록 구성합니다.

---

# Architecture

```
                    ┌──────────────┐
                    │   Frontend   │
                    │   Next.js    │
                    │    :3000     │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ API Gateway  │
                    │ Spring Boot  │
                    │    :8082     │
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

서비스는 Docker Compose Network 내부에서 컨테이너 간 통신을 수행합니다.

- Frontend → API Gateway
- API Gateway → Service A / Service B
- Service A → PostgreSQL
- Service B → PostgreSQL

---

# Project Structure

```
aidnos/
├── frontend/
├── api-gateway/
├── service-a/
├── service-b/
│
├── docker-compose.yml
│
├── scripts/
│   └── build-release.sh
│
├── templates/
│   ├── README.md
│   ├── docker-compose.yml
│   └── scripts/
│
├── releases/
│   ├── v1/
│   └── v2/
│
├── aidnos-release-v1.tar.gz
├── aidnos-release-v2.tar.gz
│
└── README.md
```

## Application

| Directory | Description |
| --- | --- |
| `frontend` | Next.js 기반 Frontend |
| `api-gateway` | Spring Cloud Gateway 기반 API Gateway |
| `service-a` | Task Service |
| `service-b` | Board Service |

## Deployment

| Directory | Description |
| --- | --- |
| `templates` | Release 생성 시 사용하는 공통 템플릿 관리 |
| `releases` | Release 버전별 배포 패키지 관리 |
| `scripts` | Release 생성 자동화 Script 관리 |

---

# Tech Stack

## Frontend

- Next.js
- React
- TypeScript

## Backend

- Java
- Spring Boot
- Spring Cloud Gateway
- Gradle

## Database

- PostgreSQL 18

## Container

- Docker
- Docker Compose

## Deployment

- Linux
- Shell Script

---

# Docker Compose

개발 환경에서는 Source Code를 기반으로 Docker Image를 생성합니다.

```
Source Code
      ↓
docker compose build
      ↓
Docker Image 생성
      ↓
Container 실행
```

개발용 `docker-compose.yml`에서는 `build`를 사용합니다.

예:

```yaml
service-a:
  build:
    context: ./service-a
```

Release 환경에서는 이미 생성된 Docker Image를 사용합니다.

```
Docker Image
      ↓
docker save
      ↓
Release Package
      ↓
docker load
      ↓
Container 실행
```

Release Compose에서는 Image Tag를 사용합니다.

예:

```yaml
service-a:
  image: aidnos/service-a:v1
```

---

# Release Management

AIDNOS는 Release 단위로 배포 버전을 관리합니다.

```
Release v1
    ↓
releases/v1/

Release v2
    ↓
releases/v2/
```

각 Release는 다음 항목을 포함합니다.

- Docker Compose 설정
- Docker Image
- 환경변수 템플릿
- 설치 및 운영 Script
- README

Release 패키지는 독립적으로 실행 가능하도록 구성합니다.

---

# Release Package Structure

예: `aidnos-release-v1.tar.gz`

```
v1/
├── docker-compose.yml
├── .env.example
├── README.md
│
├── images/
│   ├── frontend-v1.tar
│   ├── api-gateway-v1.tar
│   ├── service-a-v1.tar
│   ├── service-b-v1.tar
│   └── postgres-18.tar
│
└── scripts/
    ├── install.sh
    ├── start.sh
    ├── stop.sh
    ├── status.sh
    ├── logs.sh
    ├── health-check.sh
    └── update.sh
```

Release Package에는 실행에 필요한 Docker Image가 포함되어 있으므로 Docker Registry 없이도 배포할 수 있습니다.

---

# Environment Configuration

환경별 설정 값은 `.env` 파일을 통해 관리합니다.

Release Package에는 실제 환경 설정 대신 Template만 포함합니다.

```
.env.example
```

배포 환경에서는 다음 명령으로 `.env`를 생성합니다.

```bash
cp .env.example .env
```

실제 비밀번호 및 환경별 값은 `.env`에서 관리합니다.

실제 `.env` 파일은 다음 이유로 Repository 및 Release Package에 포함하지 않습니다.

- 민감 정보 보호
- 환경별 설정 분리
- 동일 Package를 여러 환경에서 사용 가능

---

# Release Build

Release 생성은 `scripts/build-release.sh`를 통해 자동화합니다.

실행:

```bash
./scripts/build-release.sh v1
```

또는 기존 Release를 다시 생성하는 경우:

```bash
./scripts/build-release.sh v1 --force
```

---

# build-release.sh Process

Release Build 과정:

```
Release Version 입력
        ↓
Version 검증
        ↓
Docker Image Build
        ↓
Release Directory 생성
        ↓
Release Compose 생성
        ↓
.env.example 복사
        ↓
README 생성
        ↓
운영 Script 복사
        ↓
Docker Image Export
        ↓
Compose Validation
        ↓
tar.gz Package 생성
```

---

# Generated Release Files

Release Build가 완료되면 다음 파일이 생성됩니다.

```
aidnos-release-v1.tar.gz

aidnos-release-v2.tar.gz
```

Package 내부에는 다음 파일이 포함됩니다.

- Application Docker Image
- PostgreSQL Docker Image
- Docker Compose
- 설치 Script
- 운영 Script
- README

---

# Installation

Release Package를 Linux 서버에 전달한 후 설치합니다.

## 1. Package 압축 해제

```bash
tar -xzf aidnos-release-v1.tar.gz
```

## 2. Release Directory 이동

```bash
cd v1
```

## 3. 설치 실행

```bash
sudo ./scripts/install.sh
```

설치 과정:

```
환경 확인
    ↓
설치 Directory 생성
    ↓
Compose 파일 복사
    ↓
환경 파일 생성
    ↓
Docker Image Load
    ↓
Compose 검증
    ↓
서비스 실행
    ↓
Health Check
    ↓
Release 등록
```

---

# Installation Directory

설치 완료 후 서버 구조:

```
/opt/aidnos/
│
├── docker-compose.yml
├── .env
├── .env.example
├── README.md
│
├── releases/
│   ├── v1/
│   ├── v2/
│   └── current
│
└── scripts/
    ├── start.sh
    ├── stop.sh
    ├── status.sh
    ├── logs.sh
    ├── health-check.sh
    └── update.sh
```

`releases/current`는 현재 실행 중인 Release를 가리키는 Symbolic Link입니다.

예:

```
current
  ↓
v2
```

---

# Service Management

설치 후 제공되는 명령어:

```bash
aidnos start
```

서비스 시작:

```bash
aidnos stop
```

서비스 종료:

```bash
aidnos status
```

서비스 상태 확인:

```bash
aidnos logs
```

로그 확인:

---

# Health Check

서비스 실행 후 Health Check를 수행합니다.

확인 대상:

| Service | URL |
| --- | --- |
| Frontend | http://localhost:3000 |
| Service A API | http://localhost:8082/api/tasks |
| Service B API | http://localhost:8082/api/boards |

Health Check가 모두 성공하면 정상 배포 상태입니다.

---

# Update

새로운 Release Version이 제공되면 `update.sh`를 통해 업데이트합니다.

업데이트 과정:

```
New Release Package
        ↓
Docker Image Load
        ↓
Release 등록
        ↓
Docker Compose 변경
        ↓
서비스 재시작
        ↓
Health Check
        ↓
Current Release 변경
```

---

# Rollback

업데이트 후 Health Check가 실패하면 이전 Release로 자동 복구합니다.

Rollback 과정:

```
Health Check 실패
        ↓
현재 서비스 중지
        ↓
이전 Release Compose 복원
        ↓
서비스 재시작
        ↓
Health Check
```

이전 Release는 `releases/` 디렉터리에 보관됩니다.

---

# Release Version Example

## v1

```
aidnos-release-v1.tar.gz

images/
├── frontend-v1.tar
├── api-gateway-v1.tar
├── service-a-v1.tar
├── service-b-v1.tar
└── postgres-18.tar
```

## v2

```
aidnos-release-v2.tar.gz

images/
├── frontend-v2.tar
├── api-gateway-v2.tar
├── service-a-v2.tar
├── service-b-v2.tar
└── postgres-18.tar
```

각 Release는 독립적인 Docker Image와 설정을 포함하므로 특정 Version으로 재설치 및 Rollback이 가능합니다.

---

# Git Ignore

Repository에는 다음 파일을 제외합니다.

```
.env
.env.*
!.env.example

*.tar
*.tar.gz
```

제외 이유:

- `.env` : 환경별 민감 정보 보호
- Docker Image Export 파일 : 용량 문제 및 Binary 관리 방지
- Release Package : 실제 배포 산출물 관리 대상

---

# Summary

AIDNOS는 다음 구조로 패키징 및 배포를 구성합니다.

```
Source Code
      ↓
Docker Image Build
      ↓
Release Package 생성
      ↓
Linux Server 전달
      ↓
Docker Image Load
      ↓
Docker Compose 실행
      ↓
Health Check
      ↓
서비스 운영
```

주요 특징:

- Docker Image 기반 배포
- Docker Registry 없이 Offline 배포 가능
- Release Version 관리
- Shell Script 기반 설치 및 운영 자동화
- Health Check 기반 배포 검증
- 실패 시 이전 Release Rollback 지원
- 환경변수 기반 설정 관리