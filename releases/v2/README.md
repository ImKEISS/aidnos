# AIDNOS Release v2

## 1. 환경 설정

`.env.example`을 복사하여 `.env`를 생성합니다.

```bash
cp .env.example .env
```

`.env` 파일의 환경별 설정값을 수정합니다.

## 2. Docker Image Load

`images/`에 포함된 Docker Image를 Load합니다.

```bash
docker load -i images/frontend-v2.tar
docker load -i images/api-gateway-v2.tar
docker load -i images/service-a-v2.tar
docker load -i images/service-b-v2.tar
docker load -i images/postgres-18.tar
```

## 3. 서비스 실행

```bash
docker compose up -d
```

## 4. 상태 확인

```bash
docker compose ps
```

## 5. 로그 확인

```bash
docker compose logs
```

## 6. 서비스 접속

Frontend:

http://localhost:3000