#!/bin/bash

set -euo pipefail

# Destroy Mode

if [ "${1:-}" = "destroy" ]; then
 terraform -chdir=infra destroy -auto-approve
 exit 0
fi

# Ensure Evidence Directory Exists

mkdir -p evidence

# Build Docker Image

docker build -t net2008-pa3:1.0 app/

# Terraform

terraform -chdir=infra init

terraform -chdir=infra fmt -check

terraform -chdir=infra validate

terraform -chdir=infra apply -auto-approve \
 > evidence/terraform_apply.txt

# Read Terraform Outputs

REPORT_URL=$(terraform -chdir=infra output -raw report_url)

STUDENT_ID=$(terraform -chdir=infra output -raw student_id_last4)

# Keep Student ID In One Place

cat > ansible/group_vars/all.yml <<EOF
student_id_last4: "$STUDENT_ID"
EOF

# Run Ansible First Pass

ansible-playbook \
 -i ansible/inventory.ini \
 ansible/site.yml

# Run Ansible Second Pass

ansible-playbook \
 -i ansible/inventory.ini \
 ansible/site.yml \
 > evidence/ansible_run2.txt

# Validate Website

python3 tools/check_report.py "$REPORT_URL" \
 > evidence/check_report.txt

# Save Published Summary

curl -s "$REPORT_URL/summary.json" \
 -o evidence/summary.json

# Complete

echo "PA3 Automation Complete"
echo "Student ID: $STUDENT_ID"
echo "Report URL: $REPORT_URL"
