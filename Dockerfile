# Development and CI toolchain.
#
# The Flutter version is pinned deliberately: "latest" in a base image means the
# build is not reproducible and a toolchain upgrade arrives as a mystery failure
# on someone else's branch. Bumping it is a reviewed commit, kept in step with
# FLUTTER_VERSION in .github/workflows/ci.yaml.
#
# The SDK comes from the official release archive rather than a community image,
# because community images lag behind the stable channel. The archive is checked
# against the SHA-256 Flutter publishes for it in
# https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json:
# bump FLUTTER_SHA256 with FLUTTER_VERSION. The base image is pinned by digest,
# so a re-pushed tag cannot change it unseen; Dependabot moves tag and digest
# together.
FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979

ARG FLUTTER_VERSION=3.50.3
ARG FLUTTER_SHA256=2e33e549e2dc61593bad95296ca55da2bae072c2d84e9c010d80a982037364ce
ARG MELOS_VERSION=8.11.0
ARG UID=1000
ARG GID=1000

ENV FLUTTER_HOME=/opt/flutter \
    PUB_CACHE=/home/flutter/.pub-cache \
    CI=true
ENV PATH="${FLUTTER_HOME}/bin:${PUB_CACHE}/bin:${PATH}"

# lcov merges the per-package coverage traces before the threshold gate runs.
RUN apt-get update \
    && apt-get install --no-install-recommends -y \
       ca-certificates curl git lcov unzip xz-utils \
    && rm -rf /var/lib/apt/lists/*

# /workspace/.dart_tool exists in the image so the named volume Compose mounts
# there starts out owned by the user, not by root.
RUN groupadd -g "${GID}" flutter \
    && useradd -m -u "${UID}" -g "${GID}" flutter \
    && mkdir -p /workspace/.dart_tool "${FLUTTER_HOME}" "${PUB_CACHE}" \
    && chown -R "${UID}:${GID}" /workspace "${FLUTTER_HOME}" /home/flutter

USER flutter
WORKDIR /workspace

RUN curl -fsSL -o /tmp/flutter.tar.xz \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
    && echo "${FLUTTER_SHA256}  /tmp/flutter.tar.xz" | sha256sum --check --strict \
    && tar -xJf /tmp/flutter.tar.xz -C /opt \
    && rm /tmp/flutter.tar.xz \
    && git config --global --add safe.directory "${FLUTTER_HOME}" \
    && flutter --disable-analytics \
    && flutter precache --no-android --no-ios --no-web \
    && dart pub global activate melos "${MELOS_VERSION}"

CMD ["bash"]
