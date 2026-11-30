# Question 5 - Build and save an image with Podman

# Context:
# On the node, the directory /root/app-source contains a valid Dockerfile.

# Task:
# 1. Build a container image with Podman named my-app:1.0, using
#    /root/app-source as the build context.
#
# 2. Save the image as a tarball to /root/my-app.tar

# Note: the exam environment usually provides Podman, but the docker commands
# are almost identical (build / images / save).

# Verify:
#   podman images | grep my-app
#   ls -l /root/my-app.tar

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# https://docs.podman.io/en/latest/markdown/podman-build.1.html
# https://docs.podman.io/en/latest/markdown/podman-save.1.html
