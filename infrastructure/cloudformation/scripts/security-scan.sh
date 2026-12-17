#!/usr/bin/env bash
set -euo pipefail

TRIVY_IMAGE="public.ecr.aws/aquasecurity/trivy@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36"

export MSYS_NO_PATHCONV=1

run_trivy() {
  docker run --rm \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -v portfolio-trivy-cache:/root/.cache/trivy \
    "$TRIVY_IMAGE" "$@"
}

case "${1:-}" in

  image)
    image="${2:?Supply a Docker image tag}"

    echo "=== Vulnerability report: $image ==="

    run_trivy image \
      --image-src docker \
      --scanners vuln \
      --severity HIGH,CRITICAL \
      --exit-code 0 \
      "$image"

    echo "=== Blocking all CRITICAL vulnerabilities ==="

    run_trivy image \
      --image-src docker \
      --scanners vuln \
      --severity CRITICAL \
      --exit-code 1 \
      "$image"

    echo "=== Blocking fixable HIGH vulnerabilities ==="

    run_trivy image \
      --image-src docker \
      --scanners vuln \
      --severity HIGH \
      --ignore-unfixed \
      --exit-code 1 \
      "$image"

    echo "Security gate passed: $image"
    ;;

  source)
    if [[ "${OSTYPE:-}" == msys* ]]; then
      repo="$(pwd -W)"
    else
      repo="$(pwd)"
    fi

    echo "=== Repository secret scanning ==="

    docker run --rm \
      -v "$repo:/repo:ro" \
      -v portfolio-trivy-cache:/root/.cache/trivy \
      "$TRIVY_IMAGE" \
      fs \
      --scanners secret \
      --skip-dirs /repo/.git \
      --skip-dirs /repo/.venv \
      --exit-code 1 \
      /repo

    echo "=== Infrastructure security assessment ==="

    docker run --rm \
      -v "$repo:/repo:ro" \
      -v portfolio-trivy-cache:/root/.cache/trivy \
      "$TRIVY_IMAGE" \
      config \
      --severity HIGH,CRITICAL \
      --exit-code 0 \
      /repo/infrastructure/cloudformation

    echo "Source security assessment completed"
    ;;

  *)
    echo "Usage: $0 source | image <image-tag>" >&2
    exit 1
    ;;
esac
