# Pipeline Rules - BIA Project

## Pipeline Definition
Whenever we talk about the **pipeline** for this project, we mean the combination of:
- **AWS CodePipeline** (orchestration)
- **AWS CodeBuild** (build and deploy)

## Pipeline Architecture

### Main Components
1. **Source Stage:** GitHub as the code repository
2. **Build Stage:** CodeBuild to build the application
3. **Deploy Stage:** Automatic deploy to ECS

### Base Configuration
- **Buildspec:** Already configured in the `buildspec.yml` file at the project root
- **ECR:** Registry to store Docker images
- **ECS:** Deploy target of the application

## Pipeline Flow

### 1. Source (GitHub)
- Automatic trigger on push to the main branch
- Webhook configured to detect changes

### 2. Build (CodeBuild)
- Runs the commands defined in `buildspec.yml`
- Builds the Docker image
- Pushes the image to ECR

### 3. Deploy (ECS)
- Automatic deploy of the new image
- Rolling update of the ECS service
- Application health check

## Important Settings

### Environment Variables
- Configured in the CodeBuild project
- Environment-specific variables (dev/prod)

### IAM Permissions
- CodeBuild role with permissions for:
  - ECR (push/pull of images)
  - ECS (service deploy)

### Monitoring
- CloudWatch Logs for build logs
- Build and deploy metrics

## Best Practices

### Performance
- npm dependency cache
- Docker layer optimization

### Reliability
- Health checks after deploy
- Automatic rollback on failure

## Common Troubleshooting

### Build Failures
- Check the logs in CloudWatch
- Validate IAM permissions
- Confirm the buildspec.yml configuration

### Deploy Issues
- Check the ECS health checks
- Validate the service configuration
- Confirm connectivity with RDS

## Pipeline Evolution

### Initial Phase
- Simple pipeline: Source → Build → Deploy
- Direct deploy to ECS

### Advanced Phase
- Multiple environments (dev/staging/prod)
- Manual approvals for production
