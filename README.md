# AWS Microservices DevSecOps Pipeline

An automated AWS CI/CD pipeline for a containerized quiz application, built with CloudFormation, CodePipeline, CodeBuild, ECR, and ECS Fargate.

**Status:** Successfully deployed and demonstrated on December 17, 2026. The AWS environment has since been decommissioned to avoid ongoing costs.

[Deployment evidence](docs/evidence/README.md) | [Deployment guide](infrastructure/cloudformation/README.md) | [Security assessment](docs/security-assessment.md)

## Architecture

![AWS microservices DevSecOps architecture](docs/Capstone-Architecture_V3.png)

[Editable Draw.io diagram](docs/Capstone-Architecture_V3.drawio)

| Component | Technology |
|---|---|
| Frontend | NGINX, HTML, CSS, JavaScript |
| Questions and scoring APIs | Python, Flask, Gunicorn |
| Database | Amazon DynamoDB |
| Containers | Docker, Amazon ECR, ECS Fargate |
| Traffic routing | CloudFront, Application Load Balancer |
| Infrastructure and delivery | CloudFormation, CodeConnections, CodePipeline, CodeBuild |

## CI/CD workflow

1. Push code to GitHub.
2. CodeBuild runs contract tests, CloudFormation validation, and secret scanning.
3. Build and scan all three container images.
4. Publish approved images to private ECR repositories.
5. Manually approve the release.
6. Deploy using native ECS blue/green deployment, with six ALB target groups and a two-minute bake period.

## Deployment results

| Result | Evidence |
|---|---|
| Successful v1 pipeline release in 9m 45s, including approval | [Pipeline execution](docs/evidence/03-codepipeline-execution-history.png) |
| Successful CodeBuild execution in 2m 14s | [Build history](docs/evidence/04-codebuild-build-history.png) |
| Three running ECS services | [ECS services](docs/evidence/08-ecs-three-running-fargate-services.png) |
| Six target groups with 100/0 traffic weights per service | [ALB routing](docs/evidence/10-alb-listener-rules-and-traffic-weights.png) |
| Verified blue/green cutover on all three services (revision 3 to 4) | [Verification JSON](docs/evidence/blue-green-verification-sanitized.json) |
| Three successful CloudFormation stacks | [Infrastructure](docs/evidence/11-cloudformation-three-stacks.png) |
| Working quiz and scoring | [Application](docs/evidence/14-application-v1.png) |

[View all 16 sanitized deployment screenshots](docs/evidence/README.md).

The sanitized baseline and verification JSON document task revision changes and target-group cutover for all three services. Zero downtime and rollback were not independently measured.

## Security

- Mandatory Trivy secret and image scanning gates block detected secrets, CRITICAL vulnerabilities, and fixable HIGH image vulnerabilities.
- Immutable image tags, digest-pinned base images, non-root containers, encrypted artifacts, and restricted task ingress.
- Point-in-time assessment: reported scanner findings reduced from 132 to 103 (approximately 22%). Five infrastructure findings remain, including two CRITICAL findings.

The environment is a cost-conscious demonstration, not production-ready. Infrastructure findings are report-only, and the default CloudFront-to-ALB connection uses HTTP.

[Detailed security results and production hardening recommendations](docs/security-assessment.md).

## Getting started

Run local checks without AWS credentials or Docker. Requires Git, Python 3.12, Bash, and internet access to install dependencies.

~~~bash
git clone https://github.com/yubrajtim/aws-microservices-cicd-blue-green.git
cd aws-microservices-cicd-blue-green
bash capstone.sh prepare
bash capstone.sh check
~~~

To deploy in your own AWS account, follow the [deployment guide](infrastructure/cloudformation/README.md). It covers configuration, setup, CI/CD, verification, pause/resume, and teardown. AWS charges may apply.

## Project structure

| Directory | Purpose |
|---|---|
| [frontend/](frontend/) | Quiz interface |
| [questions-api/](questions-api/) | Questions service |
| [scoring-api/](scoring-api/) | Scoring service |
| [infrastructure/cloudformation/](infrastructure/cloudformation/) | Infrastructure templates, automation, and tests |
| [docs/](docs/) | Architecture, security assessment, runbook, and evidence |

## Project background

Originally developed as a collaborative NPower AWS capstone and extended into an independent technical portfolio with security automation and regression testing.

Contributor attribution and code and dataset licensing review remain pending.
