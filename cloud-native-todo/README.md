# Cloud Native Todo Chatbot - Deployment Guide

This guide provides instructions for deploying the Todo Chatbot application on a local Kubernetes cluster using Minikube, Helm, and other cloud-native tools.

## Prerequisites

Before proceeding, ensure you have the following tools installed on your Windows machine:

- Docker Desktop
- Minikube
- kubectl
- Helm
- Gordon (Docker AI Agent)
- kubectl-ai
- Kagent

## Project Structure

```
cloud-native-todo/
├── frontend/                 # React frontend application
│   ├── public/
│   ├── src/
│   ├── package.json
│   └── Dockerfile
├── backend/                  # Node.js/Express backend API
│   ├── server.js
│   ├── package.json
│   └── Dockerfile
├── helm-charts/              # Helm charts for deployment
│   ├── todo-frontend/
│   └── todo-backend/
├── deploy.ps1               # Deployment script
├── verify.ps1               # Verification script
└── README.md
```

## Deployment Steps

### 1. Start Minikube

```powershell
minikube start
```

### 2. Build Docker Images

Set Docker environment to use Minikube's Docker daemon:

```powershell
minikube docker-env | Invoke-Expression
```

Build frontend and backend images:

```powershell
# Build frontend image
docker build -t todo-frontend:latest ./cloud-native-todo/frontend

# Build backend image
docker build -t todo-backend:latest ./cloud-native-todo/backend
```

### 3. Deploy Using Helm Charts

Deploy the backend first:

```powershell
helm install todo-backend ./cloud-native-todo/helm-charts/todo-backend
```

Then deploy the frontend:

```powershell
helm install todo-frontend ./cloud-native-todo/helm-charts/todo-frontend
```

### 4. Expose Services

Expose the frontend service to access via browser:

```powershell
kubectl expose deployment todo-frontend --type=NodePort --port=3000 --name=todo-frontend-service
```

### 5. Access the Application

Get the URL to access the application:

```powershell
minikube service todo-frontend-service --url
```

## Complete Deployment Script

Run the following command to execute the complete deployment:

```powershell
.\cloud-native-todo\deploy.ps1
```

## Verification Commands

Check the status of your deployments:

```powershell
# Check deployments
kubectl get deployments

# Check services
kubectl get services

# Check pods
kubectl get pods

# Check logs for a specific pod
kubectl logs <pod-name>
```

Run the verification script:

```powershell
.\cloud-native-todo\verify.ps1
```

## Scaling Operations

Scale backend replicas:

```powershell
kubectl scale deployment todo-backend --replicas=3
```

## Health Checks and Optimization

Check cluster health:

```powershell
kubectl get nodes
kubectl top nodes
kubectl top pods
```

Analyze resources with Kagent (if available):

```powershell
# Example command for Kagent (syntax may vary based on actual implementation)
kubectl ai analyze resources
```

## Cleanup

To remove the deployed applications:

```powershell
helm uninstall todo-frontend
helm uninstall todo-backend
```

To stop Minikube:

```powershell
minikube stop
```

## Troubleshooting

1. If you encounter issues with image pulling, make sure you've built the images using Minikube's Docker environment:
   ```powershell
   minikube docker-env | Invoke-Expression
   ```

2. If services are not accessible, check if the pods are running correctly:
   ```powershell
   kubectl get pods
   kubectl describe pod <pod-name>
   ```

3. Check logs for any errors:
   ```powershell
   kubectl logs <pod-name>
   ```

## Architecture Overview

The Todo Chatbot application consists of:

1. **Frontend**: A React-based chat interface that communicates with the backend
2. **Backend**: A Node.js/Express API that manages todos
3. **Kubernetes**: Orchestration layer using deployments and services
4. **Helm**: Package manager for Kubernetes deployments

Both frontend and backend are deployed as separate services with 2 replicas each by default, ensuring high availability.