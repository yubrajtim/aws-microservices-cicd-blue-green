FROM public.ecr.aws/nginx/nginx-unprivileged:stable-alpine@sha256:4d4a6da0f8f556d28219a23cf9560936a6c340575989adb5446e56847bf74829
COPY frontend/ /usr/share/nginx/html/
USER root
RUN apk upgrade --no-cache
RUN sed -i 's|http://127.0.0.1:8083/api/quiz-data|/api/quiz-data|g; s|http://127.0.0.1:8082/api/score|/api/score|g' /usr/share/nginx/html/app.js \
 && sed -i 's|^http {|http {\n    server_tokens off;|' /etc/nginx/nginx.conf
USER 101
EXPOSE 8080
