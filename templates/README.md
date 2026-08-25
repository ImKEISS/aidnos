# AIDNOS Release {{VERSION}}

AIDNOS 서비스 배포 패키지입니다.

본 패키지는 Docker Image와 Docker Compose 설정을 포함하고 있으며, 별도의 Source Code 또는 Build 환경 없이 Linux 서버에서 서비스를 실행할 수 있습니다.

## 1. 패키지 구성

```
aidnos-release-{{VERSION}}/

├── docker-compose.yml
├── .env.example
├── images/
│   ├── frontend-{{VERSION}}.tar
│   ├── api-gateway-{{VERSION}}.tar
│   ├── service-a-{{VERSION}}.tar
│   ├── service-b-{{VERSION}}.tar
│   └── postgres-18.tar
│
└── scripts/
    ├── install.sh
    ├── start.sh
    ├── stop.sh
    ├── status.sh
    ├── logs.sh
    ├── update.sh
    └── health-check.sh
```

---

# 2. 시스템 요구사항

## 지원 환경

- Linux Server
- Docker Engine
- Docker Compose Plugin
- curl

## 설치 확인

Docker:

```
docker --version
```

Docker Compose:

```
docker compose version
```

curl:

```
curl --version
```

---

# 3. 최초 설치

## 3-1. 환경 설정

`.env.example`을 기반으로 환경 설정 파일을 생성합니다.

```
cp .env.example .env
```

필요한 경우 `.env` 값을 수정합니다.

예:

```
POSTGRES_USER=aidnos
POSTGRES_PASSWORD=change-me
```

---

## 3-2. 설치 실행

Release 패키지 디렉터리에서 실행합니다.

```
sudo ./scripts/install.sh
```

설치 과정:

```
Docker Image Load

        ↓

서비스 설정 설치

        ↓

Docker Compose 검증

        ↓

Container 실행

        ↓

Health Check

        ↓

Release 등록
```

설치 완료 후 서비스는 `/opt/aidnos` 경로에서 관리됩니다.

---

# 4. 서비스 관리

설치 이후 아래 명령으로 서비스를 관리할 수 있습니다.

## 서비스 시작

```
aidnos start
```

## 서비스 종료

```
aidnos stop
```

## 서비스 상태 확인

```
aidnos status
```

예:

```
NAME             STATUS

frontend         Up
api-gateway      Up
service-a        Up
service-b        Up
postgres-a       Up
postgres-b       Up
```

## 로그 확인

전체 서비스 로그:

```
aidnos logs
```

---

# 5. Health Check

서비스 정상 동작 여부는 Health Check를 통해 확인합니다.

수동 실행:

```
./scripts/health-check.sh
```

확인 항목:

| 서비스 | 확인 |
| --- | --- |
| Frontend | Web 페이지 응답 확인 |
| Service A | API Gateway → Service A 요청 확인 |
| Service B | API Gateway → Service B 요청 확인 |

정상:

```
=== Health Check Passed ===
```

실패:

```
=== Health Check Failed ===
```

---

# 6. Release 관리

설치 이후 Release 버전은 다음 구조로 관리됩니다.

```
/opt/aidnos/

├── docker-compose.yml
│
└── releases/
    ├── v1/
    │   ├── docker-compose.yml
    │   └── metadata
    │
    └── current -> v1
```

`releases` 디렉터리는 설치된 Release 이력을 보관합니다.

`current`는 현재 운영 중인 Release를 의미합니다.

예:

```
current

 ↓

releases/v1
```

---

# 7. 업데이트

새로운 Release 패키지를 전달받으면 `update.sh`를 통해 업데이트합니다.

업데이트 과정:

```
aidnos update

        ↓

신규 Docker Image Load

        ↓

Release 등록

        ↓

Compose 적용

        ↓

Container 재생성

        ↓

Health Check

        ↓

성공 → 신규 Release 적용

실패 → 이전 Release 복구
```

---

## 업데이트 실행

Release 패키지 내부에서 실행합니다.

```
sudo ./scripts/update.sh
```

---

# 8. Rollback

업데이트 이후 Health Check가 실패하면 자동으로 이전 정상 Release로 복구합니다.

Rollback 과정:

```
신규 Release 실행

        ↓

Health Check 실패

        ↓

기존 Container 종료

        ↓

이전 Release Compose 복구

        ↓

서비스 재실행

        ↓

Health Check
```

Rollback 대상은 직전 정상 Release입니다.

예:

```
current

 ↓

v2
```

업데이트 실패:

```
previous

 ↓

v1
```

---

# 9. Docker Image

본 Release는 Docker Registry 없이 배포할 수 있도록 Image를 `.tar` 파일로 제공합니다.

Image Load:

```
docker load -i images/frontend-{{VERSION}}.tar

docker load -i images/api-gateway-{{VERSION}}.tar

docker load -i images/service-a-{{VERSION}}.tar

docker load -i images/service-b-{{VERSION}}.tar

docker load -i images/postgres-18.tar
```

---

# 10. 서비스 구성

구성:

```
Frontend
    |
    |
API Gateway
    |
    +----------------+
    |                |
Service A        Service B
    |                |
PostgreSQL       PostgreSQL
```

Docker Compose Network 내부에서 서비스 간 통신이 이루어집니다.

---

# 11. 설치 위치

기본 설치 경로:

```
/opt/aidnos
```

주요 파일:

```
/opt/aidnos/

├── docker-compose.yml
├── .env
├── releases/
├── images/
└── scripts/
```

---

# 12. 장애 대응

문제 발생 시 아래 순서로 확인합니다.

## 1. 서비스 상태 확인

```
aidnos status
```

## 2. 로그 확인

```
aidnos logs
```

## 3. Health Check 실행

```
./scripts/health-check.sh
```

## 4. 업데이트 실패 시

자동 Rollback 여부를 확인합니다.

현재 Release:

```
readlink /opt/aidnos/releases/current
```

---

# 13. 문의 정보

서비스 운영 관련 문의는 담당 관리자에게 전달해 주세요.