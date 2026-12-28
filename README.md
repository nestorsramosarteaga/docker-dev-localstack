# LocalStack Service

This repository provides a shared [LocalStack](https://github.com/localstack/localstack) (S3) service for the development environment using the [`gresau/localstack-persist`](https://hub.docker.com/r/gresau/localstack-persist) Docker image, which persists data across restarts.

> **Note:** The service uses the shared Podman bridge network `dev-services-network` and is accessible to all other Podman services connected to it.

## Prerequisites

> **Note:** This branch (`podman`) targets rootless [Podman](https://podman.io/). For Docker, use the `main` branch.

Install Podman and `podman-compose`. On Fedora:

```bash
sudo dnf install podman podman-compose
```

Make sure the external Podman network `dev-services-network` has been created.

Check if the network already exists:

```bash
podman network ls | grep dev-services-network
```

If `dev-services-network` does not appear, create it:

```bash
podman network create dev-services-network
```

## Start the Project

### 1. Pull the latest image

```bash
podman compose pull
```

### 2. Start the LocalStack service

```bash
podman compose up -d
```

### 3. Verify the LocalStack container

```bash
podman compose ps
```

The `localstack` container should be `healthy`. You can also check:

```bash
curl http://localhost:4566/_localstack/health
```

### 4. Verify the Podman network

```bash
podman network inspect dev-services-network --format '{{range .Containers}}{{.Name}}{{"\n"}}{{end}}'
```

The output should include:

```text
localstack
```

## Stop the Project

```bash
podman compose down
```

The service does not start automatically (`restart: "no"`). After a reboot, run `podman compose up -d` again. Data in `./localstack-data` is preserved.

> **Note:** Port `4566` is published on `127.0.0.1` only, so other machines on the network cannot reach the service. Containers in `dev-services-network` are not affected.

## Connection

| Parameter | From the host | From containers in `dev-services-network` |
|-----------|---------------|-------------------------------------------|
| Endpoint  | `http://localhost:4566` | `http://localstack:4566` |
| Access Key | `test` | `test` |
| Secret Key | `test` | `test` |
| Region | `us-east-1` | `us-east-1` |

## Buckets per project

Buckets are created on startup by the scripts in `init/ready.d/` (executed in alphabetical order). Every script must be idempotent.

| Script | Bucket |
|--------|--------|
| `10-project-a.sh` | `project-a-bucket` |

To add a new project:

1. Create `init/ready.d/NN-<project>.sh` calling the `create_public_bucket <bucket> [policy]` helper from `init/ready.d/lib/public-bucket.bash` (add its policy in `init/ready.d/policies/` if public paths are needed). Use `10-project-a.sh` as a reference.
2. Make it executable: `chmod +x init/ready.d/NN-<project>.sh`.
3. Restart the service: `podman compose restart`.

To create a bucket on the fly without restarting:

```bash
podman exec localstack awslocal s3 mb s3://<bucket>
```

> **Note:** Since this service is shared by all projects, each project uses its own bucket and each bucket name must be unique. Objects are stored per bucket in `localstack-data/s3/assets/<bucket>/`.

## Data

S3 data persists in `./localstack-data` (ignored by git). Removing this folder deletes all buckets and objects; the buckets defined in `init/ready.d/` are recreated on the next start.
