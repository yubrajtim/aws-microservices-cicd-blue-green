# AWS Microservices DevSecOps Pipeline

Infrastructure as Code | Containerized Microservices |
Automated Security Gates | ECS Fargate | Blue/Green Deployment

## Project Overview

This project demonstrates an AWS-native CI/CD pipeline
for building, testing, securing, and deploying containerized
microservices using automated infrastructure provisioning.

An AWS certification practice quiz serves as the application
workload, allowing the complete software delivery lifecycle
to be demonstrated through a functional application.

The project originated as an NPower AWS capstone and was
subsequently extended into an independent technical portfolio
with additional security hardening, automated security gates,
and regression testing.

## Engineering Objectives

- Automate infrastructure provisioning using CloudFormation.
- Build and deploy independently containerized services.
- Eliminate manual container image publishing.
- Integrate security scanning into the delivery pipeline.
- Prevent vulnerable images from reaching ECR under the
  configured security enforcement policy.
- Demonstrate ECS blue/green deployment and traffic switching.
- Automate infrastructure lifecycle management.
- Document security risks and architectural trade-offs.

## Application Architecture

![AWS microservices DevSecOps architecture](docs/Capstone-Architecture_V3.png)

[Editable Draw.io diagram](docs/Capstone-Architecture_V3.drawio) · [Deployment evidence](docs/evidence/README.md)

| Component | Technology | Responsibility |
|---|---|---|
| Frontend | HTML, CSS, JavaScript, NGINX | Quiz interface |
| Questions API | Python, Flask, Gunicorn | Retrieve quiz questions |
| Scoring API | Python, Flask, Gunicorn | Validate answers and calculate scores |
| Database | Amazon DynamoDB | Store application data |
| Container runtime | Amazon ECS Fargate | Run application containers |
| Traffic routing | Application Load Balancer | Route requests to ECS services |
| Content delivery | Amazon CloudFront | Provide application entry point |

### Application Traffic Flow

    User
      |
      v
    Amazon CloudFront
      |
      v
    Application Load Balancer
      |
      +-- Frontend ECS Service
      |
      +-- Questions ECS Service --> DynamoDB
      |
      +-- Scoring ECS Service ----> DynamoDB

Each ECS service has its own container image and
blue/green target group pair.

## AWS Services

| AWS Service | Purpose |
|---|---|
| CloudFormation | Infrastructure provisioning |
| CodeConnections | GitHub source integration |
| CodePipeline | CI/CD orchestration |
| CodeBuild | Testing, image building and security scanning |
| ECR | Container image registry |
| ECS | Container orchestration |
| Fargate | Serverless container compute |
| Elastic Load Balancing | Application routing and traffic switching |
| CloudFront | Application delivery |
| DynamoDB | Managed NoSQL database |
| VPC | Network isolation |
| IAM | Access control and service permissions |
| Secrets Manager | CloudFront origin verification secret |
| CloudWatch | Application and build logging |
| S3 | Pipeline artifact storage |
| AWS WAF | Optional application protection |
| ACM | Optional certificate management |
| Route 53 | Optional DNS management |

## CI/CD Pipeline

    Developer
        |
        v
    GitHub
        |
        v
    AWS CodePipeline
        |
        v
    AWS CodeBuild
        |
        +-- Install dependencies
        +-- Application contract tests
        +-- CloudFormation structural validation
        +-- Repository secret scanning
        +-- Infrastructure security assessment
        +-- Build all container images
        +-- Container vulnerability scanning
        |
        v
    Amazon ECR
        |
        v
    Manual Approval
        |
        v
    ECS Blue/Green Deployment
        |
        v
    ALB Traffic Switch

The build process validates all selected container images
before publishing any of them to ECR.

Deployment artifacts are generated only after all selected
image pushes succeed.

## Blue/Green Deployment

The architecture uses native Amazon ECS blue/green deployment
with Application Load Balancer target groups.

Each of the three ECS services has a pair of target groups,
providing six target groups in total.

The intended deployment lifecycle is:

1. Build and validate new container images.
2. Publish approved images to ECR.
3. Approve the release.
4. Start replacement ECS tasks.
5. Register replacement tasks with the alternate target group.
6. Verify deployment health.
7. Shift production traffic to the new deployment.
8. Retire the previous deployment according to its configuration.

The objective is to minimize deployment-related interruption
and provide a controlled release mechanism.

## DevSecOps Security Controls

- Trivy container vulnerability scanning.
- Repository secret scanning.
- Infrastructure-as-Code security assessment.
- SHA-256 digest-pinned base images.
- Explicit application dependency versions.
- Non-root container execution.
- Operating system security updates during image builds.
- Immutable ECR image tags.
- ECR scan-on-push configuration.
- ALB invalid HTTP header filtering.
- Security group isolation.
- Encrypted pipeline artifact storage.
- Optional AWS WAF integration.
- Explicit CodeBuild phase failure handling.

### Security Enforcement Policy

| Security Check | Action |
|---|---|
| Application contract failure | BLOCK |
| CloudFormation structural failure | BLOCK |
| Detected repository secret | BLOCK |
| Scanner execution failure | BLOCK |
| CRITICAL container vulnerability | BLOCK |
| Fixable HIGH container vulnerability | BLOCK |
| Unfixed HIGH container vulnerability | REPORT |
| Infrastructure misconfiguration | REPORT |
| ECR publishing failure | BLOCK |

Infrastructure findings remain report-only and require
review and explicit risk acceptance before deployment.

## Security Assessment Results

Assessment date: December 17, 2026.

| Component | Before | After | Resolved |
|---|---:|---:|---:|
| Scoring API | 60 | 49 | 11 |
| Questions API | 60 | 49 | 11 |
| Frontend | 6 | 0 | 6 |
| Infrastructure | 6 | 5 | 1 |
| Total reported findings | 132 | 103 | 29 |

Approximately 22% reduction in reported scanner findings.

No CRITICAL container vulnerabilities were reported in
the assessed application images. Remaining backend findings
are HIGH severity operating system package findings for
which no fixed version was reported at assessment time.

Five infrastructure findings remain, including two
CRITICAL findings.

These results represent point-in-time scanner findings,
not unique CVEs or a guarantee of application security.

See the [Security Assessment](docs/security-assessment.md)
for the complete assessment, enforcement policy, test results,
residual risks and production hardening recommendations.

## Repository Structure

    aws-microservices-cicd-blue-green/
    |
    +-- frontend/
    +-- questions-api/
    +-- scoring-api/
    +-- data/
    +-- docs/
    |   +-- Capstone-Architecture_V3.drawio
    |   +-- Capstone-Architecture_V3.png
    |   +-- evidence/
    |   +-- demo-checklist.md
    |   +-- security-assessment.md
    |
    +-- infrastructure/
    |   +-- cloudformation/
    |       +-- foundation.json
    |       +-- application.json
    |       +-- cicd.json
    |       +-- buildspec.yml
    |       +-- frontend.Dockerfile
    |       +-- parameters/
    |       +-- scripts/
    |       +-- tests/
    |
    +-- Dockerfile
    +-- capstone.sh
    +-- README.md

## Getting Started

### Prerequisites for Local Validation

- Git
- Python 3.12
- Bash or Git Bash on Windows
- Internet access for dependency installation

AWS credentials and Docker are not required for the
basic local project checks.

### 1. Clone the Repository

    git clone https://github.com/yubrajtim/aws-microservices-cicd-blue-green.git

### 2. Open the Project Directory

    cd aws-microservices-cicd-blue-green

### 3. Prepare the Python Environment

    bash capstone.sh prepare

This creates a local Python environment and installs
the required application dependencies.

### 4. Run Local Project Checks

    bash capstone.sh check

The checks validate the quiz bank, CloudFormation templates,
and application contracts using simulated data.

### 5. Explore Available Commands

    bash capstone.sh --help

## Run Security Assessments

Docker must be installed and running for these commands.

### Repository and Infrastructure Assessment

    bash infrastructure/cloudformation/scripts/security-scan.sh source

### Container Vulnerability Assessment

    bash infrastructure/cloudformation/scripts/security-scan.sh image IMAGE_TAG

Replace IMAGE_TAG with an existing local Docker image tag.

## Infrastructure as Code

The infrastructure is organized into three CloudFormation
templates.

| Template | Responsibility |
|---|---|
| foundation.json | Shared networking, ECR repositories and database resources |
| application.json | ECS services, load balancing and application delivery |
| cicd.json | CodeBuild, CodePipeline and deployment automation |

See the [AWS Deployment Guide](infrastructure/cloudformation/README.md)
for configuration and deployment instructions.

AWS deployment requires an AWS account, configured credentials,
appropriate IAM permissions, AWS CLI, Docker, and a configured
GitHub connection.

Deploying this infrastructure may incur AWS charges.

## Infrastructure Lifecycle Management

The project includes automation for:

- Environment preparation.
- Infrastructure provisioning.
- Initial container image publishing.
- Application deployment.
- CI/CD pipeline provisioning.
- Capacity pause and resume.
- Infrastructure state snapshots.
- Infrastructure decommissioning.

Use the AWS deployment guide for the supported commands
and required configuration.

## Validation Results

| Validation | Status |
|---|---|
| Application contract tests | 3 of 3 passed |
| CloudFormation structural validation | 3 of 3 passed |
| Blue/green target group configuration | Passed |
| Shell script syntax validation | 9 of 9 passed |
| Buildspec YAML validation | Passed |
| Python dependency consistency | Passed |
| Container health endpoint testing | Passed |
| Non-root container verification | Passed |
| Actual container security scans | Completed |
| Synthetic credential detection | Passed |
| Security failure propagation | Passed |
| Build and publishing orchestration | Mock-tested |
| Hardened AWS deployment | Pending |
| Hardened CodeBuild execution | Pending |
| Hardened blue/green deployment | Pending |

## Architectural Trade-offs

This project prioritizes a cost-conscious demonstration
environment while preserving the core characteristics of
an automated cloud delivery pipeline.

Production deployments should additionally evaluate:

- Private networking and VPC endpoints.
- End-to-end TLS encryption.
- Restricted outbound connectivity.
- Customer-managed KMS encryption.
- Enforced infrastructure security policies.
- Dependency and vulnerability lifecycle management.
- Runtime monitoring and deployed-environment security testing.

The project is not certified as production-ready.

## Documentation

- [Architecture Diagram (PNG)](docs/Capstone-Architecture_V3.png)
- [Editable Architecture Diagram (Draw.io)](docs/Capstone-Architecture_V3.drawio)
- [AWS Deployment Evidence](docs/evidence/README.md)
- [AWS Deployment Guide](infrastructure/cloudformation/README.md)
- [Demo Checklist](docs/demo-checklist.md)
- [Security Assessment](docs/security-assessment.md)

## Project Background and Attribution

Originally developed as a collaborative NPower AWS capstone
project.

Subsequent portfolio enhancements focus on infrastructure
automation, container security, DevSecOps integration,
failure handling, and technical documentation.

Contributor attribution and code and dataset licensing
are pending final review before public distribution.

## Project Status

Local security hardening and regression validation are complete.

AWS infrastructure was deployed and the end-to-end pipeline successfully
released application v1, including manual approval and three ECS services.
The [deployment evidence](docs/evidence/README.md) records the successful
release, running services, and blue/green target-group configuration.

The AWS demonstration environment was subsequently decommissioned to avoid
ongoing infrastructure charges. It can be recreated with the CloudFormation
templates and deployment scripts. Contributor attribution and licensing
review remain pending.
