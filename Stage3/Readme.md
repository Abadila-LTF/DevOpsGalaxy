# ☸️ Stage 3 — Kubernetes

---

## 🎯 Learning Objectives

- Understand **what Kubernetes is** and *why* it exists.
- Learn the **core building blocks** (Pod, Deployment, Service).
- Practice **kubectl basics**: create, get, describe, logs.
- Deploy our app into a **Kubernetes cluster** (minikube or kind).
- Expose the app using port-forward or Ingress.
- Recognize the **manual pain** of deploying → prepares for CI/CD (Stage 4).

---

## 📑 Course Content

**1 — Transition from Docker Compose**

**"It works locally… but how do we run at scale in production?"**

*[Visual: app + db running with Compose → production environment with multiple servers]*

Docker Compose solved our local development problem, but production environments need much more:
- **High availability** across multiple machines
- **Automatic scaling** based on demand
- **Self-healing** when containers fail
- **Load balancing** for traffic distribution
- **Rolling updates** without downtime

This is where Kubernetes comes in.

---

**2 — What is Kubernetes?**

**Kubernetes = Open-source Container Orchestration Platform**

**Problems Kubernetes Solves:**
- **Scaling**: Automatically adjust replicas based on demand
- **Self-healing**: Restart failed containers automatically
- **Load balancing**: Distribute traffic across healthy instances
- **Declarative infrastructure**: Define desired state in YAML
- **Rolling updates**: Deploy new versions without downtime

*[Visual: Node → Pods → Services → Users with arrows showing traffic flow]*

Kubernetes manages containerized applications across a cluster of machines, providing the production-grade features that Docker Compose lacks.

---

**3 — K8s Architecture (Simplified)**

**Control Plane Components:**
- **API Server**: Central management interface
- **Scheduler**: Assigns pods to nodes
- **etcd**: Stores cluster state
- **Controller Manager**: Ensures desired state

**Worker Node Components:**
- **kubelet**: Manages pods on the node
- **Container Runtime**: Runs containers (Docker, containerd)
- **kube-proxy**: Handles networking

*[Visual: Master-Worker diagram showing control plane and worker nodes]*

This distributed architecture provides high availability and scalability.

---

**4 — Core Components**

**Essential Kubernetes Objects:**

- **Pod**: Smallest deployable unit (1+ containers sharing network/storage)
- **Deployment**: Manages replicas, rolling updates, rollbacks
- **Service**: Stable network endpoint for accessing pods
- **Ingress**: HTTP/HTTPS entry point with routing rules (optional)

**Key Relationships:**
- Deployment creates and manages Pods
- Service provides stable access to Pods
- Ingress routes external traffic to Services

Understanding these components is crucial for effective Kubernetes usage.

---

**5 — kubectl Basics**

**Essential kubectl Commands:**

```bash
# Get resources
kubectl get pods
kubectl get services
kubectl get deployments

# Describe resources
kubectl describe pod <name>
kubectl describe service <name>

# View logs
kubectl logs <pod-name>
kubectl logs -f <pod-name>  # follow logs

# Apply configurations
kubectl apply -f file.yaml
kubectl delete -f file.yaml

# Scale deployments
kubectl scale deployment <name> --replicas=3
```

These commands are your primary interface with Kubernetes clusters.

---

**6 — Our Plan for Today**

**What We'll Accomplish:**

1. Set up a local Kubernetes cluster (minikube/kind)
2. Deploy our Python app with a Deployment
3. Expose it with a Service
4. Test it with port-forward
5. (Optional) Add an Ingress for external access
6. Experience scaling and self-healing

This hands-on approach will demonstrate Kubernetes' production capabilities.

---

---

## 🧑‍💻 Practice (Lab)

### **Step 0 — Setup Cluster**

**Option 1: minikube (Recommended)**
```bash
# Install minikube (if not already installed)
# macOS: brew install minikube
# Linux: curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64

# Start cluster
minikube start --driver=docker

# Verify cluster is running
kubectl get nodes
```

**Option 2: kind (Kubernetes in Docker)**
```bash
# Install kind
# macOS: brew install kind
# Linux: curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64

# Create cluster
kind create cluster --name devops-galaxy

# Verify cluster
kubectl get nodes
```

### **Step 1 — Deployment Manifest**

Create `k8s/deployment.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: galaxy-web
  labels:
    app: galaxy-web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: galaxy-web
  template:
    metadata:
      labels:
        app: galaxy-web
    spec:
      containers:
        - name: web
          image: registry.gitlab.com/<group>/<project>/devops-galaxy:v1
          ports:
            - containerPort: 8000
          env:
            - name: APP_NAME
              value: "Galaxy-K8s"
          resources:
            requests:
              memory: "64Mi"
              cpu: "250m"
            limits:
              memory: "128Mi"
              cpu: "500m"
```

Apply the deployment:
```bash
kubectl apply -f k8s/deployment.yaml
kubectl get pods
kubectl get deployments
```

### **Step 2 — Service Manifest**

Create `k8s/service.yaml`:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: galaxy-web
  labels:
    app: galaxy-web
spec:
  selector:
    app: galaxy-web
  ports:
    - port: 80
      targetPort: 8000
      protocol: TCP
  type: ClusterIP
```

Apply the service:
```bash
kubectl apply -f k8s/service.yaml
kubectl get svc
kubectl describe svc galaxy-web
```

### **Step 3 — Test with Port-Forward**

```bash
# Port forward to access the service
kubectl port-forward svc/galaxy-web 8080:80

# In another terminal, test the application
curl http://127.0.0.1:8080/
curl http://127.0.0.1:8080/healthz
```

**Test the application:**
- `http://127.0.0.1:8080/` → returns JSON with app info
- `http://127.0.0.1:8080/healthz` → returns "ok"

### **Step 4 — (Optional) Ingress**

**Enable ingress in minikube:**
```bash
minikube addons enable ingress
kubectl get pods -n ingress-nginx
```

Create `k8s/ingress.yaml`:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: galaxy-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  rules:
    - host: galaxy.local
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: galaxy-web
                port:
                  number: 80
```

Apply the ingress:
```bash
kubectl apply -f k8s/ingress.yaml
kubectl get ingress
```

**Update `/etc/hosts` (Linux/Mac) or `C:\Windows\System32\drivers\etc\hosts` (Windows):**
```
127.0.0.1 galaxy.local
```

**Test with ingress:**
```bash
curl http://galaxy.local/
```

---

## 🔬 Extra Experiments

### **Scaling and Self-Healing**
```bash
# Scale the deployment
kubectl scale deployment galaxy-web --replicas=5
kubectl get pods

# Watch pods being created
kubectl get pods -w

# Delete a pod and watch it auto-respawn
kubectl delete pod <pod-name>
kubectl get pods
```

### **Resource Management**
```bash
# View resource usage
kubectl top pods
kubectl top nodes

# Describe resources for detailed info
kubectl describe deployment galaxy-web
kubectl describe pod <pod-name>
```

### **Logs and Debugging**
```bash
# View logs from all pods
kubectl logs -l app=galaxy-web

# Follow logs in real-time
kubectl logs -f deployment/galaxy-web

# Execute commands in a pod
kubectl exec -it <pod-name> -- /bin/sh
```

### **Rolling Updates**
```bash
# Update the image
kubectl set image deployment/galaxy-web web=registry.gitlab.com/<group>/<project>/devops-galaxy:v2

# Watch the rolling update
kubectl rollout status deployment/galaxy-web

# Rollback if needed
kubectl rollout undo deployment/galaxy-web
```

---

## 🤔 Reflection Questions

**Key Questions to Consider:**
- How is Kubernetes better than Docker Compose for production?
- What happens when a pod crashes? (Self-healing demonstration)
- What if we need to deploy new versions often? (Manual process pain)
- How does Kubernetes handle traffic distribution?
- What are the benefits of declarative configuration?

👉 **Next Stage**: *Manual `kubectl apply` is slow and error-prone → let's automate with CI/CD (Stage 4).*

---

## ✅ Stage 3 Deliverables

**Students now have:**
- Application deployed in Kubernetes cluster
- Load-balanced across multiple replicas
- Accessible via Service and Ingress
- Experience with scaling and self-healing
- Understanding of kubectl basics

**Next Problem**: *Manual deployment process is slow and error-prone → need automation with CI/CD*

---

## 📁 Files in this Stage

- [`k8s/deployment.yaml`](./k8s/deployment.yaml) - Kubernetes deployment manifest
- [`k8s/service.yaml`](./k8s/service.yaml) - Kubernetes service manifest
- [`k8s/ingress.yaml`](./k8s/ingress.yaml) - Kubernetes ingress manifest
- [`k8s/namespace.yaml`](./k8s/namespace.yaml) - Namespace for organization
- [`setup-cluster.sh`](./setup-cluster.sh) - Cluster setup script (Linux/Mac)
- [`setup-cluster.bat`](./setup-cluster.bat) - Cluster setup script (Windows)
- [`deploy.sh`](./deploy.sh) - Deploy application script (Linux/Mac)
- [`deploy.bat`](./deploy.bat) - Deploy application script (Windows)
- [`cleanup.sh`](./cleanup.sh) - Cleanup resources script (Linux/Mac)
- [`cleanup.bat`](./cleanup.bat) - Cleanup resources script (Windows)

---

## 🚀 Quick Start

**Setup cluster:**
```bash
# Linux/Mac
chmod +x setup-cluster.sh
./setup-cluster.sh

# Windows
setup-cluster.bat
```

**Deploy application:**
```bash
# Linux/Mac
chmod +x deploy.sh
./deploy.sh

# Windows
deploy.bat
```

**Test the application:**
```bash
# Port forward to access the service
kubectl port-forward svc/galaxy-web 8080:80

# Test endpoints
curl http://127.0.0.1:8080/
curl http://127.0.0.1:8080/healthz
```

**Cleanup:**
```bash
# Linux/Mac
chmod +x cleanup.sh
./cleanup.sh

# Windows
cleanup.bat
```

---

## 🔧 Troubleshooting

### Common Kubernetes Issues:

**1. "kubectl command not found"**
- Install kubectl: `brew install kubernetes-cli` (macOS) or follow [official guide](https://kubernetes.io/docs/tasks/tools/)
- Verify installation: `kubectl version --client`

**2. "minikube command not found"**
- Install minikube: `brew install minikube` (macOS) or follow [official guide](https://minikube.sigs.k8s.io/docs/start/)
- Verify installation: `minikube version`

**3. "Docker is not running"**
- Start Docker Desktop
- Verify: `docker info`

**4. "ImagePullBackOff" or "ErrImagePull"**
- Check if image exists: `docker pull alaktif9/devops-galaxy:v1`
- Verify image name in deployment.yaml matches your Docker Hub username
- Check Docker Hub credentials if using private images

**5. "Pod stuck in Pending state"**
- Check node resources: `kubectl describe nodes`
- Check pod events: `kubectl describe pod <pod-name>`
- Verify resource requests/limits in deployment.yaml

**6. "Service not accessible"**
- Check service endpoints: `kubectl get endpoints`
- Verify service selector matches pod labels
- Test with port-forward: `kubectl port-forward svc/galaxy-web 8080:80`

**7. "Ingress not working"**
- Check ingress controller: `kubectl get pods -n ingress-nginx`
- Start minikube tunnel: `minikube tunnel` (in separate terminal)
- Add host entry: `echo "127.0.0.1 galaxy.local" | sudo tee -a /etc/hosts`
- Wait for tunnel to establish (can take 1-2 minutes)

**8. "Health checks failing"**
- Check pod logs: `kubectl logs <pod-name>`
- Verify health check endpoints exist in application
- Check probe timing (initialDelaySeconds, periodSeconds)

**9. "Cluster not responding"**
- Check cluster status: `kubectl cluster-info`
- Restart minikube: `minikube stop && minikube start`
- Check system resources (CPU, memory, disk)

**10. "Permission denied" on scripts**
- Make scripts executable: `chmod +x *.sh`
- Check file permissions: `ls -la *.sh`

### Advanced Debugging:

**Check all resources:**
```bash
kubectl get all -n devops-galaxy
kubectl describe deployment galaxy-web
kubectl logs -f deployment/galaxy-web
```

**Test scaling:**
```bash
kubectl scale deployment galaxy-web --replicas=3
kubectl get pods -w  # Watch pods being created
```

**Test self-healing:**
```bash
kubectl delete pod <pod-name>
kubectl get pods  # Should see new pod created automatically
```
