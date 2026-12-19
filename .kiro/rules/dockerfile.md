# Dockerfile Rules - BIA Project

## Development Philosophy
- **Target audience:** Students who are learning
- **Approach:** Simplicity over complexity
- **Goal:** Make things easy to understand for people at the beginning of the journey

## Mandatory Rules for Dockerfiles

### 1. Mandatory Prior Analysis
- **ALWAYS** check the package.json of the root project
- **ALWAYS** check the package.json of the client (if it exists)
- **IDENTIFY** the required Node.js version
- **IDENTIFY** all technologies involved (React, Vite, etc.)
- **CHECK** build scripts and dependencies
- **CHECK** required environment variables (e.g., VITE_API_URL)
- **ANALYZE** the original Dockerfile for specific settings

### 2. Important Settings (DO NOT IGNORE)
- **Base image:** Always use ECR (`public.ecr.aws/docker/library/node:XX-slim`)
- **npm upgrade:** Try to include it, so we are always up to date
- **WORKDIR:** Work with (`/usr/src/app`)
- **curl installation:** Include it for health checks
- **npm flags:** Keep `--loglevel=error`, and `--legacy-peer-deps` if needed

### 3. Always Single Stage
- **NEVER** use multi-stage builds
- **NEVER** suggest complex optimizations
- Keep a single build stage

### 4. Maximum Simplicity
- **AVOID** permission changes (chmod, chown)
- **AVOID** creating non-root users
- **AVOID** advanced layer optimizations
- Use basic and direct commands

### 5. Validation Process
- **ALWAYS** ask whether the Dockerfile should be tested
- **WHEN TESTING:** Run the project and check the health check route
- **HEALTH ROUTE:** Confirm that `/api/versao` is responding correctly

### 6. File Creation
- **NEVER** overwrite an existing Dockerfile
- **ALWAYS** tell the user where the new Dockerfile is being created
- **SUGGEST** an alternative name if one already exists (e.g., Dockerfile.new, Dockerfile.backup)

## Test Commands
```bash
# Build the image
docker build -t bia-app .

# Run the container
docker run -p 3001:8080 bia-app

# Test the health check
curl http://localhost:3001/api/versao
```

## What NOT to do
- ❌ Multi-stage builds
- ❌ Complex security optimizations
- ❌ User/permission changes
- ❌ Advanced networking settings

## What to ALWAYS do
- ✅ Single stage
- ✅ Simple and clear commands
- ✅ Ask about testing
- ✅ Validate the health check when testing
