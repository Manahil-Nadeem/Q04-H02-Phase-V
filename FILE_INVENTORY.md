# Phase V - File Inventory

This document lists all files created for Phase V - Advanced Cloud Todo Chatbot.

## Configuration Files

### Kafka Configuration
- `kafka-cluster.yaml` - Strimzi Kafka cluster configuration
- `kafka-topics.yaml` - Kafka topic definitions

### Dapr Components
- `dapr-pubsub.yaml` - Kafka-based pub/sub component
- `dapr-statestore.yaml` - Redis-based state store component

### Application Deployments
- `backend-deployment.yaml` - Backend service with Dapr integration
- `frontend-deployment.yaml` - Frontend service with Dapr integration

## Helm Chart

### Chart Structure
- `todo-helm-chart/Chart.yaml` - Chart metadata
- `todo-helm-chart/values.yaml` - Default configuration values
- `todo-helm-chart/templates/_helpers.tpl` - Template helper functions
- `todo-helm-chart/templates/backend-deployment.yaml` - Backend deployment template
- `todo-helm-chart/templates/backend-service.yaml` - Backend service template
- `todo-helm-chart/templates/frontend-deployment.yaml` - Frontend deployment template
- `todo-helm-chart/templates/frontend-service.yaml` - Frontend service template

## Scripts

- `deploy-phase-v.ps1` - PowerShell deployment script
- `deploy-phase-v.bat` - Batch deployment script (placeholder)

## Documentation

- `README.md` - Comprehensive deployment and usage guide
- `DEPLOYMENT_SUMMARY.md` - Summary of completed work and next steps
- `SP.Spec.md` - Software Project Specification
- `SP.Plan.md` - Software Project Plan
- `SP.Tasks.md` - Software Project Tasks

## Purpose of Each Component

### Kafka Components
- Enable event-driven architecture
- Handle task events, reminders, and updates
- Provide reliable message queuing

### Dapr Components
- Simplify microservice development
- Handle service-to-service invocation
- Manage state and pub/sub messaging
- Handle secrets management

### Application Components
- Backend: Implements business logic and API endpoints
- Frontend: Provides user interface for task management
- Both include Dapr sidecars for distributed runtime features

### Helm Chart
- Provides parameterized deployment
- Enables easy configuration management
- Facilitates reproducible deployments

### Scripts
- Automate deployment process
- Reduce manual steps required
- Ensure consistent deployments

### Documentation
- Guide users through deployment process
- Explain architecture and features
- Provide troubleshooting information