# Phase V - Deployment Checklist

## Pre-Deployment Requirements

### Infrastructure
- [ ] Minikube cluster running with sufficient resources (4GB+ RAM, 2+ CPUs)
- [ ] Docker Desktop running (if using Docker driver) OR Hyper-V enabled (if using Hyper-V driver)
- [ ] Administrator privileges (if using Hyper-V driver)
- [ ] Network connectivity to pull images from Docker Hub and other registries

### Tools Verification
- [ ] `minikube` installed and accessible from command line
- [ ] `kubectl` installed and accessible from command line
- [ ] `helm` installed and accessible from command line
- [ ] `dapr` CLI installed and accessible from command line
- [ ] `git` installed and accessible from command line

### System Resources
- [ ] At least 8GB free disk space
- [ ] At least 6GB available RAM (in addition to system requirements)
- [ ] Stable internet connection

## Deployment Steps

### 1. Environment Setup
- [ ] Start Minikube: `minikube start --driver=docker --memory=4096 --cpus=2` (or appropriate driver)
- [ ] Verify cluster connectivity: `kubectl cluster-info`
- [ ] Verify nodes: `kubectl get nodes`
- [ ] Install Dapr: `dapr init -k`
- [ ] Verify Dapr: `dapr status -k`

### 2. Namespace Creation
- [ ] Create kafka namespace: `kubectl create namespace kafka`
- [ ] Create todo-app namespace: `kubectl create namespace todo-app`
- [ ] Verify namespaces: `kubectl get namespaces`

### 3. Kafka Infrastructure
- [ ] Install Strimzi operator: `kubectl create -f https://strimzi.io/install/latest?namespace=kafka -n kafka`
- [ ] Wait for operator: `kubectl wait --for=condition=ready pod -l name=strimzi-cluster-operator -n kafka --timeout=300s`
- [ ] Deploy Kafka cluster: `kubectl apply -f kafka-cluster.yaml`
- [ ] Wait for Kafka: `kubectl wait kafka/my-cluster --for=condition=Ready --timeout=600s`
- [ ] Create Kafka topics: `kubectl apply -f kafka-topics.yaml`
- [ ] Verify topics: `kubectl get kafkatopics -n kafka`

### 4. Dapr Components
- [ ] Deploy pub/sub component: `kubectl apply -f dapr-pubsub.yaml -n todo-app`
- [ ] Deploy state store component: `kubectl apply -f dapr-statestore.yaml -n todo-app`
- [ ] Verify Dapr components: `kubectl get components.dapr.io -n todo-app`

### 5. Application Deployment
- [ ] Deploy backend: `kubectl apply -f backend-deployment.yaml`
- [ ] Deploy frontend: `kubectl apply -f frontend-deployment.yaml`
- [ ] Wait for backend: `kubectl wait --for=condition=ready pod -l app=todo-backend -n todo-app --timeout=300s`
- [ ] Wait for frontend: `kubectl wait --for=condition=ready pod -l app=todo-frontend -n todo-app --timeout=300s`

### 6. Service Exposure
- [ ] Verify services: `kubectl get svc -n todo-app`
- [ ] Access frontend: `minikube service <frontend-service-name> -n todo-app`
- [ ] Or use port forwarding: `kubectl port-forward svc/<frontend-service-name> 8080:80 -n todo-app`

## Post-Deployment Verification

### System Health Checks
- [ ] All Kafka pods running: `kubectl get pods -n kafka`
- [ ] All application pods running: `kubectl get pods -n todo-app`
- [ ] All Dapr sidecars injected: `kubectl get pods -n todo-app -o=jsonpath='{range .items[*]}{@.metadata.name}:{@.spec.containers[*].name}{"\n"}{end}'`
- [ ] Services accessible: `kubectl get svc -n todo-app`

### Functionality Tests
- [ ] Backend API accessible: `kubectl exec -it <backend-pod> -n todo-app -- curl localhost:8080/health`
- [ ] Frontend accessible via browser
- [ ] Dapr sidecars communicating: `kubectl logs <backend-pod> -n todo-app -c daprd`
- [ ] Kafka connectivity: Check backend logs for Kafka connection success

### Advanced Features Verification
- [ ] Recurring tasks creation works
- [ ] Due date reminders are scheduled
- [ ] Priority assignments work correctly
- [ ] Tagging system functions properly
- [ ] Search functionality returns results
- [ ] Filter and sort options work
- [ ] Real-time synchronization between clients

### Monitoring and Logging
- [ ] Application logs accessible: `kubectl logs -l app=todo-backend -n todo-app`
- [ ] Dapr logs accessible: `kubectl logs -l app=todo-backend -n todo-app -c daprd`
- [ ] Metrics endpoint available
- [ ] Health check endpoints responding

## Rollback Plan
- [ ] Document current state before making changes
- [ ] Have commands ready to delete deployments: `kubectl delete -f backend-deployment.yaml` and `kubectl delete -f frontend-deployment.yaml`
- [ ] Know how to scale down deployments: `kubectl scale deployment <deployment-name> --replicas=0 -n todo-app`
- [ ] Understand how to restore previous versions if needed

## Troubleshooting Common Issues

### Connectivity Problems
- [ ] Verify Minikube status: `minikube status`
- [ ] Check if cluster is paused: `minikube start` if needed
- [ ] Verify Docker daemon running (if using Docker driver)

### Resource Issues
- [ ] Check node resources: `kubectl describe nodes`
- [ ] Verify pod resource requests/limits
- [ ] Scale down other applications if needed

### Dapr Issues
- [ ] Verify Dapr system pods: `kubectl get pods -n dapr-system`
- [ ] Check Dapr logs: `kubectl logs -l app=dapr-operator -n dapr-system`
- [ ] Verify sidecar injection annotation is present

### Kafka Issues
- [ ] Check Strimzi operator logs: `kubectl logs -l name=strimzi-cluster-operator -n kafka`
- [ ] Verify Kafka cluster status: `kubectl describe kafka my-cluster -n kafka`
- [ ] Check Kafka pod logs: `kubectl logs <kafka-pod-name> -n kafka`

## Performance Validation
- [ ] Measure API response times
- [ ] Verify concurrent user handling
- [ ] Check memory and CPU usage under load
- [ ] Validate database connection pooling

## Security Validation
- [ ] Verify secrets are properly masked in logs
- [ ] Check that no sensitive information is exposed in configuration
- [ ] Validate authentication and authorization mechanisms
- [ ] Confirm encrypted communication between services

## Documentation Updates
- [ ] Update deployment documentation with any changes made
- [ ] Record specific versions of components used
- [ ] Note any custom configurations applied
- [ ] Document any issues encountered and their solutions