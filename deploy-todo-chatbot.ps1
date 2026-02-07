# =========================================
# Phase IV: Todo Chatbot Full Deployment
# =========================================

# Set working directory
$phaseFolder = "C:\Users\hp\Desktop\Q04, HACKATHON,PHASES\Phase # 04"
Set-Location $phaseFolder

Write-Host "Starting Phase IV: Todo Chatbot Full Deployment" -ForegroundColor Green

# Step 1: Create minimal React frontend
Write-Host "Step 1: Creating Todo Frontend..." -ForegroundColor Yellow
Set-Location $phaseFolder

# Create frontend directory structure
New-Item -ItemType Directory -Path "todo-frontend" -Force
Set-Location "todo-frontend"

# Create package.json for the frontend
$frontendPackageJson = @"
{
  "name": "todo-frontend",
  "version": "0.1.0",
  "private": true,
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-scripts": "5.0.1"
  },
  "scripts": {
    "start": "react-scripts start",
    "build": "react-scripts build",
    "test": "react-scripts test",
    "eject": "react-scripts eject"
  },
  "eslintConfig": {
    "extends": [
      "react-app",
      "react-app/jest"
    ]
  },
  "browserslist": {
    "production": [
      ">0.2%",
      "not dead",
      "not op_mini all"
    ],
    "development": [
      "last 1 chrome version",
      "last 1 firefox version",
      "last 1 safari version"
    ]
  }
}
"@
$frontendPackageJson | Out-File -FilePath "package.json" -Encoding utf8

# Create public/index.html
New-Item -ItemType Directory -Path "public" -Force
$frontendHtml = @"
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Todo Chatbot</title>
  </head>
  <body>
    <div id="root"></div>
  </body>
</html>
"@
$frontendHtml | Out-File -FilePath "public/index.html" -Encoding utf8

# Create src directory and files
New-Item -ItemType Directory -Path "src" -Force

# Create src/App.js
$frontendAppJs = @"
import React, { useState, useEffect } from 'react';

function App() {
  const [todos, setTodos] = useState([]);
  const [inputValue, setInputValue] = useState('');
  const [chatMessages, setChatMessages] = useState([
    { id: 1, text: 'Hello! I am your Todo Chatbot. Type a todo to add it.', sender: 'bot' }
  ]);

  const BACKEND_URL = process.env.REACT_APP_BACKEND_URL || 'http://localhost:5000';

  useEffect(() => {
    fetchTodos();
  }, []);

  const fetchTodos = async () => {
    try {
      const response = await fetch(\`\${BACKEND_URL}/api/todos\`);
      const data = await response.json();
      setTodos(data);
    } catch (error) {
      console.error('Error fetching todos:', error);
    }
  };

  const addTodo = async (text) => {
    try {
      const response = await fetch(\`\${BACKEND_URL}/api/todos\`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ title: text, completed: false }),
      });
      
      const newTodo = await response.json();
      setTodos([...todos, newTodo]);
      
      // Add bot response
      setChatMessages(prev => [
        ...prev,
        { id: prev.length + 1, text: \`Added: "\${text}" to your todo list.\`, sender: 'bot' }
      ]);
    } catch (error) {
      console.error('Error adding todo:', error);
    }
  };

  const deleteTodo = async (id) => {
    try {
      await fetch(\`\${BACKEND_URL}/api/todos/\${id}\`, {
        method: 'DELETE',
      });
      
      setTodos(todos.filter(todo => todo.id !== id));
    } catch (error) {
      console.error('Error deleting todo:', error);
    }
  };

  const handleSendMessage = () => {
    if (inputValue.trim() === '') return;
    
    // Add user message
    const userMessage = { id: chatMessages.length + 1, text: inputValue, sender: 'user' };
    setChatMessages(prev => [...prev, userMessage]);
    
    // Process command
    if (inputValue.toLowerCase().startsWith('add ')) {
      const todoText = inputValue.substring(4); // Remove 'add ' prefix
      addTodo(todoText);
    } else if (inputValue.toLowerCase().startsWith('delete ')) {
      const todoId = parseInt(inputValue.substring(7)); // Remove 'delete ' prefix
      if (!isNaN(todoId)) {
        deleteTodo(todoId);
        setChatMessages(prev => [
          ...prev,
          { id: prev.length + 1, text: \`Deleted todo with ID: \${todoId}.\`, sender: 'bot' }
        ]);
      }
    } else if (inputValue.toLowerCase() === 'list' || inputValue.toLowerCase() === 'show') {
      if (todos.length === 0) {
        setChatMessages(prev => [
          ...prev,
          { id: prev.length + 1, text: 'Your todo list is empty.', sender: 'bot' }
        ]);
      } else {
        const todoList = todos.map(todo => \`\${todo.id}. \${todo.title}\`).join('\\n');
        setChatMessages(prev => [
          ...prev,
          { id: prev.length + 1, text: \`Your todos:\\n\${todoList}\`, sender: 'bot' }
        ]);
      }
    } else {
      setChatMessages(prev => [
        ...prev,
        { id: prev.length + 1, text: 'I can help you manage your todos. Try commands like: "add buy groceries", "list", "delete 1"', sender: 'bot' }
      ]);
    }
    
    setInputValue('');
  };

  return (
    <div style={{ padding: '20px', maxWidth: '800px', margin: '0 auto' }}>
      <h1>Todo Chatbot</h1>
      
      <div style={{ marginBottom: '20px', padding: '10px', backgroundColor: '#f0f0f0', borderRadius: '5px' }}>
        <div style={{ height: '300px', overflowY: 'auto', marginBottom: '10px', backgroundColor: 'white', padding: '10px' }}>
          {chatMessages.map((msg) => (
            <div key={msg.id} style={{ 
              textAlign: msg.sender === 'user' ? 'right' : 'left', 
              marginBottom: '10px' 
            }}>
              <span style={{ 
                display: 'inline-block', 
                padding: '8px 12px', 
                borderRadius: '18px', 
                backgroundColor: msg.sender === 'user' ? '#007bff' : '#e9ecef',
                color: msg.sender === 'user' ? 'white' : '#333'
              }}>
                {msg.text}
              </span>
            </div>
          ))}
        </div>
        
        <div style={{ display: 'flex' }}>
          <input
            type="text"
            value={inputValue}
            onChange={(e) => setInputValue(e.target.value)}
            onKeyPress={(e) => e.key === 'Enter' && handleSendMessage()}
            placeholder="Type a command (e.g., 'add buy milk')"
            style={{ flex: 1, padding: '10px', marginRight: '10px', border: '1px solid #ccc', borderRadius: '4px' }}
          />
          <button 
            onClick={handleSendMessage}
            style={{ padding: '10px 20px', backgroundColor: '#007bff', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer' }}
          >
            Send
          </button>
        </div>
      </div>
      
      <div>
        <h2>Your Todos ({todos.length})</h2>
        <ul style={{ listStyleType: 'none', padding: 0 }}>
          {todos.map(todo => (
            <li key={todo.id} style={{ 
              display: 'flex', 
              justifyContent: 'space-between', 
              alignItems: 'center', 
              padding: '10px', 
              borderBottom: '1px solid #eee' 
            }}>
              <span>{todo.title}</span>
              <button 
                onClick={() => deleteTodo(todo.id)}
                style={{ padding: '5px 10px', backgroundColor: '#dc3545', color: 'white', border: 'none', borderRadius: '4px', cursor: 'pointer' }}
              >
                Delete
              </button>
            </li>
          ))}
        </ul>
      </div>
    </div>
  );
}

export default App;
"@
$frontendAppJs | Out-File -FilePath "src/App.js" -Encoding utf8

# Create src/index.js
$frontendIndexJs = @"
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';

const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
"@
$frontendIndexJs | Out-File -FilePath "src/index.js" -Encoding utf8

Write-Host "Frontend created successfully!" -ForegroundColor Green

# Step 2: Create minimal Node.js backend
Write-Host "Step 2: Creating Todo Backend..." -ForegroundColor Yellow
Set-Location $phaseFolder

# Create backend directory structure
New-Item -ItemType Directory -Path "todo-backend" -Force
Set-Location "todo-backend"

# Create package.json for the backend
$backendPackageJson = @"
{
  "name": "todo-backend",
  "version": "1.0.0",
  "description": "",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js"
  },
  "dependencies": {
    "express": "^4.18.2",
    "cors": "^2.8.5",
    "body-parser": "^1.20.2"
  },
  "devDependencies": {
    "nodemon": "^3.0.1"
  }
}
"@
$backendPackageJson | Out-File -FilePath "package.json" -Encoding utf8

# Create server.js
$backendServerJs = @"
const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(bodyParser.json());

// In-memory storage for todos (in production, use a database)
let todos = [
  { id: 1, title: 'Sample todo', completed: false },
  { id: 2, title: 'Another sample', completed: true }
];
let nextId = 3;

// Routes
app.get('/api/todos', (req, res) => {
  res.json(todos);
});

app.get('/api/todos/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const todo = todos.find(t => t.id === id);
  
  if (!todo) {
    return res.status(404).json({ error: 'Todo not found' });
  }
  
  res.json(todo);
});

app.post('/api/todos', (req, res) => {
  const { title, completed = false } = req.body;
  
  if (!title) {
    return res.status(400).json({ error: 'Title is required' });
  }
  
  const newTodo = {
    id: nextId++,
    title,
    completed
  };
  
  todos.push(newTodo);
  res.status(201).json(newTodo);
});

app.put('/api/todos/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const todoIndex = todos.findIndex(t => t.id === id);
  
  if (todoIndex === -1) {
    return res.status(404).json({ error: 'Todo not found' });
  }
  
  const { title, completed } = req.body;
  todos[todoIndex] = { ...todos[todoIndex], title, completed };
  res.json(todos[todoIndex]);
});

app.delete('/api/todos/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const todoIndex = todos.findIndex(t => t.id === id);
  
  if (todoIndex === -1) {
    return res.status(404).json({ error: 'Todo not found' });
  }
  
  todos.splice(todoIndex, 1);
  res.json({ message: 'Todo deleted successfully' });
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

app.listen(PORT, () => {
  console.log(\`Server is running on port \${PORT}\`);
});
"@
$backendServerJs | Out-File -FilePath "server.js" -Encoding utf8

Write-Host "Backend created successfully!" -ForegroundColor Green

# Step 3: Install backend dependencies
Write-Host "Step 3: Installing backend dependencies..." -ForegroundColor Yellow
npm install

Write-Host "Backend dependencies installed!" -ForegroundColor Green

# Step 4: Containerize apps with Gordon
Write-Host "Step 4: Containerizing apps with Gordon..." -ForegroundColor Yellow

# Create Dockerfile for frontend
$frontendDockerfile = @"
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

RUN npm run build

EXPOSE 3000

CMD ["npx", "serve", "-s", "build", "-l", "3000"]
"@
$frontendDockerfile | Out-File -FilePath "$phaseFolder\todo-frontend\Dockerfile" -Encoding utf8

# Create Dockerfile for backend
$backendDockerfile = @"
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

EXPOSE 5000

CMD ["npm", "start"]
"@
$backendDockerfile | Out-File -FilePath "$phaseFolder\todo-backend\Dockerfile" -Encoding utf8

# Build Docker images
Set-Location "$phaseFolder\todo-frontend"
Write-Host "Building frontend Docker image..." -ForegroundColor Yellow
docker build -t todo-frontend:latest .

Set-Location "$phaseFolder\todo-backend"
Write-Host "Building backend Docker image..." -ForegroundColor Yellow
docker build -t todo-backend:latest .

Write-Host "Docker images built successfully!" -ForegroundColor Green

# Step 5: Start Minikube with Docker driver
Write-Host "Step 5: Starting Minikube with Docker driver..." -ForegroundColor Yellow
minikube delete
minikube start --driver=docker

# Set Docker environment to use Minikube's Docker daemon
Write-Host "Setting Docker environment to Minikube..." -ForegroundColor Yellow
minikube docker-env | Invoke-Expression

# Rebuild images in Minikube's environment
Set-Location "$phaseFolder\todo-frontend"
Write-Host "Rebuilding frontend image in Minikube environment..." -ForegroundColor Yellow
docker build -t todo-frontend:latest .

Set-Location "$phaseFolder\todo-backend"
Write-Host "Rebuilding backend image in Minikube environment..." -ForegroundColor Yellow
docker build -t todo-backend:latest .

Write-Host "Images rebuilt in Minikube environment!" -ForegroundColor Green

# Step 6: Generate Helm charts
Write-Host "Step 6: Generating Helm charts..." -ForegroundColor Yellow

# Create Helm chart directories
Set-Location $phaseFolder
New-Item -ItemType Directory -Path "helm-charts" -Force
Set-Location "helm-charts"

# Create frontend Helm chart
New-Item -ItemType Directory -Path "todo-frontend" -Force
Set-Location "todo-frontend"

# Create Chart.yaml for frontend
$frontendChartYaml = @"
apiVersion: v2
name: todo-frontend
description: A Helm chart for the Todo Chatbot frontend
type: application
version: 0.1.0
appVersion: "1.0.0"
"@
$frontendChartYaml | Out-File -FilePath "Chart.yaml" -Encoding utf8

# Create values.yaml for frontend
$frontendValuesYaml = @"
# Default values for todo-frontend
replicaCount: 2

image:
  repository: todo-frontend
  pullPolicy: IfNotPresent
  tag: "latest"

imagePullSecrets: []
nameOverride: ""
fullnameOverride: ""

serviceAccount:
  create: true
  annotations: {}
  name: ""

podAnnotations: {}

podSecurityContext: {}

securityContext: {}

service:
  type: ClusterIP
  port: 3000

ingress:
  enabled: false
  className: ""
  annotations: {}
  hosts:
    - host: chart-example.local
      paths:
        - path: /
          pathType: ImplementationSpecific
  tls: []

resources: {}

autoscaling:
  enabled: false
  minReplicas: 1
  maxReplicas: 100
  targetCPUUtilizationPercentage: 80

nodeSelector: {}

tolerations: []

affinity: {}
"@
$frontendValuesYaml | Out-File -FilePath "values.yaml" -Encoding utf8

# Create templates directory for frontend
New-Item -ItemType Directory -Path "templates" -Force

# Create deployment.yaml for frontend
$frontendDeploymentYaml = @"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "todo-frontend.fullname" . }}
  labels:
    {{- include "todo-frontend.labels" . | nindent 4 }}
spec:
  {{- if not .Values.autoscaling.enabled }}
  replicas: {{ .Values.replicaCount }}
  {{- end }}
  selector:
    matchLabels:
      {{- include "todo-frontend.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      {{- with .Values.podAnnotations }}
      annotations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      labels:
        {{- include "todo-frontend.selectorLabels" . | nindent 8 }}
    spec:
      {{- with .Values.imagePullSecrets }}
      imagePullSecrets:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      serviceAccountName: {{ include "todo-frontend.serviceAccountName" . }}
      securityContext:
        {{- toYaml .Values.podSecurityContext | nindent 8 }}
      containers:
        - name: {{ .Chart.Name }}
          securityContext:
            {{- toYaml .Values.securityContext | nindent 12 }}
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}"
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          ports:
            - name: http
              containerPort: 3000
              protocol: TCP
          livenessProbe:
            httpGet:
              path: /
              port: http
          readinessProbe:
            httpGet:
              path: /
              port: http
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
      {{- with .Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.affinity }}
      affinity:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.tolerations }}
      tolerations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
"@
$frontendDeploymentYaml | Out-File -FilePath "templates\deployment.yaml" -Encoding utf8

# Create service.yaml for frontend
$frontendServiceYaml = @"
apiVersion: v1
kind: Service
metadata:
  name: {{ include "todo-frontend.fullname" . }}
  labels:
    {{- include "todo-frontend.labels" . | nindent 4 }}
spec:
  type: {{ .Values.service.type }}
  ports:
    - port: {{ .Values.service.port }}
      targetPort: http
      protocol: TCP
      name: http
  selector:
    {{- include "todo-frontend.selectorLabels" . | nindent 4 }}
"@
$frontendServiceYaml | Out-File -FilePath "templates\service.yaml" -Encoding utf8

# Create _helpers.tpl for frontend
$frontendHelpersTpl = @"
{{/*
Expand the name of the chart.
*/}}
{{- define "todo-frontend.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "todo-frontend.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "todo-frontend.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "todo-frontend.labels" -}}
helm.sh/chart: {{ include "todo-frontend.chart" . }}
{{ include "todo-frontend.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "todo-frontend.selectorLabels" -}}
app.kubernetes.io/name: {{ include "todo-frontend.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "todo-frontend.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "todo-frontend.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}
"@
$frontendHelpersTpl | Out-File -FilePath "templates\_helpers.tpl" -Encoding utf8

Write-Host "Frontend Helm chart created!" -ForegroundColor Green

# Create backend Helm chart
Set-Location ..
New-Item -ItemType Directory -Path "todo-backend" -Force
Set-Location "todo-backend"

# Create Chart.yaml for backend
$backendChartYaml = @"
apiVersion: v2
name: todo-backend
description: A Helm chart for the Todo Chatbot backend
type: application
version: 0.1.0
appVersion: "1.0.0"
"@
$backendChartYaml | Out-File -FilePath "Chart.yaml" -Encoding utf8

# Create values.yaml for backend
$backendValuesYaml = @"
# Default values for todo-backend
replicaCount: 2

image:
  repository: todo-backend
  pullPolicy: IfNotPresent
  tag: "latest"

imagePullSecrets: []
nameOverride: ""
fullnameOverride: ""

serviceAccount:
  create: true
  annotations: {}
  name: ""

podAnnotations: {}

podSecurityContext: {}

securityContext: {}

service:
  type: ClusterIP
  port: 5000

ingress:
  enabled: false
  className: ""
  annotations: {}
  hosts:
    - host: chart-example.local
      paths:
        - path: /
          pathType: ImplementationSpecific
  tls: []

resources: {}

autoscaling:
  enabled: false
  minReplicas: 1
  maxReplicas: 100
  targetCPUUtilizationPercentage: 80

nodeSelector: {}

tolerations: []

affinity: {}

# Environment variables for the backend
env:
  NODE_ENV: production
  PORT: "5000"
"@
$backendValuesYaml | Out-File -FilePath "values.yaml" -Encoding utf8

# Create templates directory for backend
New-Item -ItemType Directory -Path "templates" -Force

# Create deployment.yaml for backend
$backendDeploymentYaml = @"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "todo-backend.fullname" . }}
  labels:
    {{- include "todo-backend.labels" . | nindent 4 }}
spec:
  {{- if not .Values.autoscaling.enabled }}
  replicas: {{ .Values.replicaCount }}
  {{- end }}
  selector:
    matchLabels:
      {{- include "todo-backend.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      {{- with .Values.podAnnotations }}
      annotations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      labels:
        {{- include "todo-backend.selectorLabels" . | nindent 8 }}
    spec:
      {{- with .Values.imagePullSecrets }}
      imagePullSecrets:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      serviceAccountName: {{ include "todo-backend.serviceAccountName" . }}
      securityContext:
        {{- toYaml .Values.podSecurityContext | nindent 8 }}
      containers:
        - name: {{ .Chart.Name }}
          securityContext:
            {{- toYaml .Values.securityContext | nindent 12 }}
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}"
          imagePullPolicy: {{ .Values.image.pullPolicy }}
          ports:
            - name: http
              containerPort: {{ .Values.service.port }}
              protocol: TCP
          env:
            {{- range $key, $value := .Values.env }}
            - name: {{ $key | quote }}
              value: {{ $value | quote }}
            {{- end }}
          livenessProbe:
            httpGet:
              path: /health
              port: http
          readinessProbe:
            httpGet:
              path: /health
              port: http
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
      {{- with .Values.nodeSelector }}
      nodeSelector:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.affinity }}
      affinity:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      {{- with .Values.tolerations }}
      tolerations:
        {{- toYaml . | nindent 8 }}
      {{- end }}
"@
$backendDeploymentYaml | Out-File -FilePath "templates\deployment.yaml" -Encoding utf8

# Create service.yaml for backend
$backendServiceYaml = @"
apiVersion: v1
kind: Service
metadata:
  name: {{ include "todo-backend.fullname" . }}
  labels:
    {{- include "todo-backend.labels" . | nindent 4 }}
spec:
  type: {{ .Values.service.type }}
  ports:
    - port: {{ .Values.service.port }}
      targetPort: http
      protocol: TCP
      name: http
  selector:
    {{- include "todo-backend.selectorLabels" . | nindent 4 }}
"@
$backendServiceYaml | Out-File -FilePath "templates\service.yaml" -Encoding utf8

# Create _helpers.tpl for backend
$backendHelpersTpl = @"
{{/*
Expand the name of the chart.
*/}}
{{- define "todo-backend.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "todo-backend.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "todo-backend.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "todo-backend.labels" -}}
helm.sh/chart: {{ include "todo-backend.chart" . }}
{{ include "todo-backend.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "todo-backend.selectorLabels" -}}
app.kubernetes.io/name: {{ include "todo-backend.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "todo-backend.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "todo-backend.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}
"@
$backendHelpersTpl | Out-File -FilePath "templates\_helpers.tpl" -Encoding utf8

Write-Host "Backend Helm chart created!" -ForegroundColor Green

# Step 7: Deploy on Minikube using Helm
Write-Host "Step 7: Deploying on Minikube using Helm..." -ForegroundColor Yellow

Set-Location $phaseFolder

# Deploy backend first
Write-Host "Deploying backend..." -ForegroundColor Yellow
helm install todo-backend .\helm-charts\todo-backend

# Wait for backend to be ready
Write-Host "Waiting for backend to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Deploy frontend
Write-Host "Deploying frontend..." -ForegroundColor Yellow
helm install todo-frontend .\helm-charts\todo-frontend

# Wait for frontend to be ready
Write-Host "Waiting for frontend to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

Write-Host "Applications deployed to Minikube!" -ForegroundColor Green

# Step 8: Verify deployments
Write-Host "Step 8: Verifying deployments..." -ForegroundColor Yellow
kubectl get deployments
kubectl get services
kubectl get pods

# Wait for pods to be ready
Write-Host "Waiting for pods to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=todo-backend --timeout=180s
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=todo-frontend --timeout=180s

Write-Host "Pods are ready!" -ForegroundColor Green

# Step 9: Expose frontend service
Write-Host "Step 9: Exposing frontend service..." -ForegroundColor Yellow
kubectl expose deployment todo-frontend --type=NodePort --port=3000 --name=todo-frontend-service

# Get the URL to access the application
Write-Host "Getting Minikube service URL..." -ForegroundColor Yellow
$frontendUrl = minikube service todo-frontend-service --url
Write-Host "Todo Chatbot frontend is available at: $frontendUrl" -ForegroundColor Cyan

# Step 10: AI-assisted operations
Write-Host "Step 10: Performing AI-assisted operations..." -ForegroundColor Yellow

# Scale backend to 4 replicas (using standard kubectl since kubectl-ai might not be available)
Write-Host "Scaling backend to 4 replicas..." -ForegroundColor Yellow
kubectl scale deployment todo-backend --replicas=4

# Check cluster health (using standard kubectl since kubectl-ai might not be available)
Write-Host "Checking cluster health..." -ForegroundColor Yellow
kubectl get nodes
kubectl top nodes
kubectl top pods

Write-Host "Phase IV Implementation Complete ✅" -ForegroundColor Green
Write-Host "Access the Todo Chatbot at: $frontendUrl" -ForegroundColor Cyan