# Development and CI toolchain.
#
# The Flutter version is pinned deliberately: "latest" in a base image means the
# build is not reproducible and a toolchain upgrade arrives as a mystery failure
# on someone else's branch. Bumping it is a reviewed commit, and Renovate opens
# that pull request automatically.
FROM ghcr.io/cirruslabs/flutter:3.47.0

# Non-root, matching the common host uid so files written into the bind mount do
# not come back owned by root.
ARG UID=1000
ARG GID=1000

ENV PUB_CACHE=/home/flutter/.pub-cache \
    PATH="/home/flutter/.pub-cache/bin:${PATH}" \
    CI=true

WORKDIR /workspace

# lcov is needed to merge the per-package coverage traces before the threshold
# gate runs; the base image does not ship it.
USER root
RUN apt-get update \
    && apt-get install --no-install-recommends -y lcov \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -f -g "${GID}" flutter 2>/dev/null || true \
    && id -u flutter >/dev/null 2>&1 || useradd -m -u "${UID}" -g "${GID}" flutter \
    && mkdir -p /workspace "${PUB_CACHE}" \
    && chown -R "${UID}:${GID}" /workspace "${PUB_CACHE}" /sdks/flutter

USER flutter

# Melos is the script runner for the workspace; installing it here keeps the
# first `make verify` on a clean checkout from paying for it.
RUN dart pub global activate melos 7.1.0

CMD ["bash"]
