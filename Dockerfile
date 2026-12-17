FROM public.ecr.aws/docker/library/python:3.12-slim@sha256:5b5fe805d367f8f5a359ded6ab2652b7f9a206453ee6ee789c0045ba6ec15016

ARG SERVICE
WORKDIR /app

# Apply available operating system security updates
RUN apt-get update && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

COPY ${SERVICE}/requirements.txt ./requirements.txt
RUN python -m pip install --no-cache-dir -r requirements.txt gunicorn==27.0.1

COPY ${SERVICE}/ ./

RUN useradd --system --uid 10001 --create-home --home-dir /home/app app
USER 10001

EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
