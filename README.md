# LocalStack Service

This repository provides a shared [LocalStack](https://github.com/localstack/localstack) (S3) service for the development environment using the [`gresau/localstack-persist`](https://hub.docker.com/r/gresau/localstack-persist) Docker image, which persists data across restarts.

> **Note:** The service uses the shared Docker bridge network `dev-services-network` and is accessible to all other Docker services connected to it.

## Prerequisites

Make sure the external Docker network `dev-services-network` has been created.

Check if the network already exists:

```bash
docker network ls | grep dev-services-network
```

If `dev-services-network` does not appear, create it:

```bash
docker network create dev-services-network
```

## Start the Project

### 1. Pull the latest image

```bash
docker compose pull
```

### 2. Start the LocalStack service

```bash
docker compose up -d
```

### 3. Verify the LocalStack container

```bash
docker compose ps
```

The `localstack` container should be `healthy`. You can also check:

```bash
curl http://localhost:4566/_localstack/health
```

### 4. Verify the Docker network

```bash
docker network inspect dev-services-network --format '{{range .Containers}}{{.Name}}{{"\n"}}{{end}}'
```

The output should include:

```text
localstack
```

## Connection

| Parameter | From the host | From containers in `dev-services-network` |
|-----------|---------------|-------------------------------------------|
| Endpoint  | `http://localhost:4566` | `http://localstack:4566` |
| Access Key | `test` | `test` |
| Secret Key | `test` | `test` |
| Region | `us-east-1` | `us-east-1` |

## Buckets per project

Buckets are created on startup by the scripts in `init/ready.d/` (executed in alphabetical order). Every script must be idempotent.

| Script | Bucket | Project |
|--------|--------|---------|
| `10-project-a.sh` | `project-a-bucket` | Project A |
| `20-project-b.sh` | `project-b-bucket` | Project B |
| `30-project-c.sh` | `project-c-bucket` | Project C |

To add a new project:

1. Create `init/ready.d/NN-<project>.sh` calling the `create_public_bucket <bucket> [policy]` helper from `init/ready.d/lib/public-bucket.bash` (add its policy in `init/ready.d/policies/` if public paths are needed). Use `10-project-a.sh` as a reference.
2. Make it executable: `chmod +x init/ready.d/NN-<project>.sh`.
3. Restart the service: `docker compose restart`.

To create a bucket on the fly without restarting:

```bash
docker exec localstack awslocal s3 mb s3://<bucket>
```

> **Note:** Since this service is shared by all projects, each project uses its own bucket and each bucket name must be unique. Objects are stored per bucket in `localstack-data/s3/assets/<bucket>/`.

## Data

S3 data persists in `./localstack-data` (ignored by git). Removing this folder deletes all buckets and objects; the buckets defined in `init/ready.d/` are recreated on the next start.
