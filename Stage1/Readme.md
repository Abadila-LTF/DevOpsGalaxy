# 🐳 Stage 1 — Docker

---

## 🎯 Learning Objectives

- Understand **why Docker exists** (the problem it solves).
- Learn Docker **core concepts**: image, container, registry, layer.
- Practice building and running a Docker container for our Python app.
- Push the image to **Docker Hub**.
- Run and test the app inside the container.
- Discover limitations → prepare for Compose (Stage 2).

---

## 📑 Course Content

**1 — Transition from Stage 0**

**"Stage 1 — Docker"**

*[Visual: our app in a bubble → arrows pointing to different laptops → "works on my machine" problem]*

We've built our Flask app and discovered the classic "works on my machine" problem. Different Python versions, missing dependencies, and environment inconsistencies make it difficult to share our application reliably. Docker solves this by packaging our application with everything it needs to run.

---

**2 — The Problem**

**Environment Inconsistency Issues:**

- Different Python versions across machines
- Missing system dependencies
- Different operating systems
- "It runs on my laptop but fails on yours"
- Classic quote: *"Dev threw it over the wall, Ops can deal with it"*

These problems create friction between development and operations teams, slowing down delivery and increasing errors.

![Docker Problem & Solution](../images/DockerProblem.gif)

---

**3 — What is Docker?**

**Docker = Platform for Building, Shipping, and Running Applications in Containers**

**Container = Lightweight, Isolated Runtime Environment**

**VM vs Container Comparison:**
- **Virtual Machine**: Full OS → Heavy (GBs of memory, slow startup)
- **Container**: Shares kernel → Light (MBs of memory, fast startup)

Containers provide the isolation of VMs with the efficiency of native applications.

---

**4 — Why Docker is Important**

**Key Benefits:**

✅ **Consistency**: "If it runs in a container, it runs everywhere"
⚡ **Speed**: Containers start in seconds vs minutes for VMs
📦 **Portability**: Image can run on any machine with Docker
🏢 **Industry Adoption**: 90%+ of companies use containers
🔒 **Isolation**: Applications don't interfere with each other

Docker has become the standard for modern application deployment.

---

**5 — Core Concepts**

**Essential Docker Terminology:**

- **Image** = Recipe (layers of filesystem changes)
- **Container** = Running instance of an image
- **Registry** = Storage and distribution system for images
- **Dockerfile** = Text file with instructions to build an image
- **Layer** = Each instruction in a Dockerfile creates a new layer

Understanding these concepts is crucial for effective Docker usage.

---

**6 — Our Plan for Today**

**What We'll Accomplish:**

1. Write a Dockerfile for our Python app
2. Build a Docker image
3. Run the container locally
4. Push image to GitLab Container Registry
5. Test the containerized application
6. Understand current limitations

This hands-on approach will give you practical Docker experience.

![Docker in Action - Complete Workflow](../images/DockerAction.gif)

---

---

## 🧑‍💻 Practice (Lab)

### **Step 1 — Write a Dockerfile**

Create a `Dockerfile` at the project root:

```dockerfile
# Base image
FROM python:3.11-slim

# Working directory inside container
WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY app.py .
COPY tests/ ./tests/

# Expose port
EXPOSE 8000

# Run the app
CMD ["python", "app.py"]
```

### **Step 2 — Build the Image**

```bash
# Build with a tag
docker build -t devops-galaxy:local .

# Check images
docker images
```

### **Step 3 — Run the Container**

```bash
# Run the container with port mapping
docker run -p 8000:8000 devops-galaxy:local
```

**Test the application:**
- `http://127.0.0.1:8000/` → returns JSON message
- `http://127.0.0.1:8000/healthz` → returns "ok"

### **Step 4 — Explore Container Isolation**

```bash
# Get container ID
docker ps

# Execute commands inside the container
docker exec -it <container_id> sh

# Inside container: check Python, Flask installation
python --version
pip list

# Exit container
exit
```

### **Step 5 — Push to Docker Hub**

**Prerequisites:**
- Create a free Docker Hub account at [hub.docker.com](https://hub.docker.com)
- Note your Docker Hub username

1. **Login to Docker Hub:**
   ```bash
   docker login
   ```
   Enter your Docker Hub username and password when prompted.

2. **Tag and push the image:**
   ```bash
   # Replace 'yourusername' with your actual Docker Hub username
   docker tag devops-galaxy:local yourusername/devops-galaxy:v1
   docker push yourusername/devops-galaxy:v1
   ```

3. **Verify the push:**
   ```bash
   # Check your images on Docker Hub
   docker search yourusername/devops-galaxy
   ```

### **Step 6 — Pull and Run Anywhere**

**On another machine or cloud VM:**
```bash
# Pull the image (replace 'yourusername' with your Docker Hub username)
docker pull yourusername/devops-galaxy:v1

# Run the container
docker run -p 8000:8000 yourusername/devops-galaxy:v1
```

**Result**: The app works without installing Python, Flask, or any dependencies!

---

## 🔬 Additional Teaching Experiments

### **Container Lifecycle Management**
```bash
# List running containers
docker ps

# Stop a container
docker stop <container_id>

# Remove a container
docker rm <container_id>

# Remove an image
docker rmi devops-galaxy:local
```

### **Inspect Image Layers**
```bash
# View image history and layers
docker history devops-galaxy:local

# Inspect image details
docker inspect devops-galaxy:local
```

### **Port Mapping & Logs**
```bash
# View container logs
docker logs <container_id>

# Follow logs in real-time
docker logs -f <container_id>

# Run container in detached mode
docker run -d -p 8000:8000 devops-galaxy:local
```

---

## 🤔 Reflection Questions

**Key Questions to Consider:**
- How does Docker solve the "works on my machine" issue?
- What happens if we update the code? (Hint: we need to rebuild)
- Can we run multiple containers easily? (Current limitation)
- What if our app needs a database or cache?

👉 **Next Stage**: *This leads us to Docker Compose (Stage 2).*

---

## ✅ Stage 1 Deliverables

**Students now have:**
- Docker installed and configured
- A working Dockerfile for the Python app
- Built and run container locally
- Pushed image to Docker Hub
- Proven the app is portable across environments

**Next Problem**: *One container is not enough → how do we run multiple services together?*

---

## 📁 Files in this Stage

- [`Dockerfile`](./Dockerfile) - Container build instructions
- [`.dockerignore`](./.dockerignore) - Files to exclude from build context
- [`build.sh`](./build.sh) - Build script (Linux/Mac)
- [`build.bat`](./build.bat) - Build script (Windows)
- [`run.sh`](./run.sh) - Run script (Linux/Mac)
- [`run.bat`](./run.bat) - Run script (Windows)

---

## 🚀 Quick Start

**Build the image:**
```bash
# Linux/Mac
chmod +x build.sh
./build.sh

# Windows
build.bat
```

**Run the container:**
```bash
# Linux/Mac
chmod +x run.sh
./run.sh

# Windows
run.bat
```

**Test the application:**
- Visit `http://127.0.0.1:8000/`
- Visit `http://127.0.0.1:8000/healthz`

---

## 🔧 Troubleshooting

### Common Docker Issues:

**1. "Docker is not running"**
- Start Docker Desktop application
- Wait for Docker to fully start (green icon in system tray)
- Run `docker info` to verify Docker is running

**2. "Port 8000 is already in use"**
- Stop existing containers: `docker stop $(docker ps -q)`
- Or use a different port: `docker run -p 8001:8000 devops-galaxy:local`

**3. "Permission denied" on build.sh**
- Run `chmod +x build.sh` to make it executable

**4. "Image not found" when running**
- Make sure you've built the image first: `./build.sh`
- Check available images: `docker images`

**5. "Cannot connect to Docker Hub"**
- Check your internet connection
- Verify Docker Hub credentials: `docker login`
- Try again: `docker push yourusername/devops-galaxy:v1`

**6. "Container keeps restarting"**
- Check container logs: `docker logs devops-galaxy-container`
- Verify the application code is correct
- Check if port 8000 is available
