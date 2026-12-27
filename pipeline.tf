resource "aws_s3_bucket" "codepipeline_artifacts" {
  bucket = "majda-codepipeline-artifacts-2026"
}

resource "aws_s3_bucket_public_access_block" "artifacts_block_public" {
  bucket                  = aws_s3_bucket.codepipeline_artifacts.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_iam_role" "codebuild_role" {
  name = "majda-codebuild-security-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = join(".", ["codebuild", "amazonaws", "com"]) }
    }]
  })
}

resource "aws_codebuild_project" "terraform_security_scan" {
  name         = "aws-terraform-security-scan"
  description  = "Validates Terraform and runs Checkov security checks"
  service_role = aws_iam_role.codebuild_role.arn

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "buildspec.yml"
  }
}

resource "aws_iam_role" "codepipeline_role" {
  name = "majda-codepipeline-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = join(".", ["codepipeline", "amazonaws", "com"]) }
    }]
  })
}

resource "aws_codepipeline" "devsecops_pipeline" {
  name     = "majda-aws-devsecops-pipeline"
  role_arn = aws_iam_role.codepipeline_role.arn

  artifact_store {
    location = aws_s3_bucket.codepipeline_artifacts.bucket
    type     = "S3"
  }

  stage {
    name = "Source"
    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["source_output"]

      configuration = {
        ConnectionArn    = "arn:aws:codestar-connections:us-east-1:123456789012:connection/example-id"
        FullRepositoryId = "Majda1SE/aws-secure-cloud-baseline"
        BranchName       = "main"
      }
    }
  }

  stage {
    name = "Security_Validation"
    action {
      name             = "Terraform_and_Checkov_Scan"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source_output"]
      version          = "1"

      configuration = {
        ProjectName = aws_codebuild_project.terraform_security_scan.name
      }
    }
  }
}
