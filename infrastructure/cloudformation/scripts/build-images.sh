#!/usr/bin/env bash
set -euo pipefail

: "${QUESTIONS_URI:?}" "${SCORING_URI:?}" "${FRONTEND_URI:?}"

tag="${1:?Supply a unique immutable image tag}"
shift

if [[ "$#" -eq 0 ]]; then
  set -- questions scoring frontend
fi

services=("$@")
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Validate all selected services before starting.
for service in "${services[@]}"; do
  case "$service" in
    questions|scoring|frontend) ;;
    *)
      echo "Unknown service: $service" >&2
      exit 1
      ;;
  esac
done

# Remove stale deployment artifacts for selected services.
for service in "${services[@]}"; do
  rm -f -- "$service-images.json"
done

echo "========== PHASE 1: BUILD IMAGES =========="

for service in "${services[@]}"; do
  variable="${service^^}_URI"
  uri="${!variable}"

  echo "Building $service: $uri:$tag"

  (
    context="$(mktemp -d)"
    trap 'rm -rf -- "$context"' EXIT

    if [[ "$service" == frontend ]]; then
      mkdir -p "$context/frontend"

      cp frontend/{index.html,app.js,style.css,quiz-logic.js} \
        "$context/frontend/"

      cp infrastructure/cloudformation/frontend.Dockerfile \
        "$context/Dockerfile"

      cd "$context"

      docker build --no-cache \
        --platform linux/amd64 \
        -t "$uri:$tag" .
    else
      mkdir -p "$context/$service-api"

      cp "$service-api/"{app.py,requirements.txt} \
        "$context/$service-api/"

      if [[ "$service" == questions ]]; then
        cp questions-api/catalog.json \
          "$context/questions-api/"
      fi

      cp Dockerfile "$context/"

      cd "$context"

      docker build --no-cache \
        --platform linux/amd64 \
        --build-arg "SERVICE=$service-api" \
        -t "$uri:$tag" .
    fi
  )
done

echo "========== PHASE 2: SECURITY GATES =========="

for service in "${services[@]}"; do
  variable="${service^^}_URI"
  uri="${!variable}"

  bash "$script_dir/security-scan.sh" image "$uri:$tag"
done

echo "All selected images passed mandatory security gates."

echo "========== PHASE 3: PUSH TO ECR =========="

for service in "${services[@]}"; do
  variable="${service^^}_URI"
  uri="${!variable}"

  docker push "$uri:$tag"
done

echo "========== PHASE 4: DEPLOYMENT ARTIFACTS =========="

for service in "${services[@]}"; do
  variable="${service^^}_URI"
  uri="${!variable}"

  printf '[{"name":"%s","imageUri":"%s:%s"}]\n' \
    "$service" "$uri" "$tag" > "$service-images.json"
done

echo "All selected images built, scanned and published successfully."
