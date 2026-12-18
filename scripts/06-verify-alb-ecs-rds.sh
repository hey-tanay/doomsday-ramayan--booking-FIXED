#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
ALB="${ALB_DNS:-$(aws elbv2 describe-load-balancers --region "$REGION" --query 'LoadBalancers[?LoadBalancerName==`tanay-gaikwad-alb`].DNSName' --output text)}"
[[ -n "$ALB" && "$ALB" != "None" ]] || { echo "❌ ALB not found. Set ALB_DNS manually."; exit 1; }
echo "🌐 ALB: http://$ALB"
aws ecs describe-services --cluster tanay-gaikwad-cluster --services tanay-gaikwad-service --region "$REGION" \
  --query 'services[0].{Status:status,Desired:desiredCount,Running:runningCount,Pending:pendingCount}'
aws rds describe-db-instances --db-instance-identifier tanay-gaikwad-postgres --region "$REGION" \
  --query 'DBInstances[0].{Status:DBInstanceStatus,Public:PubliclyAccessible,Endpoint:Endpoint.Address}'
echo "🩺 Health:"; curl -fsS "http://$ALB/health"; echo
echo "➕ Create employee:"
curl -fsS -X POST "http://$ALB/employees" -H 'Content-Type: application/json' \
  -d '{"name":"Ulhas","department":"DevOps"}'; echo
echo "👥 Employees:"; curl -fsS "http://$ALB/employees"; echo
echo "✅ ALB → ECS → RDS verification complete"
