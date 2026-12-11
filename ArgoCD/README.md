# Swiggy-App-ArgoCD

This directory contains the Kubernetes configuration files associated with the Swiggy application.

## Repository Files

| File | Description |
|---|---|
| `deployment.yml` | Defines the Swiggy application Deployment. |
| `service.yml` | Defines the application Service. |

## Container Image Reference

The Deployment manifest references the following Docker Hub image:

`topnuch/swiggy:latest`

This is aligned with the Docker image namespace used in the Jenkins pipeline.

The Jenkins pipeline requires a Docker Hub username and password/access token stored in Jenkins Credentials under the ID `docker-hub-credentials`. The Docker Hub namespace configured in the pipeline must have permission to publish the image.

## Configuration Details

- Application name: `swiggy-app`
- Docker build image: `node:20-alpine`
- Runtime image: `nginx:alpine`
- Nginx container port: `80`
- Service type: `LoadBalancer`
- Service port: `80`
- Service target port: `80`
- Deployment replicas: `2`

The React application is compiled during the Docker build stage and served by Nginx in the final container image.

These files are retained as project configuration. This repository update does not involve deploying or applying these resources.

## ArgoCD

The directory contains Kubernetes manifests only. An ArgoCD Application resource and ArgoCD configuration are not included.
