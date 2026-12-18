# Security Assessment and DevSecOps Implementation

Assessment date: December 17, 2026

## Assessment Scope

- Container vulnerability scanning using Trivy
- Infrastructure-as-Code misconfiguration scanning
- Repository secret scanning
- Dependency version management
- Container runtime security
- CloudFormation structural validation
- Application contract and health endpoint testing
- Automated CI/CD security gates
- Build and publishing failure handling

## Implemented Security Controls

- Non-root container execution
- Base container images pinned by SHA-256 digest
- Explicit Python dependency versions
- Operating system security updates during image builds
- Immutable ECR image tags
- ECR scan-on-push configuration
- ALB invalid HTTP header filtering
- CloudFront HTTPS viewer enforcement
- Secret-based CloudFront origin verification
- CloudFront origin-facing managed prefix list
- Security group isolation for ECS tasks
- S3 encryption at rest using SSE-S3
- S3 public access blocking and HTTPS enforcement
- S3 artifact versioning and lifecycle policies
- Optional AWS WAF integration
- Sensitive local configuration excluded from Git
- Trivy scanner pinned by SHA-256 digest
- Automated repository secret detection
- Automated container vulnerability gates
- Security validation before ECR publishing
- Explicit CodeBuild phase failure handling
- Automatic temporary build directory cleanup
- Deployment artifact generation after successful publishing

## Container Vulnerability Results

| Component | Before | After | Resolved |
|---|---:|---:|---:|
| Scoring API | 60 | 49 | 11 |
| Questions API | 60 | 49 | 11 |
| Frontend | 6 | 0 | 6 |
| Total | 126 | 98 | 28 |

All known fixable HIGH and CRITICAL container findings
reported during the assessment were remediated.

The remaining backend findings are HIGH severity
operating system package findings for which the scanner
reported no available fixed version at assessment time.

No CRITICAL container vulnerabilities were reported
in the assessed application images.

These results are point-in-time observations and do not
guarantee that the images are vulnerability-free.

## Infrastructure Security Results

| Metric | Count |
|---|---:|
| Initial findings | 6 |
| Remaining findings | 5 |
| Resolved findings | 1 |

AWS-0052 was resolved by enabling ALB invalid HTTP
header filtering.

The final source assessment reported the same five
remaining infrastructure findings and no new findings.

## Overall Security Improvement

| Assessment | Before | After | Resolved |
|---|---:|---:|---:|
| Container vulnerabilities | 126 | 98 | 28 |
| Infrastructure misconfigurations | 6 | 5 | 1 |
| Total reported findings | 132 | 103 | 29 |

Approximately 22% reduction in reported findings.

These counts represent scanner findings across assessed
components, not unique CVEs or a quantified reduction
in overall security risk.

## Automated Security Enforcement Policy

| Validation | Failure Behavior |
|---|---|
| Dependency installation | BLOCK |
| Application contract tests | BLOCK |
| CloudFormation structural validation | BLOCK |
| Repository secret detection | BLOCK |
| Scanner execution failure | BLOCK |
| Container build failure | BLOCK |
| CRITICAL container vulnerability | BLOCK |
| Fixable HIGH container vulnerability | BLOCK |
| Unfixed HIGH container vulnerability | REPORT |
| Infrastructure misconfiguration | REPORT |
| ECR authentication failure | BLOCK |
| ECR publishing failure | BLOCK |

Infrastructure findings remain report-only pending
production hardening and explicit risk acceptance.

## DevSecOps Pipeline Workflow

1. Retrieve source code from GitHub.
2. Install application dependencies.
3. Execute application contract tests.
4. Validate CloudFormation template structure.
5. Scan repository for secrets.
6. Assess infrastructure misconfigurations.
7. Authenticate to Amazon ECR.
8. Build all selected container images.
9. Execute mandatory container security gates.
10. Publish images only after all selected images pass.
11. Generate deployment artifacts after successful publishing.
12. Request manual release approval.
13. Execute ECS blue/green deployment.

A successful AWS pipeline release was documented on December 17, 2026.
See the [deployment evidence](evidence/README.md). The screenshots show
successful CodeBuild and deployment stages, but do not independently
document individual security-gate log output.

## Security Automation Components

| File | Responsibility |
|---|---|
| security-scan.sh | Repository, infrastructure and container security scanning |
| build-images.sh | Build, scan, publish and generate deployment artifacts |
| buildspec.yml | CodeBuild execution and failure handling |
| test_contracts.py | Application contract validation |
| validate_structure.py | CloudFormation structural validation |

## Security Gate Validation

| Test | Method | Result |
|---|---|---|
| Security script syntax | Static validation | PASS |
| Scoring API image gate | Actual Trivy scan | PASS |
| Questions API image gate | Actual Trivy scan | PASS |
| Frontend image gate | Actual Trivy scan | PASS |
| Repository secret assessment | Actual Trivy scan | Completed |
| Infrastructure assessment | Actual Trivy scan | Completed |
| Scanner execution failure | Missing image test | PASS |
| Fixable HIGH vulnerability blocking | Actual vulnerable base image scan | PASS |
| Isolated secret detection | Synthetic credential | PASS |
| Integrated secret blocking | Synthetic credential | PASS |
| CRITICAL vulnerability failure propagation | Mock | PASS |
| Build and publishing sequence | Mock | PASS |
| Security failure blocks all image pushes | Mock | PASS |
| Publishing failure blocks deployment artifacts | Mock | PASS |

Mock-based tests validate orchestration and failure
propagation, not actual AWS publishing or vulnerability
detection.

## Regression Validation Results

| Validation | Result |
|---|---|
| Python dependency consistency | PASS |
| Application contract tests | 3 of 3 PASS |
| CloudFormation structural validation | 3 of 3 PASS |
| Blue/green target group and production rule validation | PASS |
| Shell script syntax validation | 9 of 9 PASS |
| Buildspec YAML validation | PASS |
| CodeBuild failure configuration validation | PASS |
| Container health endpoint tests | PASS |
| Non-root runtime verification | PASS |
| Final repository secret scan | No findings reported |
| Final infrastructure assessment | No new findings reported |

## Residual Infrastructure Risks

The following findings remain open. Their proposed
acceptance applies only to a restricted demonstration
environment, not a production deployment.

| Finding | Severity | Residual Risk and Mitigation |
|---|---|---|
| AWS-0013 | HIGH | Default CloudFront certificate limits minimum TLS policy configuration. Use a custom domain and ACM certificate for stronger policy control. |
| AWS-0053 | HIGH | Internet-facing ALB. CloudFront mode restricts ingress using the managed prefix list and secret origin header. |
| AWS-0054 | CRITICAL | CloudFront-to-ALB traffic uses HTTP. Viewer HTTPS does not provide end-to-end encryption. |
| AWS-0104 | CRITICAL | ECS tasks permit outbound HTTPS to any IPv4 destination to support AWS service connectivity without NAT. |
| AWS-0132 | HIGH | Artifact bucket uses SSE-S3 rather than customer-managed KMS encryption. |

## Production Hardening Recommendations

- Configure HTTPS between CloudFront and the ALB.
- Configure a custom domain and modern TLS policy.
- Evaluate private ALB and ECS networking.
- Use VPC endpoints and restrict outbound connectivity.
- Implement customer-managed KMS encryption where required.
- Enable and tune AWS WAF blocking rules.
- Enforce infrastructure security policies with reviewed exceptions.
- Regularly rebuild images and review dependency updates.
- Pin and verify transitive application dependencies.
- Review unresolved vulnerabilities for exploitability.
- Review IAM permissions and least-privilege policies.
- Perform deployed-environment security testing.
- Establish continuous vulnerability monitoring.

## Security Limitations

This project demonstrates a cost-optimized AWS DevSecOps
architecture and is not certified as production-ready.

Security scanning does not replace penetration testing,
IAM access reviews, runtime monitoring, or compliance
assessment.

Secret scanning is not exhaustive. Earlier synthetic
text-file fixtures were not detected, although subsequent
AWS credentials-format fixtures were detected and blocked.

Dependency license detection was not completed during
the repository scan.

Containerized scanning requires access to the Docker
daemon, which introduces elevated build-environment trust.

ECR publishing is not transactional. A publishing failure
can leave previously pushed images in ECR, although new
deployment artifacts are not generated.

Operating system updates during builds improve patch
freshness but do not guarantee fully reproducible images.

Infrastructure findings remain report-only, including
two CRITICAL findings. Residual risks require explicit
acceptance before deployment.

The AWS demo was deployed successfully and later decommissioned.
The [deployment evidence](evidence/README.md) documents the pipeline release,
ECR images, ECS services, DynamoDB tables, and routing configuration.
The [sanitized verification record](evidence/blue-green-verification-sanitized.json)
documents a successful task revision and target-group cutover for all three services.
Individual security-gate logs and DynamoDB integration traces are not included.
