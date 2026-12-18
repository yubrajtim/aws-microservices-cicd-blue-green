# Deployment evidence

Sanitized screenshots from the AWS microservices CI/CD deployment on December 17, 2026. Browser chrome and sensitive account details have been removed; original AWS statuses and application results are preserved.

## CI/CD and container delivery

| Evidence | What it demonstrates |
|---|---|
| [Manual release approval](01-codepipeline-manual-approval.png) | Manual approval gate before deployment. |
| [Successful v1 release](02-codepipeline-successful-v1-release.png) | GitHub source, CodeBuild, manual approval, and deployment of all three services succeeded. |
| [Execution history](03-codepipeline-execution-history.png) | Two successful pipeline executions; the v1 release completed in 9 minutes 45 seconds, including approval. |
| [Build history](04-codebuild-build-history.png) | Successful CodeBuild executions, including the 2-minute 14-second build. |
| [Build phases](05-codebuild-successful-build-phases.png) | Successful provisioning, source download, installation, pre-build, build, post-build, and artifact upload. |
| [ECR repositories](06-ecr-three-private-repositories.png) | Three private container repositories with immutable tags and AES-256 encryption. |
| [Versioned frontend images](07-ecr-frontend-versioned-images.png) | Container image tags and digests support release traceability. |

## AWS infrastructure and traffic routing

| Evidence | What it demonstrates |
|---|---|
| [ECS Fargate services](08-ecs-three-running-fargate-services.png) | Three active services, three running tasks, and completed deployments. |
| [Blue/green target groups](09-alb-six-blue-green-target-groups.png) | Six IP-based ALB target groups across three services. |
| [ALB routing and traffic weights](10-alb-listener-rules-and-traffic-weights.png) | Path-based routing and a 100/0 weighted forwarding configuration for each service; origin verification values are redacted. |
| [CloudFormation stacks](11-cloudformation-three-stacks.png) | Foundation, application, and CI/CD stacks reached successful CloudFormation states. |
| [CloudFront distribution](12-cloudfront-enabled-distribution.png) | Enabled CloudFront distribution. |
| [DynamoDB tables](13-dynamodb-two-on-demand-tables.png) | Two active tables configured with on-demand capacity. |

## Application verification

| Evidence | What it demonstrates |
|---|---|
| [Application v1](14-application-v1.png) | Deployed quiz interface and v1 version indicator. |
| [Correct answer](15-application-correct-answer.png) | Correct-answer feedback and a 100% session score. |
| [Incorrect answer](16-application-incorrect-answer.png) | Incorrect-answer feedback and a 0% session score. |

## Blue/green cutover verification

- [Pre-release production baseline](production-baseline-sanitized.json)
- [Post-release verification](blue-green-verification-sanitized.json)

| Service | Task revision | Production target group | Deployment status |
|---|---|---|---|
| Questions | 3 to 4 | A to B | SUCCESSFUL |
| Scoring | 3 to 4 | A to B | SUCCESSFUL |
| Frontend | 3 to 4 | A to B | SUCCESSFUL |

The baseline matches the previous state in the verification file for every service. Each service changed task definition, production target group, and deployment identifier. The repository's lifecycle verifier checks these conditions before writing its result.

Account, application stack, stack prefix, and resource identifiers are redacted or replaced with consistent aliases. A and B identify distinct target groups, not AWS-assigned colors. The original JSON schema, region, task revision numbers, status values, and resource relationships are preserved. These sanitized files are for documentation only, not for running the verifier.

## Evidence scope

The screenshots document a successful deployment and the observed routing configuration; the sanitized JSON records the verified before/after target-group cutover. Neither evidence set independently establishes zero downtime, rollback behavior, or individual vulnerability scan results.

Sensitive values were permanently removed with opaque redaction or cropping. Resource names, Git commit identifiers, deployment statuses, and timings remain visible for traceability.
