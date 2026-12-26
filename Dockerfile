FROM nginx:1.30-alpine
RUN apk --no-cache upgrade busybox busybox-binsh ssl_client
COPY nginx.conf /etc/nginx/nginx.conf
COPY app/index.html /usr/share/nginx/html/index.html
USER nginx
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --retries=3 CMD wget -qO- http://127.0.0.1:8080/health || exit 1
ENTRYPOINT ["nginx", "-g", "daemon off;"]
