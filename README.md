# AWS Zero-Trust Security & CodePipeline CI/CD Baseline (Terraform)

## Overview
This repository defines an AWS-native DevSecOps pipeline and encrypted cloud storage baseline using Terraform. The entire CI/CD workflow runs inside AWS using AWS CodePipeline, AWS CodeBuild, and least-privilege IAM Roles and Inline Policies.

## Architecture Flow
```mermaid
flowchart LR
    A[GitHub Repository<br/>main branch] -->|CodeStar Connection| B[AWS CodePipeline<br/>Source Stage]
    B -->|Stores Zip Artifact| C[(Private S3<br/>Artifact Bucket)]
    B -->|Triggers Security Gate| D[AWS CodeBuild<br/>Amazon Linux Container]
    D -->|Runs buildspec.yml| E{Terraform Validate<br/>& Checkov Audit}
    E -->|Pass| F[(Private S3 Data Bucket<br/>KMS Encryption + Versioning)]
    E -->|Fail| G[Block Deployment]
```

1. **Source Stage (AWS CodePipeline):** Detects commits pushed to the `main` branch via AWS CodeStar Connections and stores build artifacts in a private, public-access-blocked S3 bucket.
2. **Security Validation Stage (AWS CodeBuild):** Executes `buildspec.yml` inside an isolated Amazon Linux container to run `terraform validate` and **Checkov** policy-as-code security audits.
3. **Target Infrastructure (`main.tf`):** Provisions a private AWS S3 bucket protected by customer-managed **AWS KMS** encryption (with automatic annual key rotation), S3 Block Public Access, and Object Versioning.

## Files in This Repository
* `main.tf` — Encrypted S3 storage and KMS key configuration.
* `pipeline.tf` — Parameterized AWS CodePipeline, AWS CodeBuild project, artifact S3 bucket, and least-privilege IAM roles/policies.
* `buildspec.yml` — AWS CodeBuild specification for installing Terraform/Checkov and running security validation.

## Technologies Used
* **AWS Services:** AWS CodePipeline, AWS CodeBuild, IAM, S3, KMS
* **Infrastructure as Code:** Terraform (HCL)
* **Security Auditing:** Checkov
