# PowerShell script to verify deployment status

Write-Host "Verifying deployment status..." -ForegroundColor Green

# Check deployments
Write-Host "`nChecking deployments..." -ForegroundColor Yellow
kubectl get deployments

# Check services
Write-Host "`nChecking services..." -ForegroundColor Yellow
kubectl get services

# Check pods
Write-Host "`nChecking pods..." -ForegroundColor Yellow
kubectl get pods

# Check pod logs for any issues
Write-Host "`nChecking pod logs..." -ForegroundColor Yellow
$podNames = kubectl get pods --template '{{range .items}}{{.metadata.name}}{{" "}}{{end}}'
foreach ($pod in $podNames.Split(" ")) {
    if ($pod -ne "") {
        Write-Host "`nLogs for pod: $pod" -ForegroundColor Cyan
        kubectl logs $pod
    }
}

# Check if services are accessible
Write-Host "`nChecking service accessibility..." -ForegroundColor Yellow
$frontendService = kubectl get service todo-frontend -o jsonpath='{.spec.clusterIP}:{.spec.ports[0].port}'
$backendService = kubectl get service todo-backend -o jsonpath='{.spec.clusterIP}:{.spec.ports[0].port}'

Write-Host "Frontend service IP:Port: $frontendService" -ForegroundColor Cyan
Write-Host "Backend service IP:Port: $backendService" -ForegroundColor Cyan

Write-Host "`nVerification completed!" -ForegroundColor Green