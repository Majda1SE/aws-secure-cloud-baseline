# AWS Zero-Trust Security & CodePipeline CI/CD Baseline (Terraform)

## Overview
This repository defines an **AWS-native DevSecOps pipeline** and encrypted cloud storage baseline using **Terraform**. Instead of relying on external CI runners, the CI/CD workflow is provisioned inside AWS using **AWS CodePipeline**, **AWS CodeBuild**, and least-privilege **IAM Roles**.

## Architecture Flow
1. **Source Stage (AWS CodePipeline):** Detects new commits pushed to the `main` branch via AWS CodeStar Connections and stores artifacts in a private S3 artifact bucket.
2. **Security Validation Stage (AWS CodeBuild):** Executes `buildspec.yml` inside an isolated Amazon Linux container to run `terraform validate` and **Checkov** policy-as-code security audits.
3. **Target Infrastructure (`main.tf`):** Provisions a private AWS S3 bucket protected by customer-managed **AWS KMS** encryption (with automatic key rotation), S3 Block Public Access, and Object Versioning.

## Files in This Repository
* `main.tf` — Encrypted S3 storage and KMS key configuration.
* `pipeline.tf` — AWS CodePipeline, AWS CodeBuild project, artifact S3 bucket, and IAM service roles.
* `buildspec.yml` — AWS CodeBuild specification for Terraform validation and Checkov security scanning.

## Technologies Used
* **AWS Services:** AWS CodePipeline, AWS CodeBuild, IAM, S3, KMS
* **Infrastructure as Code:** Terraform (HCL)
* **Security Auditing:** Checkov
