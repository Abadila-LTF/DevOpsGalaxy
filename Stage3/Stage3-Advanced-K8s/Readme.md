# ☸️ Stage 3 Advanced — Kubernetes Networking Deep-Dive (Hands-on)

## Prerequisites

Students should already have (from earlier in Stage 3):
- A running cluster (minikube or kind)
- Your app image pushed (from Stage 1)
- A **Deployment** and **ClusterIP Service** created

If not, run the basic setup first:
```bash
kubectl apply -f ../k8s/deployment.yaml
kubectl apply -f ../k8s/service.yaml
kubectl get deploy,po,svc
```

---

## A. Service Basics & Discovery

### A1) See How a Service Maps to Pods

```bash
# Get service details
kubectl get svc galaxy-web -o wide

# See the actual pod IPs behind the service
kubectl get endpointslices.discovery.k8s.io -l kubernetes.io/service-name=galaxy-web -o yaml | head -n 40
```

**What to notice:** EndpointSlices list the **Pod IPs** behind the Service. Only **Ready** pods appear (readiness gate in action).

### A2) Service DNS Names

Kubernetes provides DNS names in the format:
`<service>.<namespace>.svc.cluster.local` (and short forms)

Start a **debug pod** inside the cluster to test DNS/cURL:

```bash
kubectl run netshoot --rm -it --image=nicolaka/netshoot -- /bin/bash
```

Inside the pod:
```bash
# Test DNS resolution
dig galaxy-web.default.svc.cluster.local

# Test HTTP connectivity
curl -s galaxy-web.default.svc.cluster.local/healthz
curl -s galaxy-web/           # short form often works inside same namespace

# Exit the pod
exit
```

> **Tip:** If dig isn't available in your image, use `apk add bind-tools` (alpine) or `apt-get update && apt-get install -y dnsutils` (debian).

---

## B. Pod → Service Communication (Service-to-Service)

Create a tiny "client" Pod that calls the web Service:

```bash
kubectl apply -f k8s/test-client.yaml
```

Test service-to-service communication:
```bash
kubectl exec -it curl-client -- sh
```

Inside the client pod:
```bash
# Test connectivity to the service
curl -i galaxy-web.default.svc.cluster.local/
curl -i galaxy-web.default.svc.cluster.local/healthz

# Exit the pod
exit
```

**What to notice:** The client **doesn't need Pod IPs**; it uses stable Service DNS.

---

## C. Access from Your Laptop (ClusterIP vs NodePort vs Ingress)

### C1) ClusterIP (Internal Only)

- Not reachable from your laptop directly
- Use **port-forward** for quick checks:

```bash
kubectl port-forward svc/galaxy-web 8080:80
```

In another terminal:
```bash
curl -s http://127.0.0.1:8080/
```

### C2) NodePort (Lab Demo)

Expose a NodePort to simulate an external port on the node:

```bash
kubectl patch svc galaxy-web -p '{"spec":{"type":"NodePort"}}'
kubectl get svc galaxy-web -o yaml | yq '.spec.ports[0].nodePort'   # or inspect output
```

**Minikube shortcut:**
```bash
minikube service galaxy-web --url
# Returns a URL you can open in browser
```

### C3) Service Access (Clean HTTP Entry)

Access your service directly through minikube:

```bash
# Get the service URL (run in background)
minikube service galaxy-web --url &

# Test the application (use the URL returned above)
curl -s http://127.0.0.1:<PORT>/
curl -s http://127.0.0.1:<PORT>/healthz
```

**Note:** The port number will be different each time. Use the URL returned by the `minikube service` command.

---

## D. Load Balancing & Sticky Sessions Demo

### D1) See Requests Spread Across Pods

Add a quick endpoint in your app to reveal the Pod name/IP (optional but fun):

```python
# In app/app.py, add this endpoint:
import socket

@app.get("/whoami")
def whoami():
    return {"pod": socket.gethostname()}
```

Rebuild/push image, roll out, then:

```bash
# Send multiple requests; you should see different pod hostnames
kubectl port-forward svc/galaxy-web 8080:80

# In another terminal, run multiple requests
for i in {1..5}; do curl -s localhost:8080/whoami; echo; done
```

### D2) SessionAffinity (Optional)

```bash
kubectl patch svc galaxy-web -p '{"spec":{"sessionAffinity":"ClientIP"}}'

# Repeat the loop; you should hit the same pod consistently (from same client IP)
for i in {1..5}; do curl -s localhost:8080/whoami; echo; done
```

---

## E. Readiness Really Matters

Temporarily break readiness to see how endpoints drop:

```bash
# Patch readiness path to a non-existing endpoint
kubectl patch deploy galaxy-web --type='json' \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/bad"}]'

kubectl rollout status deploy/galaxy-web
kubectl get pods
kubectl get endpointslices -l kubernetes.io/service-name=galaxy-web -o yaml | grep -A3 "ready"
```

**What to notice:** Pods failing readiness are **removed** from Service endpoints; traffic won't go to them.

Revert the change:
```bash
kubectl patch deploy galaxy-web --type='json' \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/healthz"}]'

kubectl rollout status deploy/galaxy-web
```

---

## F. Headless Service (Direct Pod DNS) — Optional Advanced

Create a headless service:

```bash
kubectl apply -f k8s/headless-service.yaml
```

Test from a debug pod:

```bash
kubectl run netshoot --rm -it --image=nicolaka/netshoot -- /bin/bash
```

Inside the pod:
```bash
# Test SRV record resolution
dig galaxy-web-headless.default.svc.cluster.local SRV

# Test direct pod IP resolution
dig +short galaxy-web-headless.default.svc.cluster.local

# Exit the pod
exit
```

**What to notice:** You resolve **each Pod IP** directly—useful for stateful sets, service meshes, etc.

---

## G. NetworkPolicy (Allow/Deny) — Optional Advanced

Block all traffic to `galaxy-web` except from `curl-client`:

```bash
kubectl apply -f k8s/network-policy.yaml
```

Test the network policy:

```bash
# From curl-client pod → should work
kubectl exec -it curl-client -- sh -c 'curl -s galaxy-web/healthz'

# From netshoot pod (not allowed) → should fail/timeout
kubectl run netshoot --rm -it --image=nicolaka/netshoot -- /bin/bash
curl -m 3 -s galaxy-web/healthz || echo "blocked (as expected)"
exit
```

> **Note:** You need a CNI that enforces NetworkPolicy (Calico, Cilium, etc.). Minikube defaults vary; if it doesn't enforce, treat this as a conceptual demo.

---

## H. Quick Reference (Great for a Slide)

**Essential kubectl Commands:**
```bash
# List Services
kubectl get svc -o wide

# Show backends
kubectl get endpointslices -l kubernetes.io/service-name=<svc>

# DNS check (inside cluster)
dig <svc>.<ns>.svc.cluster.local

# Pod shell
kubectl exec -it <pod> -- sh

# Logs
kubectl logs -f <pod>

# Scale
kubectl scale deploy <name> --replicas=5

# Rollout status
kubectl rollout status deploy/<name>

# Port-forward
kubectl port-forward svc/<name> 8080:80

# Minikube URL
minikube service <name> --url
```

---

## Stage 3 Advanced "Unlock" (Restate on a Milestone Slide)

**Students now have:**
- App is **deployed in a cluster**
- Understanding of **Services, DNS, and load-balancing**
- Experience testing **readiness → endpoints**
- Ability to **exec into Pods** and **curl other Services**
- *(Optional)* Knowledge of **headless Services** and **NetworkPolicies**

### Advance Problem (Teaser for Stage 4 — CI/CD):

> "Deploying by hand with kubectl apply is slow and error-prone.
> 
> **How do we automate builds and deployments?**"

---

## 🧹 Cleanup

When finished with the networking lab:

```bash
# Remove test pods
kubectl delete pod curl-client

# Remove network policy (if applied)
kubectl delete -f k8s/network-policy.yaml

# Remove headless service (if applied)
kubectl delete -f k8s/headless-service.yaml

# Revert service to ClusterIP (if changed to NodePort)
kubectl patch svc galaxy-web -p '{"spec":{"type":"ClusterIP"}}'
```

---

## 📁 Files in this Advanced Stage

- [`k8s/headless-service.yaml`](./k8s/headless-service.yaml) - Headless service for direct pod access
- [`k8s/network-policy.yaml`](./k8s/network-policy.yaml) - Network policy for traffic control
- [`k8s/test-client.yaml`](./k8s/test-client.yaml) - Test client pod for networking experiments
- [`networking-demo.sh`](./networking-demo.sh) - Automated networking demonstration script
- [`cleanup-networking.sh`](./cleanup-networking.sh) - Cleanup script for networking resources

---

## 🚀 Quick Start

**Run the networking demonstration:**
```bash
# Linux/Mac
chmod +x networking-demo.sh
./networking-demo.sh

# Windows
networking-demo.bat
```

**Cleanup when done:**
```bash
# Linux/Mac
chmod +x cleanup-networking.sh
./cleanup-networking.sh

# Windows
cleanup-networking.bat
```

---

## 🔧 Troubleshooting Advanced Networking

### Common Issues:

**1. Network Policies Not Working**
- **Issue**: Network policies are created but traffic is not blocked
- **Cause**: Minikube's default CNI doesn't support network policies
- **Solution**: Use a CNI that supports network policies:
  ```bash
  # Stop current cluster
  minikube stop
  
  # Start with Calico CNI (supports network policies)
  minikube start --cni=calico
  
  # Or use kind with Calico
  kind create cluster --config=kind-config.yaml
  ```

**2. DNS Resolution Fails**
- **Issue**: `dig` commands return no results
- **Cause**: CoreDNS not running or misconfigured
- **Solution**: Check CoreDNS pods:
  ```bash
  kubectl get pods -n kube-system | grep coredns
  kubectl logs -n kube-system -l k8s-app=kube-dns
  ```

**3. Service-to-Service Communication Fails**
- **Issue**: Pods can't reach services by DNS name
- **Cause**: Network connectivity or DNS issues
- **Solution**: Test with netshoot pod:
  ```bash
  kubectl run netshoot --rm -it --image=nicolaka/netshoot -- /bin/bash
  # Inside pod: nslookup galaxy-web.default.svc.cluster.local
  ```

**4. Headless Service Returns No IPs**
- **Issue**: `dig` on headless service returns empty
- **Cause**: No pods match the service selector
- **Solution**: Check pod labels and service selector:
  ```bash
  kubectl get pods --show-labels
  kubectl get svc galaxy-web-headless -o yaml
  ```

**5. Load Balancing Not Working**
- **Issue**: All requests go to same pod
- **Cause**: Session affinity enabled or single pod
- **Solution**: Check service configuration:
  ```bash
  kubectl get svc galaxy-web -o yaml | grep -A5 sessionAffinity
  kubectl scale deployment galaxy-web --replicas=3
  ```

### Advanced Debugging:

**Check Network Policies:**
```bash
kubectl get networkpolicies
kubectl describe networkpolicy <policy-name>
```

**Test Network Connectivity:**
```bash
# From inside a pod
kubectl exec -it <pod-name> -- sh
# Test connectivity
curl -v <service-name>.<namespace>.svc.cluster.local
```

**Monitor Network Traffic:**
```bash
# Watch endpoints
kubectl get endpoints -w

# Check service endpoints
kubectl get endpointslices -l kubernetes.io/service-name=galaxy-web
```
