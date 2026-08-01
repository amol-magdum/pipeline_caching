# Platform Engineering Showcase

A minimal reference project demonstrating **caching and build-time optimisation** across three layers: Python dependencies, Docker image layers, and CI pipelines.

---

## Caching strategy overview

### 1. Python – pip cache (CI)

`actions/cache` stores `~/.cache/pip` keyed on the hash of `app/requirements.txt`.

```yaml
- uses: actions/cache@v4
  with:
    path: ~/.cache/pip
    key: ${{ runner.os }}-pip-${{ hashFiles('app/requirements.txt') }}
    restore-keys: |
      ${{ runner.os }}-pip-
```

- **Cache hit**: dependencies are restored in seconds; `pip install` becomes a no-op.
- **Cache miss** (requirements changed): full install runs, new cache is saved.

---

### 2. Docker – BuildKit mount cache

The `Dockerfile` uses a [BuildKit mount cache](https://docs.docker.com/build/cache/optimize/#use-cache-mounts) so the pip download cache persists **across local and CI builds** without being baked into the image:

```dockerfile
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --prefix=/install -r requirements.txt
```

Combined with a **multi-stage build**, the final image contains only the installed packages — no build tools, no cache artefacts.

---

### 3. Docker – GitHub Actions layer cache (`type=gha`)

`docker/build-push-action` exports and restores individual BuildKit layers to/from the GitHub Actions cache backend:

```yaml
cache-from: type=gha
cache-to: type=gha,mode=max
```

`mode=max` caches every intermediate layer, not just the final stage, maximising reuse between pipeline runs.

---

## Project structure

```
platform-engineering-showcase/
├── .github/workflows/ci.yml   # CI pipeline (pip cache + Docker layer cache)
├── app/
│   ├── main.py                # FastAPI application
│   └── requirements.txt       # Pinned Python dependencies
├── infra/terraform/main.tf    # AWS ECR repository via Terraform
├── Dockerfile                 # Multi-stage BuildKit build
├── .gitignore
└── README.md
```

---

## Running locally

```bash
# Build with BuildKit enabled (persists pip cache on your machine)
DOCKER_BUILDKIT=1 docker build -t showcase .

# Run
docker run -p 8000:8000 showcase

# Health check
curl http://localhost:8000/health
```

## Terraform (ECR)

```bash
cd infra/terraform
terraform init
terraform apply -var="aws_region=us-east-1"
```

Outputs the ECR repository URL ready for `docker push`.
