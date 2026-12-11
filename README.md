# Swiggy Clone – DevSecOps CI/CD Project

A React-based Swiggy clone used to demonstrate application containerization and a DevSecOps-oriented CI/CD workflow with Jenkins, SonarQube, OWASP Dependency-Check, Trivy, Docker, and AWS infrastructure.

## Project Overview

This project combines a frontend application with an automated delivery workflow. The intended pipeline integrates source control, code-quality analysis, dependency and vulnerability scanning, container image creation, and deployment.

The repository contains the application source code and the initial deployment configurations. Infrastructure provisioning and some pipeline configurations require further implementation and alignment before the workflow can be considered fully reproducible.

## Technology Stack

| Area | Technology |
|---|---|
| Frontend | React 18 |
| Language | JavaScript |
| Styling | CSS, Bootstrap |
| Package management | npm |
| Source control | Git, GitHub |
| Infrastructure as Code | Terraform (planned; configuration not included in this repository) |
| Cloud platform | AWS EC2 (planned deployment environment) |
| CI/CD | Jenkins |
| Code quality | SonarQube |
| Dependency security | OWASP Dependency-Check |
| Filesystem and image scanning | Trivy |
| Containerization | Docker |
| Container registry | Docker Hub |
| Kubernetes GitOps manifests | Kubernetes Deployment and Service manifests under `ArgoCD/` |

## Repository Structure

```text
swiggy/
├── ArgoCD/
│   ├── README.md
│   ├── deployment.yml
│   └── service.yml
├── Photos/
├── public/
├── src/
│   ├── Components/
│   ├── Photos/
│   ├── App.css
│   ├── App.js
│   ├── index.css
│   └── index.js
├── Dockerfile
├── install.sh
├── jenkinsfile
├── package.json
└── package-lock.json
```

## Run the Application Locally

### Prerequisites

- Node.js and npm
- Git

### Installation

Clone the repository:

```bash
git clone https://github.com/muyiwadoes/swiggy.git
cd swiggy
```

Install the dependencies:

```bash
npm ci
```

Start the development server:

```bash
npm start
```

The React development server normally opens at:

```text
http://localhost:3000
```

### Create a production build

```bash
npm run build
```

This generates the optimized frontend build in the `build/` directory.

## DevSecOps Workflow

The intended CI/CD workflow is:

```text
GitHub
  |
  v
Jenkins Pipeline
  |
  +--> Checkout source
  |
  +--> SonarQube code analysis
  |
  +--> SonarQube Quality Gate
  |
  +--> Install npm dependencies
  |
  +--> OWASP Dependency-Check
  |
  +--> Trivy filesystem scan
  |
  +--> Docker image build
  |
  +--> Publish image to Docker Hub
  |
  +--> Trivy image scan
  |
  +--> Deploy fresh application container
```

### Jenkins

The `jenkinsfile` defines the pipeline stages. Jenkins requires the relevant plugins, tools, and credentials to be configured before the pipeline can run.

The current pipeline references these Jenkins tool and integration names:

| Configuration | Name referenced |
|---|---|
| JDK | `jdk17` |
| Node.js | `node23` |
| SonarQube server | `sonar-server` |
| SonarQube scanner | `sonar-scanner` |
| SonarQube credential | `sonar-token` |
| Docker Hub credential | `docker-hub-credentials` |
| OWASP Dependency-Check installation | `DP-Check` |
| Docker tool | `docker` |

These names must match the corresponding Jenkins configuration.

The Docker Hub credential must be created in Jenkins under **Manage Jenkins → Credentials** using the ID `docker-hub-credentials`. Use the **Username with password** credential type, with a Docker Hub username and access token/password.

The Jenkins pipeline uses the `DOCKERHUB_NAMESPACE` and image variables to construct the image reference. The namespace must identify the Docker Hub account that owns the target repository.

The Jenkins agent must also have Docker CLI access and permission to communicate with a running Docker daemon. Docker registry credentials authenticate with Docker Hub; they do not provide Docker daemon access.

Credentials should be stored in Jenkins Credentials rather than embedded in source files.

### SonarQube

SonarQube is intended to analyze application source code and evaluate the configured Quality Gate.

The Jenkins integration requires:

1. A configured SonarQube server in Jenkins.
2. A SonarQube authentication token stored as a Jenkins secret.
3. A configured SonarQube Scanner installation.
4. A webhook from SonarQube to Jenkins for Quality Gate notifications.

### OWASP Dependency-Check

OWASP Dependency-Check is used to identify publicly disclosed vulnerabilities in project dependencies.

The Jenkins pipeline should publish the generated dependency-check report as a build artifact.

### Trivy

Trivy is used at two stages:

- Filesystem scanning: checks project files and dependencies for known vulnerabilities.
- Image scanning: checks the built container image for known vulnerabilities.

Scan severity thresholds and pipeline failure policies should be configured deliberately.

## Docker

The repository includes a multi-stage `Dockerfile` for containerizing the React application.

The Docker build uses `node:20-alpine` to install dependencies and generate the Create React App production build. The final image uses `nginx:alpine` to serve the generated static files.

The Nginx configuration is stored in `nginx/default.conf`. It listens on container port `80` and includes a fallback to `index.html` for client-side React routing.

The Jenkins pipeline separately references the Jenkins-managed Node.js tool `node23`. This is used by the pipeline environment and is distinct from the Node.js 20 image used inside the Docker build stage.

The Docker container listens internally on port `80`. The Jenkins deployment maps host port `3000` to container port `80`, making the application accessible at `http://localhost:3000` on the deployment host.

The container configuration must use a supported Node.js runtime and a production-appropriate serving strategy. The current Dockerfile is subject to review and improvement before it is treated as the final production configuration.

The intended image workflow is:

1. Build the application image.
2. Authenticate to Docker Hub using Jenkins credentials.
3. Publish the image as `topnuch/swiggy:latest`.
4. Scan the published image with Trivy.
5. Remove any existing `swiggy` container and start a fresh container from the published image.

Image naming and tags must be consistent between Jenkins and any deployment manifests.

## AWS Infrastructure

AWS EC2 is the intended environment for hosting the CI/CD services and application deployment.

Terraform is part of the project scope, but Terraform configuration files are not currently included in this repository. Infrastructure provisioning instructions will be finalized when the Terraform configuration is developed and reviewed.

Infrastructure should be planned with appropriate IAM permissions, network boundaries, security groups, and resource cleanup procedures.

### Network access considerations

| Service | Default port | Access guidance |
|---|---:|---|
| SSH | 22 | Restrict to trusted administrator IP addresses |
| Jenkins | 8080 | Restrict to trusted administrator IP addresses or private access |
| SonarQube | 9000 | Restrict to trusted administrator IP addresses or private access |
| Application | 3000 (host) / 80 (container) | Expose the host port only when required by the deployment design |

Avoid exposing administration interfaces and development services publicly without appropriate access controls.

## Kubernetes and ArgoCD

The `ArgoCD/` directory contains Kubernetes Deployment and Service manifests.

These manifests represent a Kubernetes deployment configuration. They are separate from the Docker-host deployment stage currently described in the Jenkins pipeline.

The Deployment manifest references `topnuch/swiggy:latest`, matching the image namespace used by the Jenkins pipeline. The container exposes port `80`, which is also the Service target port. The Service listens on port `80`.

The Kubernetes manifests are retained as configuration files. Their presence does not mean that a cluster has been provisioned or that these resources have been applied.

ArgoCD installation and cluster provisioning are not currently automated by the files in this repository.

## Security and Operational Considerations

- Store credentials and tokens in Jenkins Credentials.
- Do not commit AWS access keys, Docker Hub passwords, or SonarQube tokens.
- Apply least-privilege IAM permissions.
- Restrict access to Jenkins, SonarQube, and SSH.
- Review vulnerability reports before promoting an image.
- Use explicit image tags rather than relying exclusively on `latest`.
- Keep application dependencies and base images maintained.
- Clean up AWS resources when they are no longer required to avoid unnecessary charges.

## Project References

The original project walkthrough is available here:

[Swiggy Clone DevOps Project – Video Walkthrough](https://youtu.be/x55z7rk0NAU)

The walkthrough is an external learning reference. This repository's implementation and documentation are maintained independently.

## Author

**Muyiwa Idowu**

- GitHub: [@muyiwadoes](https://github.com/muyiwadoes)
- Docker Hub: [@topnuch](https://hub.docker.com/topnuch)

