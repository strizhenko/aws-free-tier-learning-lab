![GitHub last commit](https://img.shields.io/github/last-commit/strizhenko/aws-free-tier-learning-lab)
![GitHub repo size](https://img.shields.io/github/repo-size/strizhenko/aws-free-tier-learning-lab)
![GitHub Actions Workflow Status](https://img.shields.io/github/actions/workflow/status/strizhenko/aws-free-tier-learning-lab/infra-cleanup.yml)

# AWS Free Tier Learning Lab 🚀

![AWS Architecture](https://img.shields.io/badge/AWS-Learning%20Lab-orange)
![GitHub](https://img.shields.io/badge/GitHub-Repository-blue)
![License](https://img.shields.io/badge/License-MIT-yellow)

## 📋 О проекте
30-дневный практический план освоения AWS в рамках бесплатного аккаунта. Все ресурсы развертываются с соблюдением best practices безопасности и cost-optimization.

## 🏗️ Демонстрационные архитектуры
1. **Базовый веб-сервер** - EC2 + VPC + Security Groups
2. **Бессерверное API** - API Gateway + Lambda + DynamoDB
3. **Полноценное веб-приложение** - S3 + CloudFront + RDS

## 🚀 Быстрый старт
```bash
# Клонировать репозиторий
git clone https://github.com/yourusername/aws-free-tier-learning-lab.git

# Развернуть инфраструктуру
aws cloudformation deploy \
  --template-file infrastructure/cloudformation/basic-vpc-ec2.yml \
  --stack-name learning-lab \
  --capabilities CAPABILITY_IAM
📊 Прогресс обучения
Дневник прогресса

Гайд по Free Tier

👤 Автор
[Ваше Имя] - AWS энтузиаст
