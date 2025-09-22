# 🎓 Stage 0 — Opening & Our First App

> 🎬 **This stage includes animated introductions to help visualize DevOps concepts and our project goals!**

---

## Part 1: Opening & DevOps Introduction

### 🎯 Learning Goals

- Understand **what DevOps is** and **why it matters**.
- Recognize the **problems DevOps solves** (speed, reliability, collaboration).
- Set expectations for the course (progressive layers of one project).

---

### 📑 Course Content

**1 — Course Title**

**"Foundations of DevOps"**
*"From a small app → to containers → to cloud-native automation"*

Welcome to a hands-on journey through modern DevOps practices. We'll start with a simple Python application and progressively add layers of DevOps tooling and practices. By the end, you'll have a production-ready, cloud-native application with full automation, monitoring, and infrastructure as code.

---

**2 — Icebreaker**

**"Who has heard 'It works on my machine' before?"**



> ![Screenshot: "It works on my machine"](../images/itworksonmymachine.jpg)

This phrase represents the classic divide between development and operations teams. Today, we'll experience this problem firsthand and learn how DevOps practices solve it. This scenario is familiar to most developers and operations professionals.

---

**3 — What is DevOps?**

**DevOps = Culture + Practices + Tools**

> 🎬 **Watch the DevOps Introduction Animation**
> 
> ![DevOps Introduction Animation](../images/DevOpsIntro.gif)

DevOps unites development and operations through:

**Core Principles:**
- **Collaboration** - Breaking down silos between teams
- **Automation** - Eliminating manual, error-prone processes  
- **Continuous Delivery** - Releasing software frequently and reliably
- **Feedback & Learning** - Rapid iteration based on real-world data

**The DevOps Infinity Loop:**
Plan → Code → Build → Test → Release → Deploy → Operate → Monitor → (back to Plan)

This creates a continuous cycle of improvement and faster delivery.

---

**4 — Why DevOps is Important**

**The Business Impact:**

🚀 **Faster Delivery** - Deploy features in hours, not months
🛠️ **Fewer Errors** - Automated testing catches issues early
🤝 **Better Collaboration** - Teams work together, not in isolation
📈 **Higher Quality** - Continuous feedback improves products

**Real Examples:**
- **Amazon**: Deploys every 11.6 seconds on average
- **Netflix**: 1,000+ deployments per day
- **Google**: 2 billion lines of code, deployed continuously

DevOps isn't just about tools—it's about delivering value to customers faster and more reliably.

---

**5 — The Course Path**

**Our Journey: One App, Many Layers**

*[Visual: Concentric circles with our Python app at the center]*

**Center**: Our Python Flask application
**Ring 1**: Docker (containerization)
**Ring 2**: Docker Compose (multi-container orchestration)
**Ring 3**: Kubernetes (container orchestration)
**Ring 4**: CI/CD (automated testing and deployment)
**Ring 5**: Observability (monitoring, logging, tracing)
**Ring 6**: Terraform (infrastructure as code)

Each stage builds on the previous one, creating a complete DevOps pipeline.

---

**6 — Today's Goal (Stage 0)**

> 🎬 **Watch Our Starter Project Overview**
> 
> ![Python API Project Overview](../images/PythonAPI.gif)

**What We'll Accomplish:**

✅ Build a simple Flask application
✅ Run it locally on our machines
✅ Write our first automated test
✅ Discover the "works on my machine" problem

**The Problem We'll Face:**
- Different Python versions
- Missing dependencies
- Environment inconsistencies
- Manual setup processes

This sets the stage for why we need containerization (Docker) in Stage 1!

---

---

## Part 2: Practice — Build the Starter App

### 🧑‍💻 Lab Steps

1. **Setup**
    
    ```bash
    # Navigate to Stage0 directory (if not already there)
    cd Stage0
    
    # Create virtual environment
    python -m venv venv
    source venv/bin/activate  # Linux/Mac
    venv\Scripts\activate     # Windows
    ```

2. **Install Dependencies**
    
    ```bash
    pip install -r requirements.txt
    ```

3. **Run the App**
    
    ```bash
    python app.py
    ```
    
    Test the endpoints:
    - `http://127.0.0.1:8000/` → returns JSON: `{"message":"Hello from DevOps Galaxy!"}`
    - `http://127.0.0.1:8000/healthz` → returns: `ok`

4. **Run Tests**
    
    ```bash
    pytest -q
    ```
    
    Expected output: `2 passed`

---

## Part 3: Reflection & Transition

**Key Questions to Consider:**
- What problems do you already see if we give this code to another team?
- What if someone has Python 3.8 instead of 3.11?
- How do we share this app without setup headaches?

👉 **Next Stage**: *This leads us to Docker (Stage 1).*

---

## ✅ Deliverables after Stage 0

1. Understanding of **DevOps basics** (definition, importance, lifecycle).
2. Working **Flask app with health endpoint**.
3. Passing **pytest test**.
4. Awareness of the **first DevOps pain point** → *environment inconsistency*.

---

## 📁 Files in this Stage

- [`requirements.txt`](./requirements.txt) - Python dependencies
- [`app.py`](./app.py) - Main Flask application
- [`tests/test_app.py`](./tests/test_app.py) - Unit tests
- [`tests/__init__.py`](./tests/__init__.py) - Tests package initialization
- [`setup.sh`](./setup.sh) - Environment setup script (Linux/Mac)
- [`setup.bat`](./setup.bat) - Environment setup script (Windows)

---

## 🚀 Quick Start

Run the setup script for your platform:

**Linux/Mac:**
```bash
chmod +x setup.sh
./setup.sh
```

**Windows:**
```cmd
setup.bat
```

Then start the application:
```bash
# Activate virtual environment first
source venv/bin/activate  # Linux/Mac
# or
venv\Scripts\activate     # Windows

# Start the application
python app.py
```

Test the application:
- Visit `http://127.0.0.1:8000/` in your browser
- Visit `http://127.0.0.1:8000/healthz` for health check

---

## 🔧 Troubleshooting

### Common Issues:

**1. "ModuleNotFoundError: No module named 'app'"**
- Make sure you're in the Stage0 directory
- Ensure the virtual environment is activated
- The `tests/__init__.py` file should exist

**2. "Port 8000 already in use"**
- Stop any existing Flask applications
- Use `pkill -f "python app.py"` to stop background processes
- Or change the port in `app.py` if needed

**3. "Permission denied" on setup.sh**
- Run `chmod +x setup.sh` to make it executable

**4. Virtual environment not activating**
- Make sure you're using the correct path: `source venv/bin/activate`
- On Windows: `venv\Scripts\activate.bat`
