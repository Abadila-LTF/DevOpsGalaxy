# 🔄 Stage 4 – CI/CD

---

## **Part 1: Small Example — Hello CI/CD**

### 🎯 Learning Goals

- Understand what a pipeline is in simple terms.
- See a job triggered automatically on commit.
- Experience GitLab CI with almost zero complexity.

---

## 📑 Course Content

**1 — What is CI/CD?**

**"CI/CD = Robots that do the boring stuff for you."**

**Continuous Integration (CI):**
- "Every commit gets tested automatically"
- Automated testing on every code change
- Early detection of bugs and issues

**Continuous Deployment (CD):**
- "When it passes, we can ship it automatically"
- Automated deployment to environments
- Consistent, reliable releases

*[Visual: commit → runner → job → result with arrows showing the flow]*

CI/CD eliminates manual, error-prone processes and ensures consistent quality.

---

**2 — The Pipeline Concept**

**Pipeline = A series of automated steps**

Think of it like a factory assembly line:
1. **Input**: Code changes (commits)
2. **Process**: Automated jobs (test, build, deploy)
3. **Output**: Deployed application

**Key Benefits:**
- **Consistency**: Same process every time
- **Speed**: No waiting for manual steps
- **Quality**: Automated testing catches issues early
- **Reliability**: Reduces human error

---

**3 — GitLab CI/CD Basics**

**How it works:**
1. Developer pushes code to GitLab
2. GitLab automatically detects changes
3. Pipeline runs defined jobs
4. Results are reported back

**Configuration:**
- `.gitlab-ci.yml` file defines the pipeline
- Jobs run in containers (Docker)
- Each job can have different environments

---

**4 — Our Learning Path**

**Progressive Learning Approach:**
1. **Hello CI/CD** → Simple job that runs automatically
2. **Add Testing** → Real pytest execution
3. **Add Building** → Docker image creation
4. **Add Deployment** → Kubernetes deployment

This step-by-step approach builds understanding gradually.

---

---

## 🧑‍💻 Lab: "Hello CI/CD"

### **Step 1: Create Your First Pipeline**

In a fresh GitLab repo, create a file `.gitlab-ci.yml`:

```yaml
stages:
  - test

hello_job:
  stage: test
  script:
    - echo "Hello, GitLab CI/CD!"
    - date
    - echo "This job ran automatically!"
```

### **Step 2: Commit & Push**

```bash
git add .gitlab-ci.yml
git commit -m "Add hello CI/CD pipeline"
git push origin main
```

### **Step 3: Watch the Magic**

1. Go to **CI/CD > Pipelines** in GitLab
2. Watch the job start and finish with green ✅
3. Click on the job to see the output

### **Step 4: Reflection**

**What just happened?**
- Every push triggered this automatically
- No manual steps, no "run job by hand"
- This is the **core of CI/CD**

**Key Observations:**
- Pipeline ran in a container
- Output shows the echo statements and timestamp
- Green checkmark means success

---

## **Part 2: CI/CD for Our Project**

Now transition: *"Let's replace `echo` with real jobs for our app."*

### **Pipeline Plan**

**Our DevOps Galaxy Pipeline:**
1. **Test Stage**: Run pytest inside container
2. **Build Stage**: Docker build + push image
3. **Deploy Stage**: kubectl apply or set image

**Why This Order?**
- **Test First**: Catch issues before building
- **Build Second**: Create artifacts only if tests pass
- **Deploy Last**: Deploy only if build succeeds

---

## 🧑‍💻 Lab: Full Project Pipeline

### **Complete Pipeline Configuration**

Create `.gitlab-ci.yml` in your project root:

```yaml
stages:
  - test
  - build
  - deploy

variables:
  IMAGE_TAG: $CI_REGISTRY_IMAGE:$CI_COMMIT_SHORT_SHA
  LATEST_TAG: $CI_REGISTRY_IMAGE:latest

test:
  stage: test
  image: python:3.11-slim
  script:
    - pip install -r requirements.txt
    - pytest -q
  artifacts:
    reports:
      junit: test-results.xml
    paths:
      - test-results.xml

build:
  stage: build
  image: docker:25
  services: 
    - docker:dind
  before_script:
    - echo "$CI_REGISTRY_PASSWORD" | docker login -u "$CI_REGISTRY_USER" $CI_REGISTRY
  script:
    - docker build -t "$IMAGE_TAG" .
    - docker build -t "$LATEST_TAG" .
    - docker push "$IMAGE_TAG"
    - docker push "$LATEST_TAG"
  only:
    - main
    - develop

deploy:
  stage: deploy
  image: alpine/k8s:1.29.3
  before_script:
    - echo "$KUBE_CONFIG" | base64 -d > kubeconfig
    - export KUBECONFIG=$PWD/kubeconfig
  script:
    - kubectl -n devops-galaxy set image deployment/galaxy-web web=$IMAGE_TAG
    - kubectl -n devops-galaxy rollout status deploy/galaxy-web
  environment:
    name: dev
    url: http://galaxy.local
  only:
    - main
    - tags
  when: manual
```

### **Pipeline Breakdown**

**Test Stage:**
- Uses Python 3.11 container
- Installs dependencies
- Runs pytest
- Creates test artifacts

**Build Stage:**
- Uses Docker-in-Docker
- Builds image with commit SHA tag
- Pushes to GitLab Container Registry
- Only runs on main/develop branches

**Deploy Stage:**
- Uses kubectl to update deployment
- Waits for rollout to complete
- Manual approval required
- Only runs on main branch or tags

---

## 🔬 Advanced CI/CD Concepts

### **Environment Management**

```yaml
deploy_staging:
  stage: deploy
  environment:
    name: staging
    url: https://staging.galaxy.example.com
  script:
    - kubectl -n staging set image deployment/galaxy-web web=$IMAGE_TAG
  only:
    - develop

deploy_production:
  stage: deploy
  environment:
    name: production
    url: https://galaxy.example.com
  script:
    - kubectl -n production set image deployment/galaxy-web web=$IMAGE_TAG
  only:
    - tags
  when: manual
```

### **Parallel Jobs**

```yaml
test_unit:
  stage: test
  script:
    - pytest tests/unit/

test_integration:
  stage: test
  script:
    - pytest tests/integration/

security_scan:
  stage: test
  script:
    - docker run --rm -v $(pwd):/app securecodewarrior/docker-security-scan
```

### **Conditional Execution**

```yaml
deploy:
  stage: deploy
  script:
    - kubectl set image deployment/galaxy-web web=$IMAGE_TAG
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
      when: manual
    - if: $CI_COMMIT_TAG
      when: manual
    - when: never
```

---

## 🤔 Reflection Questions

**Key Questions to Consider:**
- How does CI/CD solve the manual deployment problem from Stage 3?
- What happens if a test fails in the pipeline?
- How does automated testing improve code quality?
- What are the benefits of having multiple environments?

👉 **Next Stage**: *CI/CD automates deployment, but how do we monitor and observe our applications?*

---

## ✅ Stage 4 Deliverables

**Students now have:**
- Understanding of CI/CD concepts and benefits
- Experience with GitLab CI/CD pipelines
- Automated testing, building, and deployment
- Knowledge of pipeline stages and job configuration

**Next Problem**: *Applications are deployed automatically, but how do we know if they're working correctly in production?*

---

## 📁 Files in this Stage

- [`hello-cicd/.gitlab-ci.yml`](./hello-cicd/.gitlab-ci.yml) - Simple hello world pipeline
- [`full-pipeline/.gitlab-ci.yml`](./full-pipeline/.gitlab-ci.yml) - Complete project pipeline
- [`setup-gitlab.sh`](./setup-gitlab.sh) - GitLab project setup script (Linux/Mac)
- [`setup-gitlab.bat`](./setup-gitlab.bat) - GitLab project setup script (Windows)
- [`test-pipeline.sh`](./test-pipeline.sh) - Test pipeline locally (Linux/Mac)
- [`test-pipeline.bat`](./test-pipeline.bat) - Test pipeline locally (Windows)

---

## 🚀 Quick Start

**Setup GitLab project:**
```bash
# Linux/Mac
chmod +x setup-gitlab.sh
./setup-gitlab.sh

# Windows
setup-gitlab.bat
```

**Test pipeline locally:**
```bash
# Linux/Mac
chmod +x test-pipeline.sh
./test-pipeline.sh

# Windows
test-pipeline.bat
```

**Deploy to GitLab:**
```bash
git add .
git commit -m "Add CI/CD pipeline"
git push origin main
```
