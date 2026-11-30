#!/bin/bash
set -e

echo "Preparing Question 5: build and save an image with Podman"

if ! command -v podman >/dev/null 2>&1; then
  echo "Podman not found, installing it..."
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq podman >/dev/null
fi
podman --version

echo "Creating the build context /root/app-source..."
rm -rf /root/app-source /root/my-app.tar
mkdir -p /root/app-source

cat > /root/app-source/index.html <<'HTML'
<h1>my-app 1.0</h1>
HTML

# Fully qualified image name: podman does not need a short-name registry config
cat > /root/app-source/Dockerfile <<'DOCKERFILE'
FROM docker.io/library/busybox:1.36
WORKDIR /www
COPY index.html /www/index.html
EXPOSE 8080
CMD ["httpd", "-f", "-p", "8080", "-h", "/www"]
DOCKERFILE

podman rmi -f localhost/my-app:1.0 >/dev/null 2>&1 || true

echo ""
echo "[OK] Question 5 lab setup complete."
echo "   - Build context: /root/app-source (contains a Dockerfile)"
echo "   - Expected output: image my-app:1.0 and tarball /root/my-app.tar"
