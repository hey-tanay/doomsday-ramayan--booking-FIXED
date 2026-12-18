# 🪜 START HERE — Exact implementation sequence

## 1️⃣ AWS Console: launch dev EC2
- Region: Mumbai `ap-south-1`
- Name: `dev-workstation`
- Ubuntu Server 24.04 LTS, `t3.medium`, 20 GB
- Key pair: `tanay-gaikwad-key.pem`
- Security group: SSH 22 from My IP only

## 2️⃣ SSH and install tools
```bash
chmod 400 tanay-gaikwad-key.pem
ssh -i tanay-gaikwad-key.pem ubuntu@<EC2_PUBLIC_IP>
bash scripts/01-install-dev-tools.sh
newgrp docker
bash scripts/00-check-tools.sh
```

## 3️⃣ Verify AWS access
Attach an IAM role to EC2 if possible.
```bash
aws sts get-caller-identity
```

## 4️⃣ Test app and Docker
```bash
cd app && npm ci && npm test && cd ..
docker build -t employee-app:v1 ./app
docker run -d -p 3000:3000 --name employee employee-app:v1
curl http://localhost:3000/health
docker rm -f employee
```

## 5️⃣ GitHub repository
Create empty repo `tanay-gaikwad-3tier`, then:
```bash
git init
git add .
git commit -m "Initial commit - employee management app"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/tanay-gaikwad-3tier.git
git push -u origin main
```

## 6️⃣ Terraform state bucket — fully automatic
No manual S3 bucket creation and no editing of `versions.tf`.
Scripts 03, 05 and 11 create `cm-tfstate-<your-account-id>-ap-south-1` themselves (versioned, encrypted, private) and run `terraform init` against it.
Optional pre-check: `bash scripts/02-create-tfstate-bucket.sh`

## 7️⃣ Terraform plan and create ECR
```bash
export TF_VAR_db_password='<strong-password>'
bash scripts/03-terraform-plan-ecr.sh
```

## 8️⃣ Build and push image
```bash
bash scripts/04-build-push-ecr.sh
```

## 9️⃣ Full Terraform apply
```bash
export TF_VAR_db_password='<strong-password>'
bash scripts/05-terraform-apply.sh
```

## 🔟 Verify ALB → ECS → RDS
```bash
bash scripts/06-verify-alb-ecs-rds.sh
```

## 1️⃣1️⃣ Jenkins EC2 and installation
Launch Ubuntu `t3.medium`, SSH 22 + Jenkins 8080 from My IP only, attach IAM instance profile.
```bash
bash scripts/07-install-jenkins.sh
bash scripts/08-jenkins-post-install-check.sh
```

## 1️⃣2️⃣ Jenkins plugins and job
Follow `docs/jenkins-setup.md`. Install plugins from `jenkins/plugins.txt`. Create Pipeline job `tanay-gaikwad-cicd`, SCM Git, branch `*/main`, script path `Jenkinsfile`, Poll SCM `H/2 * * * *`.

## 1️⃣3️⃣ Automated deployment test
Change the app version/text, commit and push. Watch Jenkins stages, ECR image tag, ECS revision and ALB response.

## 1️⃣4️⃣ Monitoring and rollback
```bash
bash scripts/09-monitoring.sh
bash scripts/10-rollback.sh
```

## 1️⃣5️⃣ Cleanup
```bash
export TF_VAR_db_password='<strong-password>'
bash scripts/11-cleanup.sh
```
The script offers to delete the state bucket too. Then terminate EC2 instances and check Billing.
