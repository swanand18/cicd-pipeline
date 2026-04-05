# 🚀 CI/CD Pipeline — Jenkins + Docker + AWS (Production-Ready DevOps Project)

> **End-to-End CI/CD Pipeline with automated build, test, containerization, and deployment on AWS using Jenkins & GitHub Actions**

---

## 👨‍💻 Author

**Swanand Awatade**
DevOps / Cloud / Automation Engineer

---

## 🧰 Tech Stack

* **Application:** Python Flask
* **CI/CD:** Jenkins, GitHub Actions
* **Containerization:** Docker, Docker Compose
* **Automation:** Ansible
* **Cloud:** AWS EC2, AWS S3
* **Testing:** pytest, pytest-cov
* **Code Quality:** flake8
* **Process Management:** systemd

---

## 📐 Architecture

![CI/CD Architecture](docs/images/architecture.png)

### 🔍 Flow Overview

1. Developer pushes code to GitHub
2. GitHub triggers:

   * Jenkins Pipeline (via webhook)
   * OR GitHub Actions workflow
3. Pipeline executes:

   * Build + Test + Lint
   * Docker Image creation
   * Artifact packaging
4. Artifact uploaded to AWS S3
5. Deployment triggered on EC2 via SSH
6. Application restarted and validated using health checks

---

## 📁 Project Structure

```
cicd-pipeline/
├── app/                     # Flask application
├── tests/                   # Unit tests
├── scripts/                 # Deployment scripts
├── ansible/                 # Infrastructure automation
├── jenkins/                 # Jenkins pipeline config
├── .github/workflows/       # GitHub Actions CI/CD
├── Dockerfile               # Container build
├── docker-compose.yml       # Local dev environment
├── docs/images/             # Architecture diagrams
└── README.md
```

---

## ⚡ Quick Start (Local Development)

```bash
# Clone repo
git clone https://github.com/swanand18/cicd-pipeline.git
cd cicd-pipeline

# Run app locally
docker compose up --build
```

### 🌐 Access Application

* http://localhost:5000
* http://localhost:5000/health
* http://localhost:5000/api/info

---

## 🧪 Run Tests Locally

```bash
pip install -r app/requirements.txt pytest pytest-cov
pytest tests/ -v --cov=app
```

---

## ☁️ AWS Infrastructure Setup

### 1️⃣ Create S3 Bucket

```bash
aws s3 mb s3://your-cicd-artifacts-bucket --region ap-south-1
```

---

### 2️⃣ Launch EC2 Instance

* AMI: Amazon Linux 2023
* Instance: t2.micro / t3.small
* Open Ports:

  * 22 (SSH)
  * 5000 (App)
* Attach IAM Role with S3 access

---

### 3️⃣ Provision EC2 (Ansible)

```bash
ansible-playbook -i ansible/inventory.ini ansible/provision-ec2.yml
```

---

## 🔧 Jenkins Setup

### Required Plugins

* Git
* Pipeline
* AWS Steps
* SSH Agent
* HTML Publisher

---

### 🔐 Credentials Setup

| ID              | Type        | Description         |
| --------------- | ----------- | ------------------- |
| S3_BUCKET_NAME  | Secret Text | S3 bucket           |
| EC2_HOST_IP     | Secret Text | EC2 public IP       |
| aws-credentials | AWS         | Access + Secret Key |
| ec2-ssh-key     | SSH Key     | EC2 private key     |

---

### ⚙️ Pipeline Setup

1. Create new Pipeline job
2. Select: *Pipeline from SCM*
3. Repo URL → your GitHub repo
4. Script Path → `jenkins/Jenkinsfile`
5. Enable webhook trigger

---

## 🐙 GitHub Actions Setup

Add secrets in:

**Settings → Secrets → Actions**

| Secret                | Description     |
| --------------------- | --------------- |
| AWS_ACCESS_KEY_ID     | IAM access key  |
| AWS_SECRET_ACCESS_KEY | IAM secret      |
| S3_BUCKET             | Artifact bucket |
| EC2_HOST              | Instance IP     |
| EC2_SSH_KEY           | Private key     |

---

## 🔁 CI/CD Pipeline Stages

| Stage    | Tool   | Description     |
| -------- | ------ | --------------- |
| Checkout | Git    | Pull code       |
| Install  | pip    | Dependencies    |
| Lint     | flake8 | Code quality    |
| Test     | pytest | Unit tests      |
| Build    | Docker | Container build |
| Package  | tar    | Artifact        |
| Upload   | AWS S3 | Storage         |
| Deploy   | SSH    | EC2 deploy      |
| Validate | curl   | Health check    |

---

## 🔄 Rollback Strategy

* Automatic rollback on failed health check
* Backup stored on EC2

### Manual Rollback

```bash
ssh -i key.pem ec2-user@<EC2_IP>
ls /opt/cicd-demo-backups/
tar -xzf backup.tar.gz -C /opt/cicd-demo/
systemctl restart cicd-demo
```

---

## 🌐 API Endpoints

| Endpoint    | Description  |
| ----------- | ------------ |
| `/`         | Home         |
| `/health`   | Health check |
| `/api/info` | Metadata     |

---

## 📊 Key Features

* ✅ Fully automated CI/CD pipeline
* ✅ Dockerized application
* ✅ Multi-tool integration (Jenkins + GitHub Actions)
* ✅ Infrastructure automation using Ansible
* ✅ AWS deployment with artifact versioning
* ✅ Zero-downtime deployment with rollback
* ✅ Test coverage & linting integrated

---

## 📈 Results

* 🚀 Deployment time reduced to **< 5 minutes**
* 🔁 Reliable rollback mechanism
* 📦 Versioned artifacts for traceability
* 🧪 Automated testing ensures stability

---

## 🔮 Future Improvements

* Kubernetes deployment (EKS)
* Helm charts for release management
* Terraform for full IaC
* Prometheus + Grafana monitoring
* Blue-Green / Canary deployment

---

## ⭐ If you found this useful

Give a ⭐ on GitHub and connect on LinkedIn!

---
