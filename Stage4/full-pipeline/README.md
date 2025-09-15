# Full Project CI/CD Pipeline

This directory contains a complete CI/CD pipeline for the DevOps Galaxy project.

## Pipeline Overview

The pipeline consists of three stages:

1. **Test Stage**: Runs pytest to validate code quality
2. **Build Stage**: Builds and pushes Docker images
3. **Deploy Stage**: Deploys to Kubernetes cluster

## Pipeline Configuration

### Variables
- `IMAGE_TAG`: Uses commit SHA for unique image tagging
- `LATEST_TAG`: Tags latest image for easy reference

### Test Stage
- Uses Python 3.11 container
- Installs project dependencies
- Runs pytest with JUnit XML output
- Creates test artifacts for reporting

### Build Stage
- Uses Docker-in-Docker service
- Builds image with commit SHA tag
- Also creates latest tag
- Pushes both tags to GitLab Container Registry
- Only runs on main and develop branches

### Deploy Stage
- Uses kubectl to update Kubernetes deployment
- Waits for rollout to complete
- Requires manual approval
- Only runs on main branch or tags
- Creates environment tracking in GitLab

## Prerequisites

Before using this pipeline, ensure you have:

1. **GitLab Container Registry** enabled
2. **Kubernetes cluster** accessible
3. **KUBE_CONFIG** variable set in GitLab CI/CD variables
4. **Namespace** `devops-galaxy` exists in your cluster

## Setup Instructions

1. Copy `.gitlab-ci.yml` to your project root
2. Set up GitLab CI/CD variables:
   - `KUBE_CONFIG`: Base64 encoded kubeconfig file
3. Ensure your Kubernetes cluster is accessible
4. Commit and push to trigger the pipeline

## Environment Variables

Required GitLab CI/CD variables:
- `KUBE_CONFIG`: Base64 encoded Kubernetes configuration

## Pipeline Flow

```
Commit → Test → Build → Deploy (Manual)
  ↓        ↓       ↓        ↓
 Pass    Pass    Pass   Manual Approval
  ↓        ↓       ↓        ↓
 Fail    Fail    Fail    Deploy to Dev
```

## Monitoring

- View pipeline status in GitLab CI/CD > Pipelines
- Check test results in the Test stage
- Monitor deployment in the Deploy stage
- View environment status in GitLab Environments

## Troubleshooting

Common issues and solutions:

1. **Test failures**: Check pytest output and fix failing tests
2. **Build failures**: Verify Dockerfile and dependencies
3. **Deploy failures**: Check Kubernetes cluster connectivity and permissions
4. **Registry issues**: Verify GitLab Container Registry access

## Next Steps

After mastering this pipeline, consider:
- Adding security scanning
- Implementing multiple environments
- Adding performance testing
- Setting up monitoring and alerting
