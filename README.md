# KinShield-Local-Stack

Local infrastructure stack (**PostgreSQL 16** + **Redis 7** + **MinIO S3**) cho hệ sinh thái **KinShield (Khiên Gia Đình)** — MoMo TechDay 2026.

## Dịch vụ & Cổng mặc định

| Service | Image | Port | Ghi chú |
| :--- | :--- | :---: | :--- |
| **PostgreSQL** | `postgres:16-alpine` | `5432` | Tự chạy schema khởi tạo `init/postgres/001_init.sql` (`family_rooms`, `incident_reports`, `community_denylist`) |
| **Redis** | `redis:7-alpine` | `6379` | Bật AOF persistence — dùng cho Socket.IO adapter, Cool-Off TTL & cache Tầng 1 |
| **MinIO (S3)** | `minio/minio:latest` | `9000` / `9001` | S3 API (`:9000`) + Web Console (`http://localhost:9001`). Tự tạo sẵn 3 bucket: `kinshield-evidence`, `kinshield-reports`, `kinshield-audio` |
| **Adminer** *(tùy chọn)* | `adminer:4` | `8080` | Giao diện web quản trị Postgres (bật bằng `--profile tools`) |
| **Redis Commander** *(tùy chọn)* | `rediscommander/redis-commander` | `8081` | Giao diện web xem key Redis (bật bằng `--profile tools`) |

## Cách chạy

```powershell
# 1. Tạo file .env (tùy chọn — bỏ qua vẫn chạy được bằng giá trị mặc định)
copy .env.example .env

# 2. Bật Postgres + Redis + MinIO (tự khởi tạo 3 bucket S3)
docker compose up -d

# 3. Hoặc bật kèm Web UI cho Postgres & Redis (Adminer :8080 + Redis UI :8081)
docker compose --profile tools up -d

# Kiểm tra trạng thái healthy
docker compose ps

# Tắt (giữ dữ liệu)
docker compose down

# Tắt và xóa sạch volume để khởi tạo lại từ đầu
docker compose down -v
```

## Chuỗi kết nối cho `KinShield-Core` / `KinShield-AI`

```env
DATABASE_URL=postgresql://kinshield:kinshield_dev_pass@localhost:5432/kinshield
REDIS_URL=redis://localhost:6379/0
S3_ENDPOINT=http://localhost:9000
S3_REGION=us-east-1
S3_ACCESS_KEY=kinshield
S3_SECRET_KEY=kinshield_minio_pass
S3_FORCE_PATH_STYLE=true
S3_BUCKET_EVIDENCE=kinshield-evidence
S3_BUCKET_REPORTS=kinshield-reports
S3_BUCKET_AUDIO=kinshield-audio
```
