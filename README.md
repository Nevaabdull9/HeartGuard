# Overview

In the United States, someone experiences a heart attack every 40 seconds, contributing to more than 800K heart attacks annually. This underscores the critical need for awareness and prevention. Regularly assessing your risk of suffering a heart attack is crucial, as it allows for timely interventions and lifestyle changes that can significantly reduce the likelihood of life-threatening cardiovascular events.

This project implements a web app that enables doctors to assess the risk of a patient having a heart attack. The web app is powered by a machine learning model trained on a real-world dataset containing patient information.

## Dataset

The [data/heart_attack.csv](data/heart_attack.csv) contains the following information about 261 patients:

- Age: The age of the patient (e.g., 28 years).
- Sex: The gender of the patient (1 = male, 0 = female).
- CP (Chest Pain Type): The type of chest pain experienced (0 = typical angina, 1 = atypical angina, 2 = non-anginal pain, 3 = asymptomatic).
- Trestbps (Resting Blood Pressure): The patient's resting blood pressure in mm Hg (e.g., 130 mm Hg).
- Chol (Serum Cholesterol): The patient's serum cholesterol in mg/dL (e.g., 132 mg/dL).
- FBS (Fasting Blood Sugar): Whether the patient's fasting blood sugar is > 120 mg/dL (1 = true, 0 = false).
- Restecg (Resting Electrocardiographic Results): The results of the resting ECG (0 = normal, 1 = having ST-T wave abnormality, 2 = showing probable or definite left ventricular hypertrophy).
- Thalach (Maximum Heart Rate Achieved): The maximum heart rate achieved during exercise (e.g., 185 bpm).
- Exang (Exercise Induced Angina): Whether the patient experienced angina during exercise (1 = yes, 0 = no).
- Oldpeak: The ST depression induced by exercise relative to rest (e.g., 0).
- Heart Attack: Whether the patient is at risk of having a heart attack (1 = yes, 0 = no).

## Part 1: SageMaker & S3

The Terraform code in [part1](part1) creates an S3 bucket and uploads [data/heart_attack.csv](data/heart_attack.csv) to it. It also creates a SageMaker domain and user profile with the necessary permissions for training the machine learning model.

After the infrastructure is created, create a JupyterLab Space and use it to train the logistic regression model. Serialize the model and scaler using Python's [joblib](https://joblib.readthedocs.io/en/stable/) and download both files (`logistic_model.pkl` and `scaler.pkl`) to the `src/` directory.

## Part 2: RDS Database

The Terraform code in [part2](part2) creates a PostgreSQL database using RDS for authenticating web app users.

```
rds_instance_arn = "arn:aws:rds:us-west-1:<account-id>:db:heartdb"
rds_instance_public_ip = "<rds-endpoint>"
```

Update [config.ini](config.ini) with your database **host** and credentials. Build a Docker image and push it to ECR:

```bash
docker build --platform linux/amd64 -t heart-attack-predictor .
```

```bash
aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <account-id>.dkr.ecr.<region>.amazonaws.com

docker tag heart-attack-predictor <account-id>.dkr.ecr.<region>.amazonaws.com/<repo>:heart-attack-predictor

docker push <account-id>.dkr.ecr.<region>.amazonaws.com/<repo>:heart-attack-predictor
```

## Part 3: ECS Deployment

The Terraform code in [part3](part3) deploys the web app using ECS Fargate.

```
Public IP (or name endpoint) of ECS service: http://<ecs-public-ip>:5000
```
