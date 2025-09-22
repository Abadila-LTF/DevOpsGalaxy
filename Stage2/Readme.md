# 🎼 Stage 2 — Docker Compose

---

## 🎯 Learning Objectives

- Understand **what Docker Compose is** and why we need it.
- Learn how to **define multiple services** (web app + database).
- Run a multi-container application locally.
- Recognize the **limitations** of Docker Compose.
- Prepare students for **Kubernetes (Stage 3)**.

---

## 🎬 Visual Introduction

### **The Multi-Container Problem**
![Multi-Container Problem](../images/MultiContainerProblem.gif)

*Why managing multiple containers manually becomes complex*


---

## 📑 Course Content

**1 — Transition from Docker**

**"But apps need more than just code!"**

*[Visual: container with app only → arrows pointing to database, cache, message broker]*

We've successfully containerized our Flask application, but real-world applications rarely exist in isolation. What if our app needs a database to store data? What about a cache for performance? Or a message broker for async processing? Docker alone can't easily manage these multi-service applications.

---

**2 — What is Docker Compose?**

**Docker Compose = Tool to Define and Run Multi-Container Applications**

**Key Benefits:**
- **Start multiple services** with one command
- **Manage environment variables** across services
- **Simplify local development** workflows
- **Define service relationships** and dependencies

*[Visual: app container + db container with arrows showing communication]*

Docker Compose uses a YAML file to describe your entire application stack, making it easy to spin up complex environments locally.

---

**3 — docker-compose.yml**

**Declarative vs Imperative Approach:**

**Imperative (Docker commands):**
```bash
docker run -d --name db postgres:15
docker run -d --name web --link db myapp:latest
```

**Declarative (Docker Compose):**
```yaml
services:
  db:
    image: postgres:15
  web:
    build: .
    depends_on:
      - db
```

The YAML file describes **what** you want, not **how** to get there. This makes it easier to understand, version control, and share.

---

**4 — Practice Plan**



**What We'll Accomplish:**

1. Write a `docker-compose.yml` file
2. Add PostgreSQL as a database dependency
3. Update our app to connect to the database
4. Run the entire stack with `docker compose up`
5. Interact with both services
6. Understand the benefits and limitations

This hands-on approach will demonstrate the power of multi-container orchestration.

---

**5 — Limitations**

**Docker Compose is Great for Local Development, But...**

❌ **Not Scalable**: Works locally, but not designed for production clusters
❌ **No Self-Healing**: If a container dies, it stays dead
❌ **No Load Balancing**: Scaling services doesn't include traffic distribution
❌ **Single Host**: All containers run on one machine
❌ **No High Availability**: No built-in redundancy or failover

These limitations lead us to need production-grade orchestration.

---

**6 — Next Problem**

**"How do we scale and run this in production?"**

*[Visual: Single machine with Compose → Multiple machines with orchestration]*

Docker Compose solves the local development problem, but production environments need:
- **High availability** across multiple machines
- **Automatic scaling** based on demand
- **Self-healing** when containers fail
- **Load balancing** for traffic distribution

👉 **Next Stage**: *Kubernetes (Stage 3) - Production-grade orchestration*

---

---

## 🧑‍💻 Practice (Lab)

### **Docker Compose Solution**
![Docker Compose in Action](../images/DockerComposeAction.gif)

*How Docker Compose orchestrates multiple services with one command*

### **Step 1 — Create docker-compose.yml**

Create `docker-compose.yml` at the project root:

```yaml
version: "3.9"
services:
  web:
    build: .
    container_name: galaxy-web
    ports:
      - "8000:8000"
    environment:
      - APP_NAME=Galaxy-Compose
      - DATABASE_URL=postgresql://postgres:postgres@db:5432/postgres
    depends_on:
      - db

  db:
    image: postgres:15
    container_name: galaxy-db
    environment:
      - POSTGRES_USER=postgres
      - POSTGRES_PASSWORD=postgres
      - POSTGRES_DB=postgres
    ports:
      - "5432:5432"
    volumes:
      - db_data:/var/lib/postgresql/data

volumes:
  db_data:
```

### **Step 2 — Update App to Use Database**

Create `app.py` with database connectivity:

```python
from flask import Flask, jsonify
import os
import psycopg2

app = Flask(__name__)

@app.get("/healthz")
def healthz():
    return "ok", 200

@app.get("/")
def root():
    db_url = os.getenv("DATABASE_URL")
    db_status = "not connected"
    try:
        conn = psycopg2.connect(db_url)
        db_status = "connected"
        conn.close()
    except Exception as e:
        db_status = f"error: {str(e)}"
    return jsonify(message="Hello from Galaxy!", database=db_status)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
```

### **Step 3 — Update Dependencies**

Create `requirements.txt`:

```
flask==3.0.3
pytest==8.3.2
psycopg2-binary==2.9.9
```

### **Step 4 — Build & Run**

```bash
# Build and start all services
docker compose up --build

# Or run in detached mode
docker compose up -d --build
```

**Test the application:**
- `http://127.0.0.1:8000/` → should show database connection status
- `http://127.0.0.1:8000/healthz` → should return "ok"

**Check running containers:**
```bash
docker ps
# Should show both galaxy-web and galaxy-db containers
```

### **Step 5 — Stop & Restart**

```bash
# Stop all services
docker compose down

# Start services in detached mode
docker compose up -d

# View logs
docker compose logs -f
```

---

## 🔬 Extra Experiments

### **View Service Logs**
```bash
# View logs from specific service
docker compose logs web
docker compose logs db

# Follow logs in real-time
docker compose logs -f web

# View logs from all services
docker compose logs
```

### **Scale Services (Limited)**
```bash
# Scale web service to 3 instances
docker compose up --scale web=3

# Check running containers
docker ps
```

**Note**: This creates 3 web containers, but without load balancing, only one will receive traffic on port 8000.

### **Service Management**
```bash
# Restart specific service
docker compose restart web

# Stop specific service
docker compose stop db

# Start specific service
docker compose start db

# Remove all containers and volumes
docker compose down -v
```

### **Environment Variables**
```bash
# Override environment variables
docker compose up -e DATABASE_URL=postgresql://user:pass@db:5432/mydb
```

---

## 🤔 Reflection Questions

**Key Questions to Consider:**
- How did Docker Compose simplify running multiple containers?
- What happens if the database container crashes?
- Why is scaling in Docker Compose not enough for real production?
- What are the benefits of declarative configuration vs imperative commands?

👉 **Next Stage**: *This leads us to Kubernetes (Stage 3) - Production-grade orchestration.*

---

## ✅ Stage 2 Deliverables

**Students now have:**
- Multi-container application running with Docker Compose
- Understanding of service dependencies and networking
- Experience with declarative configuration
- Awareness of Docker Compose limitations

**Next Problem**: *How do we run this in production with high availability, auto-scaling, and self-healing?*

---

## 📁 Files in this Stage

- [`docker-compose.yml`](./docker-compose.yml) - Multi-service application definition
- [`app.py`](./app.py) - Flask app with database connectivity
- [`requirements.txt`](./requirements.txt) - Python dependencies including psycopg2
- [`Dockerfile`](./Dockerfile) - Container build instructions
- [`up.sh`](./up.sh) - Start services script (Linux/Mac)
- [`up.bat`](./up.bat) - Start services script (Windows)
- [`down.sh`](./down.sh) - Stop services script (Linux/Mac)
- [`down.bat`](./down.bat) - Stop services script (Windows)

---

## 🚀 Quick Start

**Start all services:**
```bash
# Linux/Mac
chmod +x up.sh
./up.sh

# Windows
up.bat
```

**Stop all services:**
```bash
# Linux/Mac
chmod +x down.sh
./down.sh

# Windows
down.bat
```

**Test the application:**
- Visit `http://127.0.0.1:8000/` to see database connection status
- Visit `http://127.0.0.1:8000/healthz` for health check

---

## 🔧 Troubleshooting

### Common Docker Compose Issues:

**1. "Port 8000 is already in use"**
- Check if there's a local Flask app running: `lsof -i :8000`
- Stop any local Python processes: `pkill -f "python app.py"`
- Or use a different port in docker-compose.yml

**2. "Database connection failed"**
- Wait for PostgreSQL to fully start (can take 10-30 seconds)
- Check database logs: `docker compose logs db`
- Verify environment variables: `docker exec galaxy-web env | grep DATABASE`

**3. "Container keeps restarting"**
- Check container logs: `docker compose logs web`
- Verify the app.py file is correct
- Check if all dependencies are installed

**4. "Permission denied" on scripts**
- Make scripts executable: `chmod +x up.sh down.sh`

**5. "Docker Compose not found"**
- Install Docker Desktop (includes Docker Compose)
- Or install separately: `pip install docker-compose`

**6. "Services won't start"**
- Check Docker is running: `docker info`
- Verify docker-compose.yml syntax
- Check available disk space and memory
