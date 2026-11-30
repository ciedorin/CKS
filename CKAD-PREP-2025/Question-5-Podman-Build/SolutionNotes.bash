# Question 5 - Build and save an image with Podman - Solution

# Step 1 - build the image (-t sets name:tag, the last argument is the context)
cd /root/app-source
podman build -t my-app:1.0 .
# or without cd:
#   podman build -t my-app:1.0 /root/app-source

podman images | grep my-app
# localhost/my-app   1.0   ...

# Step 2 - save it as a tarball
podman save -o /root/my-app.tar my-app:1.0
# (same as: podman save my-app:1.0 > /root/my-app.tar)

# Verify
ls -lh /root/my-app.tar
tar -tf /root/my-app.tar | head

# Optional: prove the tarball can be loaded back
#   podman rmi my-app:1.0 && podman load -i /root/my-app.tar
