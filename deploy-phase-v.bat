#!/bin/bash
# Phase V Deployment Script
# This script automates the deployment of the Advanced Cloud Todo Chatbot

set -e  # Exit on any error

echo "Phase V - Advanced Cloud Todo Chatbot Deployment Script"
echo "======================================================"

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
echo "Checking prerequisites..."
if ! command_exists minikube; then
    echo "ERROR: minikube is not installed"
    exit 1
fi

if ! command_exists kubectl; then
    echo "ERROR: kubectl is not installed"
    exit 1
fi

if ! command_exists helm; then
    echo "ERROR: helm is not installed"
    exit 1
fi

# Check if we can connect to Kubernetes
if ! kubectl cluster-info &>/dev/null; then
    echo "ERROR: Cannot connect to Kubernetes cluster"
    echo "Please start Minikube first:"
    echo "  minikube start --driver=docker --memory=4096 --cpus=2"
    echo "OR if using Hyper-V (run as Administrator):"
    echo "  minikube start --driver=hyperv --memory=4096 --cpus=2"
    exit 1
fi

echo "Prerequisites check passed!"

# Create namespaces
echo "Creating namespaces..."
kubectl create namespace kafka --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace todo-app --dry-run=client -o yaml | kubectl apply -f -

# Install Dapr if not already installed
echo "Checking Dapr installation..."
if ! kubectl get namespace dapr-system &>/dev/null; then
    echo "Installing Dapr..."
    dapr init -k
else
    echo "Dapr already installed"
fi

# Install Strimzi Kafka operator
echo "Installing Strimzi Kafka operator..."
kubectl create -f https://strimzi.io/install/latest?namespace=kafka -n kafka

echo "Waiting for Strimzi operator to be ready..."
kubectl wait --for=condition=ready pod -l name=strimzi-cluster-operator -n kafka --timeout=300s

# Deploy Kafka cluster
echo "Deploying Kafka cluster..."
kubectl apply -f ./kafka-cluster.yaml

# Wait for Kafka to be ready
echo "Waiting for Kafka cluster to be ready..."
kubectl wait kafka/my-cluster --for=condition=Ready --timeout=600s

# Create Kafka topics
echo "Creating Kafka topics..."
kubectl apply -f ./kafka-topics.yaml

# Deploy Dapr components
echo "Deploying Dapr components..."
kubectl apply -f ./dapr-pubsub.yaml -n todo-app
kubectl apply -f ./dapr-statestore.yaml -n todo-app

# Deploy the application
echo "Deploying Todo Chatbot application..."
kubectl apply -f ./backend-deployment.yaml
kubectl apply -f ./frontend-deployment.yaml

# Wait for deployments to be ready
echo "Waiting for deployments to be ready..."
kubectl wait --for=condition=ready pod -l app=todo-backend -n todo-app --timeout=300s
kubectl wait --for=condition=ready pod -l app=todo-frontend -n todo-app --timeout=300s

# Get frontend service IP
echo "Getting frontend service information..."
FRONTEND_SVC=$(kubectl get svc -l app=todo-frontend -n todo-app -o jsonpath='{.items[0].spec.clusterIP}')
FRONTEND_PORT=$(kubectl get svc -l app=todo-frontend -n todo-app -o jsonpath='{.items[0].spec.ports[0].port}')

echo ""
echo "Deployment completed successfully!"
echo "=================================="
echo "Frontend URL: http://$FRONTEND_SVC:$FRONTEND_PORT"
echo ""
echo "To access the service externally, you may need to expose it:"
echo "  kubectl port-forward svc/$(kubectl get svc -l app=todo-frontend -n todo-app -o jsonpath='{.items[0].metadata.name}') 8080:80 -n todo-app"
echo ""
echo "Or if using LoadBalancer service type in Minikube:"
echo "  minikube service $(kubectl get svc -l app=todo-frontend -n todo-app -o jsonpath='{.items[0].metadata.name}') -n todo-app"