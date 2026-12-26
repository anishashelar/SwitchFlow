# End-to-End Blue-Green Deployment Automation

## Project Overview

This project demonstrates an automated Blue-Green deployment strategy using containerization, CI/CD automation, Infrastructure as Code, and cloud infrastructure.

The objective is to deploy new application versions with minimal downtime while maintaining application availability and supporting automatic rollback when deployment health checks fail.

## Project Objectives

- Implement Blue-Green deployment.
- Containerize applications using Docker.
- Manage containers using Docker Compose.
- Configure Nginx as a reverse proxy for traffic switching.
- Automate CI/CD using Jenkins.
- Integrate GitHub for source code management.
- Provision AWS infrastructure using Terraform.
- Store Docker images in Amazon ECR.
- Deploy and host the application on Amazon EC2.
- Implement health checks and rollback mechanisms.
- Monitor application and infrastructure metrics using Prometheus and Grafana.
- Explore Kubernetes as an orchestration extension.

## Technology Stack

| Category | Technologies |
|---|---|
| Operating System | Ubuntu Linux |
| Version Control | Git, GitHub |
| Application | Python, Flask |
| Containerization | Docker, Docker Compose |
| Reverse Proxy | Nginx |
| CI/CD | Jenkins |
| Cloud Platform | AWS |
| Container Registry | Amazon ECR |
| Infrastructure as Code | Terraform |
| Monitoring | Prometheus, Grafana |
| Orchestration Extension | Kubernetes |

## Deployment Strategy

The project will use two environments:

- **Blue:** Currently active application version.
- **Green:** New application version prepared for deployment.

Traffic will switch to the new environment only after successful health checks. If validation fails, the deployment process will retain or restore traffic to the previous healthy version.

## Implementation Status

- [x] Development environment preparation
- [x] Git repository initialization
- [x] Git identity configuration
- [ ] Application development
- [ ] Docker containerization
- [ ] Blue-Green deployment configuration
- [ ] Jenkins CI/CD automation
- [ ] AWS infrastructure provisioning
- [ ] Terraform implementation
- [ ] Monitoring integration
- [ ] Kubernetes extension

## Project Status

**Currently in development.**
