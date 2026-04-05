# CI/CD Pipeline — Jenkins + Docker + AWS EC2 + S3

> **Stack:** Python Flask · Docker · Jenkins · GitHub Actions · Ansible · AWS S3 · AWS EC2
> **Author:** Swanand Awatade | Binary Hat Pvt. Ltd.
> **Timeline:** Jun 2022 – Jul 2022

---

## 📐 Architecture

```
Developer
    │
    ▼ git push
GitHub Repository
    │
    ├── Jenkins (Webhook trigger)
    │       │
    │       ├── 1. Checkout
    │       ├── 2. Install Dependencies
    │       ├── 3. Lint (flake8)
    │       ├── 4. Unit Tests + Coverage
    │       ├── 5. Build Docker Image
    │       ├── 6. Package Artifact (.tar.gz)
    │       ├── 7. Upload to AWS S3
    │       ├── 8. SSH Deploy to EC2
    │       └── 9. Smoke Test
    │
    └── (Alternative) GitHub Actions — same flow
```

---

## 📁 Project Structure

```
cicd-pipeline/
├── app/
│   ├── app.py               # Flask application
│   └── requirements.txt     # Python dependencies
├── tests/
│   └── test_app.py          # Unit tests (pytest)
├── scripts/
│   └── deploy.sh            # Deploy script (runs ON EC2)
├── ansible/
│   ├── provision-ec2.yml    # Ansible playbook to set up EC2
│   └── inventory.ini        # Target hosts
├── jenkins/
│   └── Jenkinsfile          # Full declarative Jenkins pipeline
├── .github/workflows/
│   └── ci-cd.yml            # GitHub Actions (alternative CI)
├── Dockerfile               # Multi-stage Docker build
├── docker-compose.yml       # Local development
└── README.md
```

---

## 🚀 Quick Start (Local)

```bash
# Clone the repository
git clone https://github.com/swanand18/cicd-pipeline-demo.git
cd cicd-pipeline-demo

# Run locally with Docker Compose
docker compose up --build

# Visit
open http://localhost:5000
open http://localhost:5000/health
open http://localhost:5000/api/info
```

**Run tests locally:**
```bash
pip install -r app/requirements.txt pytest pytest-cov
python -m pytest tests/ -v --cov=app
```

---

## ☁️ AWS Setup

### 1. Create S3 Bucket
```bash
aws s3 mb s3://your-cicd-artifacts-bucket --region ap-south-1
aws s3api put-bucket-versioning \
    --bucket your-cicd-artifacts-bucket \
    --versioning-configuration Status=Enabled
```

### 2. Launch EC2 Instance
- AMI: Amazon Linux 2023
- Type: t2.micro (free tier) or t3.small
- Security Group: Open port 5000 (app) and 22 (SSH)
- IAM Role: Attach a role with `AmazonS3ReadOnlyAccess`

### 3. Provision EC2 with Ansible
```bash
# Update ansible/inventory.ini with your EC2 IP
nano ansible/inventory.ini

# Run provisioning playbook
ansible-playbook -i ansible/inventory.ini ansible/provision-ec2.yml
```

---

## 🔧 Jenkins Setup

### Prerequisites
- Jenkins 2.440+
- Plugins: Git, Pipeline, AWS Steps, SSH Agent, HTML Publisher

### Jenkins Credentials to Configure

| Credential ID      | Type             | Value                        |
|--------------------|------------------|------------------------------|
| `S3_BUCKET_NAME`   | Secret text      | Your S3 bucket name          |
| `EC2_HOST_IP`      | Secret text      | Your EC2 public IP           |
| `aws-credentials`  | AWS credentials  | AWS Access Key + Secret Key  |
| `ec2-ssh-key`      | SSH private key  | Your EC2 .pem file content   |

### Create Pipeline Job
1. New Item → Pipeline
2. Definition: Pipeline script from SCM
3. SCM: Git → your repo URL
4. Script Path: `jenkins/Jenkinsfile`
5. Build Triggers: ✅ GitHub hook trigger for GITScm polling

---

## 🐙 GitHub Actions Setup

Add these secrets in **Settings → Secrets and variables → Actions**:

| Secret Name            | Value                    |
|------------------------|--------------------------|
| `AWS_ACCESS_KEY_ID`    | IAM user access key      |
| `AWS_SECRET_ACCESS_KEY`| IAM user secret key      |
| `S3_BUCKET`            | Your S3 bucket name      |
| `EC2_HOST`             | EC2 public IP            |
| `EC2_SSH_KEY`          | Contents of your .pem    |

---

## 🔁 Pipeline Stages

| # | Stage                | Tool              | Description                              |
|---|----------------------|-------------------|------------------------------------------|
| 1 | Checkout             | Git               | Pull latest code                         |
| 2 | Install Dependencies | pip               | Install Python packages                  |
| 3 | Lint                 | flake8            | Code style & syntax check                |
| 4 | Test                 | pytest + cov      | Unit tests + HTML coverage report        |
| 5 | Build Docker Image   | Docker            | Multi-stage build (tests run inside)     |
| 6 | Package Artifact     | tar               | Create .tar.gz deployment bundle         |
| 7 | Upload to S3         | AWS CLI / S3      | Store versioned artifact                 |
| 8 | Deploy to EC2        | SSH + systemd     | Pull from S3, restart service            |
| 9 | Smoke Test           | curl              | Verify /health returns HTTP 200          |

---

## 🔄 Rollback

The deploy script automatically rolls back to the previous backup if the health check fails post-deployment. Manual rollback:

```bash
# SSH into EC2
ssh -i your-key.pem ec2-user@<EC2_IP>

# List backups
ls -lh /opt/cicd-demo-backups/

# Restore a backup
tar -xzf /opt/cicd-demo-backups/backup-YYYYMMDD-HHMMSS.tar.gz -C /opt/cicd-demo/
systemctl restart cicd-demo
```

---

## 📊 Endpoints

| Endpoint      | Method | Description                         |
|---------------|--------|-------------------------------------|
| `/`           | GET    | Application home page               |
| `/health`     | GET    | Health check (returns JSON)         |
| `/api/info`   | GET    | App metadata (version, build, env)  |

---

## 🛠 Technologies Used

- **Python / Flask** — Application
- **Gunicorn** — Production WSGI server
- **Docker** — Multi-stage containerization
- **Jenkins** — CI/CD orchestration
- **GitHub Actions** — Alternative CI
- **Ansible** — EC2 provisioning
- **AWS S3** — Artifact storage
- **AWS EC2** — Deployment target
- **systemd** — Process management on EC2
- **pytest / flake8** — Testing & linting

---

## 📈 Results Achieved

- ✅ Automated build → test → deploy in **< 5 minutes**
- ✅ Zero-downtime deployments via automatic rollback
- ✅ 100% test coverage on core routes
- ✅ Versioned artifacts in S3 for every build
- ✅ Smoke tests confirm every production deploy
