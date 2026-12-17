# HeartGuard

A web app that helps doctors estimate a patient's risk of a heart attack. It uses a logistic regression model trained in Amazon SageMaker and runs on AWS infrastructure provisioned entirely with Terraform.

> **Note:** This is a portfolio project built on a small public dataset. It is not a medical device and should not be used for real clinical decisions.

## Why

In the U.S., someone has a heart attack about every 40 seconds, which adds up to more than 800,000 a year. Regular risk checks make earlier treatment and lifestyle changes possible. HeartGuard gives a doctor a quick, data-driven second opinion from ten routine clinical measurements.

## Features

- **Doctor accounts:** sign up and log in. Passwords are hashed with bcrypt, and sessions are managed with Flask-Login.
- **Risk assessment:** enter a patient's vitals and get an instant high-risk or low-risk prediction. Only logged-in users can reach this page.
- **Fully automated infrastructure:** everything is defined in Terraform, from the S3 bucket holding the data to the ECS service running the app.

## Architecture

```
                 ┌──────────────┐
 heart_attack.csv│   Amazon S3  │──► SageMaker (JupyterLab) ──► logistic_model.pkl + scaler.pkl
                 └──────────────┘
                                                       │ baked into image
 Doctor ──► ECS Fargate (Flask app, Docker) ◄── Amazon ECR
                 │            │
                 ▼            ▼
      RDS PostgreSQL     CloudWatch Logs
      (user accounts)
```

| Terraform module | What it creates |
| --- | --- |
| [`part1/`](part1) | S3 bucket with the dataset, SageMaker domain and user profile, and IAM execution role |
| [`part2/`](part2) | RDS PostgreSQL instance, security groups, and subnet group for user authentication |
| [`part3/`](part3) | ECS Fargate cluster, service, and task definition; IAM task roles; CloudWatch log group |

## Model

- **Algorithm:** logistic regression with standardized features (scikit-learn `StandardScaler` + `LogisticRegression`).
- **Data:** [`data/heart_attack.csv`](data/heart_attack.csv) has 261 patients and 10 clinical features. 98 of the patients are labeled high risk.
- **Performance:** about 82% accuracy and 0.88 ROC-AUC with 5-fold stratified cross-validation.

| Feature | Description |
| --- | --- |
| `age` | Age in years |
| `sex` | 1 = male, 0 = female |
| `cp` | Chest pain type (0 typical angina, 1 atypical angina, 2 non-anginal, 3 asymptomatic) |
| `trestbps` | Resting blood pressure (mm Hg) |
| `chol` | Serum cholesterol (mg/dL) |
| `fbs` | Fasting blood sugar > 120 mg/dL (1 = true) |
| `restecg` | Resting ECG (0 normal, 1 ST-T abnormality, 2 left ventricular hypertrophy) |
| `thalach` | Maximum heart rate achieved (bpm) |
| `exang` | Exercise-induced angina (1 = yes) |
| `oldpeak` | ST depression induced by exercise relative to rest |

## Tech stack

**App:** Python, Flask, Flask-Login, Flask-WTF, SQLAlchemy, bcrypt, scikit-learn  
**Infrastructure:** Terraform, Docker, AWS (S3, SageMaker, RDS PostgreSQL, ECR, ECS Fargate, CloudWatch, IAM)

## Deploying it yourself

**Prerequisites:** an AWS account, the AWS CLI, Terraform, and Docker.

### 1. Data and training (`part1/`)

```bash
cd part1 && terraform init && terraform apply
```

This creates the S3 bucket, uploads the dataset, and sets up a SageMaker domain. Open a JupyterLab space in SageMaker, train the logistic regression model, and export it with `joblib`. Save `logistic_model.pkl` and `scaler.pkl` into `src/`.

### 2. Database (`part2/`)

```bash
cd part2 && terraform init && terraform apply
```

Copy `config.ini.example` to `config.ini` and fill in the RDS endpoint and credentials it prints. Don't commit `config.ini`.

### 3. Build and push the image

```bash
docker build --platform linux/amd64 -t heart-attack-predictor .

aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com
docker tag heart-attack-predictor <account-id>.dkr.ecr.<region>.amazonaws.com/<repo>:heart-attack-predictor
docker push <account-id>.dkr.ecr.<region>.amazonaws.com/<repo>:heart-attack-predictor
```

### 4. Deploy (`part3/`)

```bash
cd part3 && terraform init && terraform apply
```

The app is served at `http://<ecs-public-ip>:5000`.

### Tear down

Run `terraform destroy` in `part3/`, `part2/`, and `part1/`, in that order, to avoid ongoing AWS charges.

## Project structure

```
├── data/heart_attack.csv     # training data
├── part1/  part2/  part3/    # Terraform modules (see Architecture)
├── src/app/                  # Flask app: routes, models, forms
├── templates/  static/       # HTML templates and CSS
├── Dockerfile
└── config.ini.example        # database config template
```
