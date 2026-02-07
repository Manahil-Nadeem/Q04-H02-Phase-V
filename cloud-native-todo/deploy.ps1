# PowerShell script to deploy Todo Chatbot to Minikube

# Check if Minikube is installed
Write-Host "Checking if Minikube is installed..." -ForegroundColor Yellow
if (!(Get-Command minikube -ErrorAction SilentlyContinue)) {
    Write-Host "Minikube is not installed. Please install Minikube first." -ForegroundColor Red
    exit 1
}

# Check if kubectl is installed
Write-Host "Checking if kubectl is installed..." -ForegroundColor Yellow
if (!(Get-Command kubectl -ErrorAction SilentlyContinue)) {
    Write-Host "kubectl is not installed. Please install kubectl first." -ForegroundColor Red
    exit 1
}

# Check if Helm is installed
Write-Host "Checking if Helm is installed..." -ForegroundColor Yellow
if (!(Get-Command helm -ErrorAction SilentlyContinue)) {
    Write-Host "Helm is not installed. Please install Helm first." -ForegroundColor Red
    exit 1
}

# Start Minikube
Write-Host "Starting Minikube..." -ForegroundColor Green
minikube start

# Wait for Minikube to be ready
Write-Host "Waiting for Minikube to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Build Docker images for frontend and backend
Write-Host "Building Docker images for frontend and backend..." -ForegroundColor Green

# Set Docker environment to use Minikube's Docker daemon
minikube docker-env | Invoke-Expression

# Build frontend image
Write-Host "Building frontend image..." -ForegroundColor Yellow
docker build -t todo-frontend:latest ./cloud-native-todo/frontend

# Build backend image
Write-Host "Building backend image..." -ForegroundColor Yellow
docker build -t todo-backend:latest ./cloud-native-todo/backend

# Deploy backend first
Write-Host "Deploying backend to Minikube..." -ForegroundColor Green
helm install todo-backend ./cloud-native-todo/helm-charts/todo-backend

# Wait for backend to be ready
Write-Host "Waiting for backend to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

# Deploy frontend
Write-Host "Deploying frontend to Minikube..." -ForegroundColor Green
helm install todo-frontend ./cloud-native-todo/helm-charts/todo-frontend

# Wait for frontend to be ready
Write-Host "Waiting for frontend to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

# Expose frontend service to access via browser
Write-Host "Exposing frontend service..." -ForegroundColor Green
kubectl expose deployment todo-frontend --type=NodePort --port=3000 --name=todo-frontend-service

# Get the URL to access the application
Write-Host "Getting Minikube service URL..." -ForegroundColor Yellow
$frontendUrl = minikube service todo-frontend-service --url
Write-Host "Todo Chatbot frontend is available at: $frontendUrl" -ForegroundColor Cyan

# Show deployment status
Write-Host "Deployment status:" -ForegroundColor Green
kubectl get deployments
kubectl get services
kubectl get pods

Write-Host "Deployment completed successfully!" -ForegroundColor Green
Write-Host "Access the Todo Chatbot at: $frontendUrl" -ForegroundColor Cyan