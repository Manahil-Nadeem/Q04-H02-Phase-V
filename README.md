# Phase V - Advanced Cloud Todo Chatbot

## Overview

This project implements an advanced cloud-native todo chatbot with event-driven architecture using Kafka and distributed runtime capabilities with Dapr (Distributed Application Runtime). The system includes advanced features such as recurring tasks, due dates & reminders, priorities, tags, search, filter, and sort capabilities.

## Architecture Components

### 1. Event-Driven Architecture with Kafka
- **Apache Kafka** powered by **Strimzi** operator
- Topics for different event types:
  - `task-events`: For all task-related events
  - `reminders`: For reminder notifications
  - `task-updates`: For task modification events
- High-throughput, fault-tolerant messaging system

### 2. Distributed Runtime with Dapr
- **Pub/Sub Building Block**: Event-driven communication between services
- **State Management**: Persistent storage for task data
- **Bindings**: Cron bindings for scheduled tasks
- **Secrets Management**: Secure configuration management
- **Service Invocation**: Inter-service communication

### 3. Advanced Features
- **Recurring Tasks**: Support for tasks that repeat on daily, weekly, monthly, or custom schedules
- **Due Dates & Reminders**: Calendar integration with automated reminder notifications
- **Priorities**: Task prioritization (High, Medium, Low) with priority-based sorting
- **Tags**: Custom tagging system for categorizing tasks
- **Search**: Full-text search across all tasks with advanced filtering options
- **Filter & Sort**: Multiple filtering and sorting options (by date, priority, tag, status)

## Deployment Components

### Kubernetes Resources
- `kafka-cluster.yaml`: Strimzi Kafka cluster configuration
- `kafka-topics.yaml`: Kafka topic definitions
- `dapr-pubsub.yaml`: Dapr pub/sub component for Kafka
- `dapr-statestore.yaml`: Dapr state store component
- `backend-deployment.yaml`: Backend service with Dapr sidecar
- `frontend-deployment.yaml`: Frontend service with Dapr sidecar

### Helm Chart
- Complete Helm chart in `todo-helm-chart/` directory
- Parameterized configurations for easy customization
- Proper Dapr integration annotations

## Prerequisites

Before deploying, ensure you have:
- **Minikube** (v1.38.0 or later)
- **kubectl** (v1.28 or later)
- **Helm** (v3.0 or later)
- **Dapr CLI** (v1.10 or later)
- **Docker Desktop** (with Kubernetes enabled) or **Hyper-V enabled**

## Deployment Steps

### 1. Start Minikube

Choose one of the following based on your system configuration:

**Option A: Using Docker Driver (requires Docker Desktop running)**
```bash
minikube start --driver=docker --memory=4096 --cpus=2
```

**Option B: Using Hyper-V Driver (requires Administrator privileges)**
```powershell
minikube start --driver=hyperv --memory=4096 --cpus=2
```

### 2. Deploy the Solution

Run the deployment script:
```powershell
# Navigate to the Phase V directory
cd "C:\Users\hp\Desktop\Q04, HACKATHON,PHASES\Phase # 05-"

# Execute the deployment script
.\deploy-phase-v.ps1
```

Or deploy manually using the following steps:

#### 2a. Create Namespaces
```bash
kubectl create namespace kafka
kubectl create namespace todo-app
```

#### 2b. Install Dapr
```bash
dapr init -k
```

#### 2c. Install Strimzi Kafka Operator
```bash
kubectl create -f https://strimzi.io/install/latest?namespace=kafka -n kafka
kubectl wait --for=condition=ready pod -l name=strimzi-cluster-operator -n kafka --timeout=300s
```

#### 2d. Deploy Kafka Cluster
```bash
kubectl apply -f ./kafka-cluster.yaml
kubectl wait kafka/my-cluster --for=condition=Ready --timeout=600s
```

#### 2e. Create Kafka Topics
```bash
kubectl apply -f ./kafka-topics.yaml
```

#### 2f. Deploy Dapr Components
```bash
kubectl apply -f ./dapr-pubsub.yaml -n todo-app
kubectl apply -f ./dapr-statestore.yaml -n todo-app
```

#### 2g. Deploy Application
```bash
kubectl apply -f ./backend-deployment.yaml
kubectl apply -f ./frontend-deployment.yaml
```

#### 2h. Wait for Deployments to be Ready
```bash
kubectl wait --for=condition=ready pod -l app=todo-backend -n todo-app --timeout=300s
kubectl wait --for=condition=ready pod -l app=todo-frontend -n todo-app --timeout=300s
```

### 3. Access the Application

After successful deployment:

**Option 1: Using Minikube Service**
```bash
minikube service <frontend-service-name> -n todo-app
```

**Option 2: Using Port Forwarding**
```bash
kubectl port-forward svc/<frontend-service-name> 8080:80 -n todo-app
```
Then access the application at `http://localhost:8080`

## Verification

### Check All Pods
```bash
kubectl get pods -n kafka
kubectl get pods -n todo-app
```

### Check Dapr Sidecars
```bash
kubectl get pods -n todo-app -o=jsonpath='{range .items[*]}{@.metadata.name}:{@.spec.containers[*].name}{"\n"}{end}'
```

### Check Kafka Topics
```bash
kubectl get kafkatopics -n kafka
```

### View Application Logs
```bash
kubectl logs -l app=todo-backend -n todo-app
kubectl logs -l app=todo-frontend -n todo-app
```

## Advanced Features Testing

Once the application is running, you can test the following features:

1. **Recurring Tasks**: Create tasks that repeat on a schedule
2. **Due Dates & Reminders**: Set due dates and receive notifications
3. **Priorities**: Assign and filter by task priorities
4. **Tags**: Organize tasks with custom tags
5. **Search**: Use full-text search to find tasks
6. **Filter & Sort**: Apply multiple filters and sorting options

## Troubleshooting

### Common Issues

1. **Connection Timeout Errors**: Ensure Minikube is running and accessible
2. **Insufficient Resources**: Increase Minikube memory and CPU allocation
3. **Dapr Not Initialized**: Run `dapr init -k` to initialize Dapr in Kubernetes mode
4. **Kafka Not Ready**: Check Strimzi operator logs: `kubectl logs -l name=strimzi-cluster-operator -n kafka`

### Useful Commands

```bash
# Check Minikube status
minikube status

# Check all resources in kafka namespace
kubectl get all -n kafka

# Check all resources in todo-app namespace
kubectl get all -n todo-app

# Get detailed information about Kafka cluster
kubectl describe kafka my-cluster -n kafka

# Check Dapr sidecar injection
kubectl describe pod <pod-name> -n todo-app
```

## Cleanup

To remove all resources:
```bash
kubectl delete namespace kafka todo-app
minikube delete
```

## Scaling and Production Considerations

For production deployments, consider:

1. **Persistent Storage**: Replace ephemeral storage with persistent volumes
2. **Resource Limits**: Set appropriate CPU and memory limits
3. **Security**: Enable TLS for Kafka and implement proper RBAC
4. **Monitoring**: Deploy Prometheus and Grafana for metrics
5. **Backup Strategy**: Implement backup solutions for Kafka and state stores
6. **High Availability**: Increase replica counts for critical components

## Technologies Used

- **Kubernetes**: Container orchestration
- **Minikube**: Local Kubernetes environment
- **Strimzi**: Kafka on Kubernetes
- **Dapr**: Distributed Application Runtime
- **Helm**: Package manager for Kubernetes
- **Kafka**: Distributed streaming platform
- **Redis**: State management (placeholder configuration)