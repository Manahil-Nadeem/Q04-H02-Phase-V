# Phase V Deployment Script (PowerShell)
# This script automates the deployment of the Advanced Cloud Todo Chatbot

Write-Host "Phase V - Advanced Cloud Todo Chatbot Deployment Script"
Write-Host "======================================================"

# Function to check if a command exists
function Test-Command {
    param($cmd)
    $exists = $null -ne (Get-Command $cmd -ErrorAction SilentlyContinue)
    return $exists
}

# Check prerequisites
Write-Host "Checking prerequisites..."

if (!(Test-Command "minikube")) {
    Write-Host "ERROR: minikube is not installed" -ForegroundColor Red
    exit 1
}

if (!(Test-Command "kubectl")) {
    Write-Host "ERROR: kubectl is not installed" -ForegroundColor Red
    exit 1
}

if (!(Test-Command "helm")) {
    Write-Host "ERROR: helm is not installed" -ForegroundColor Red
    exit 1
}

# Check if we can connect to Kubernetes
try {
    kubectl cluster-info | Out-Null
} catch {
    Write-Host "ERROR: Cannot connect to Kubernetes cluster" -ForegroundColor Red
    Write-Host "Please start Minikube first:" -ForegroundColor Yellow
    Write-Host "  minikube start --driver=docker --memory=4096 --cpus=2" -ForegroundColor Yellow
    Write-Host "OR if using Hyper-V (run as Administrator):" -ForegroundColor Yellow
    Write-Host "  minikube start --driver=hyperv --memory=4096 --cpus=2" -ForegroundColor Yellow
    exit 1
}

Write-Host "Prerequisites check passed!" -ForegroundColor Green

# Create namespaces
Write-Host "Creating namespaces..."
kubectl create namespace kafka --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace todo-app --dry-run=client -o yaml | kubectl apply -f -

# Install Dapr if not already installed
Write-Host "Checking Dapr installation..."
try {
    kubectl get namespace dapr-system | Out-Null
    Write-Host "Dapr already installed" -ForegroundColor Green
} catch {
    Write-Host "Installing Dapr..." -ForegroundColor Yellow
    dapr init -k
}

# Install Strimzi Kafka operator
Write-Host "Installing Strimzi Kafka operator..."
kubectl create -f https://strimzi.io/install/latest?namespace=kafka -n kafka

Write-Host "Waiting for Strimzi operator to be ready..."
kubectl wait --for=condition=ready pod -l name=strimzi-cluster-operator -n kafka --timeout=300s

# Deploy Kafka cluster
Write-Host "Deploying Kafka cluster..."
kubectl apply -f ./kafka-cluster.yaml

# Wait for Kafka to be ready
Write-Host "Waiting for Kafka cluster to be ready..."
kubectl wait kafka/my-cluster --for=condition=Ready --timeout=600s

# Create Kafka topics
Write-Host "Creating Kafka topics..."
kubectl apply -f ./kafka-topics.yaml

# Deploy Dapr components
Write-Host "Deploying Dapr components..."
kubectl apply -f ./dapr-pubsub.yaml -n todo-app
kubectl apply -f ./dapr-statestore.yaml -n todo-app

# Deploy the application
Write-Host "Deploying Todo Chatbot application..."
kubectl apply -f ./backend-deployment.yaml
kubectl apply -f ./frontend-deployment.yaml

# Wait for deployments to be ready
Write-Host "Waiting for deployments to be ready..."
kubectl wait --for=condition=ready pod -l app=todo-backend -n todo-app --timeout=300s
kubectl wait --for=condition=ready pod -l app=todo-frontend -n todo-app --timeout=300s

# Get frontend service name
$frontendSvcName = $(kubectl get svc -l app=todo-frontend -n todo-app -o jsonpath='{.items[0].metadata.name}')

Write-Host ""
Write-Host "Deployment completed successfully!" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Green
Write-Host "Frontend service name: $frontendSvcName" -ForegroundColor Green
Write-Host ""
Write-Host "To access the service:" -ForegroundColor Yellow
Write-Host "  minikube service $frontendSvcName -n todo-app" -ForegroundColor Yellow
Write-Host ""
Write-Host "Or use port forwarding:" -ForegroundColor Yellow
Write-Host "  kubectl port-forward svc/$frontendSvcName 8080:80 -n todo-app" -ForegroundColor Yellow
Write-Host "Then access at http://localhost:8080" -ForegroundColor Yellow