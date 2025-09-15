#!/bin/bash

# DevOps Galaxy - Stage 3 Advanced Kubernetes Networking Demo Script (Linux/Mac)

echo "☸️  Starting Kubernetes Networking Deep-Dive Demo..."

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if cluster is running
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Kubernetes cluster is not running. Please run ../setup-cluster.sh first."
    exit 1
fi

echo "🔍 Step 1: Service Discovery and DNS"
echo "=================================="

# Show service details
echo "📋 Service details:"
kubectl get svc galaxy-web -o wide

echo ""
echo "📋 EndpointSlices (actual pod IPs behind service):"
kubectl get endpointslices.discovery.k8s.io -l kubernetes.io/service-name=galaxy-web -o yaml | head -n 40

echo ""
echo "🔍 Step 2: Service-to-Service Communication"
echo "==========================================="

# Create test client
echo "🚀 Creating test client pod..."
kubectl apply -f k8s/test-client.yaml

# Wait for pod to be ready
echo "⏳ Waiting for test client to be ready..."
kubectl wait --for=condition=Ready pod/curl-client --timeout=60s

if [ $? -eq 0 ]; then
    echo "✅ Test client is ready!"
    
    echo "🌐 Testing service-to-service communication..."
    kubectl exec -it curl-client -- sh -c 'curl -i galaxy-web.default.svc.cluster.local/healthz'
    
    echo ""
    echo "🔍 Step 3: Load Balancing Demo"
    echo "=============================="
    
    # Port forward for load balancing demo
    echo "🚀 Starting port-forward for load balancing demo..."
    kubectl port-forward svc/galaxy-web 8080:80 &
    PORT_FORWARD_PID=$!
    
    sleep 3
    
    echo "📊 Sending multiple requests to see load balancing..."
    for i in {1..5}; do
        echo "Request $i:"
        curl -s localhost:8080/healthz
        echo ""
        sleep 1
    done
    
    # Kill port-forward
    kill $PORT_FORWARD_PID 2>/dev/null
    
    echo ""
    echo "🔍 Step 4: Headless Service Demo"
    echo "==============================="
    
    echo "🚀 Creating headless service..."
    kubectl apply -f k8s/headless-service.yaml
    
    echo "📋 Headless service created. You can now test DNS resolution:"
    echo "   kubectl run netshoot --rm -it --image=nicolaka/netshoot -- /bin/bash"
    echo "   # Inside the pod:"
    echo "   dig galaxy-web-headless.default.svc.cluster.local SRV"
    echo "   dig +short galaxy-web-headless.default.svc.cluster.local"
    
    echo ""
    echo "🔍 Step 5: Network Policy Demo"
    echo "============================="
    
    echo "🚀 Applying network policy..."
    kubectl apply -f k8s/network-policy.yaml
    
    echo "📋 Network policy applied. Testing access control..."
    
    # Test from allowed client
    echo "✅ Testing from allowed client (curl-client):"
    kubectl exec -it curl-client -- sh -c 'curl -s galaxy-web/healthz || echo "Failed"'
    
    echo ""
    echo "❌ Testing from non-allowed client (should fail):"
    kubectl run netshoot --rm -it --image=nicolaka/netshoot --restart=Never -- sh -c 'curl -m 3 -s galaxy-web/healthz || echo "Blocked (as expected)"'
    
    echo ""
    echo "✅ Networking demo completed!"
    echo ""
    echo "🧹 To cleanup:"
    echo "  ./cleanup-networking.sh"
    echo ""
    echo "📚 Next steps:"
    echo "  - Explore more networking concepts"
    echo "  - Try different service types (NodePort, LoadBalancer)"
    echo "  - Experiment with ingress controllers"
    
else
    echo "❌ Test client failed to start. Check the error messages above."
    exit 1
fi
