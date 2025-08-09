# Stage 1: Falcon sensor
FROM alpine:latest AS falcon
COPY falcon-sensor.rpm /tmp/
# Install dependencies & unpack Falcon sensor
RUN apk add --no-cache rpm2cpio cpio && \
    rpm2cpio /tmp/falcon-sensor.rpm | cpio -idmv && \
    rm -rf /tmp/falcon-sensor.rpm

# Stage 2: Nginx with Falcon
FROM nginx:latest
COPY --from=falcon / /opt/CrowdStrike/rootfs/
COPY index.html /usr/share/nginx/html/index.html

# Falcon environment variables
ENV CS_CONTAINER=nginx-container
ENV CS_CLOUD_SERVICE=CLOUDRUN
ENV CS_APP_NAME=my-nginx-app

# Falcon entrypoint wraps nginx
CMD ["/opt/CrowdStrike/rootfs/bin/falcon-entrypoint", "nginx", "-g", "daemon off;"]

