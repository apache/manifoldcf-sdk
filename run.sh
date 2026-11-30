#!/usr/bin/env bash
# Licensed to the Apache Software Foundation (ASF) under one or more
# contributor license agreements.  See the NOTICE file distributed with
# this work for additional information regarding copyright ownership.
# The ASF licenses this file to You under the Apache License, Version 2.0
# (the "License"); you may not use this file except in compliance with
# the License.  You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

set -euo pipefail

COMMAND="${1:-}"
MCF_VERSION="${2:-}"
MCF_DIST="${3:-}"
MCF_DIST_URL="${4:-}"

if [ -x "./mvnw" ]; then
  MVN_EXEC="./mvnw"
elif [ -n "${M2_HOME:-}" ] && [ -x "${M2_HOME}/bin/mvn" ]; then
  MVN_EXEC="${M2_HOME}/bin/mvn"
else
  MVN_EXEC="mvn"
fi

init_local() {
  local version="$1"
  local local_path="$2"

  echo "Starting Apache ManifoldCF SDK local initialization for version ${version} from ${local_path}"
  "$MVN_EXEC" versions:set-property -Dproperty=manifoldcf.version -DnewVersion="${version}" -DgenerateBackupPoms=false

  docker volume create --name mcf-maven-repo >/dev/null
  docker volume create --name mcf-app-volume >/dev/null

  mkdir -p target
  rm -rf target/mcf-local
  ln -s "${local_path}" target/mcf-local

  docker build src/main/docker-local -t mcf-sdk-init

  docker run -d --rm --name mcf-sdk-init-container \
    -v mcf-maven-repo:/root/.m2 \
    -v mcf-app-volume:/usr/src/manifoldcf \
    mcf-sdk-init sleep infinity
  docker cp target/mcf-local/. mcf-sdk-init-container:/usr/src/manifoldcf
  docker stop mcf-sdk-init-container

  docker run --rm --name mcf-sdk-init-container \
    -v mcf-maven-repo:/root/.m2 \
    -v mcf-app-volume:/usr/src/manifoldcf \
    mcf-sdk-init /bin/bash -c "set -euo pipefail; \
      ant make-core-deps make-deps image; \
      mvn -B -T 1C clean install -DskipTests -DskipITs"

  docker run -d --rm --name mcf-sdk-init-container \
    -v mcf-maven-repo:/root/.m2 \
    -v mcf-app-volume:/usr/src/manifoldcf \
    mcf-sdk-init sleep infinity
  mkdir -p target/mcf-maven-repo target/mcf-dist
  docker cp mcf-sdk-init-container:/root/.m2/repository target/mcf-maven-repo/
  if docker exec mcf-sdk-init-container test -f "/usr/src/manifoldcf/apache-manifoldcf-${version}-bin.tar.gz"; then
    docker cp "mcf-sdk-init-container:/usr/src/manifoldcf/apache-manifoldcf-${version}-bin.tar.gz" target/mcf-dist/
    tar -xzf "target/mcf-dist/apache-manifoldcf-${version}-bin.tar.gz" -C target/mcf-dist
    rm -f "target/mcf-dist/apache-manifoldcf-${version}-bin.tar.gz"
  fi
  docker stop mcf-sdk-init-container
}

init_remote() {
  local version="$1"
  local dist_url="$2"

  echo "Starting Apache ManifoldCF SDK initialization for version ${version} (${dist_url})"
  "$MVN_EXEC" versions:set-property -Dproperty=manifoldcf.version -DnewVersion="${version}" -DgenerateBackupPoms=false

  docker volume create --name mcf-maven-repo >/dev/null
  docker volume create --name mcf-app-volume >/dev/null

  docker build \
    --build-arg "MCF_VERSION=${version}" \
    --build-arg "MCF_DIST_URL=${dist_url}" \
    src/main/docker -t mcf-sdk-init

  docker run --rm --name mcf-sdk-init-container \
    -v mcf-maven-repo:/root/.m2 \
    -v mcf-app-volume:/usr/src/manifoldcf \
    mcf-sdk-init /bin/bash -c "set -euo pipefail; \
      ant make-core-deps make-deps build; \
      mvn -B -T 1C clean install -DskipTests -DskipITs"

  docker run -d --rm --name mcf-sdk-init-container \
    -v mcf-maven-repo:/root/.m2 \
    -v mcf-app-volume:/usr/src/manifoldcf \
    mcf-sdk-init sleep infinity
  mkdir -p target/mcf-maven-repo
  docker cp mcf-sdk-init-container:/root/.m2/repository target/mcf-maven-repo/
  docker stop mcf-sdk-init-container
}

build_start() {
  "$MVN_EXEC" clean install docker:build docker:start -DskipTests -DskipITs
}

build_start_springboot() {
  "$MVN_EXEC" clean install docker:build docker:start -DskipTests -DskipITs -Pspring-boot
}

build_start_local() {
  mkdir -p target/mcf-dist
  if [ -d target/mcf-local/dist ]; then
    cp -R target/mcf-local/dist/. target/mcf-dist/
  fi
  "$MVN_EXEC" clean install docker:build docker:start -DskipTests -DskipITs -Plocal
}

build() {
  "$MVN_EXEC" clean install -DskipTests -DskipITs
}

build_local() {
  "$MVN_EXEC" clean install -DskipTests -DskipITs -Plocal
}

build_test() {
  "$MVN_EXEC" clean verify
}

build_test_local() {
  "$MVN_EXEC" clean verify -Plocal
}

unittests() {
  "$MVN_EXEC" clean test
}

integrationtests() {
  "$MVN_EXEC" clean verify
}

integrationtests_local() {
  "$MVN_EXEC" clean verify -Plocal
}

start() {
  "$MVN_EXEC" docker:start
}

start_springboot() {
  "$MVN_EXEC" docker:start -Pspring-boot
}

start_local() {
  "$MVN_EXEC" docker:start -Plocal
}

stop() {
  "$MVN_EXEC" docker:stop
}

stop_springboot() {
  "$MVN_EXEC" docker:stop -Pspring-boot
}

stop_local() {
  "$MVN_EXEC" docker:stop -Plocal
}

test_mcf() {
  docker run --rm -v mcf-maven-repo:/root/.m2 -v mcf-app-volume:/usr/src/manifoldcf mcf-sdk-init ant test
}

clean() {
  if docker image inspect mcf-sdk-init >/dev/null 2>&1; then
    docker run --rm -v mcf-maven-repo:/root/.m2 -v mcf-app-volume:/usr/src/manifoldcf mcf-sdk-init ant clean
  fi
  "$MVN_EXEC" clean
}

purge() {
  docker volume rm mcf-maven-repo || true
  docker volume rm mcf-app-volume || true
  docker image rm mcf-sdk-init || true
}

case "$COMMAND" in
  init)
    if [ -z "$MCF_VERSION" ]; then
      echo "Usage: $0 init <version> <ga|rc|local> [local_path]" >&2
      echo "Examples: $0 init 2.31 ga | $0 init 2.32-RC0 rc | $0 init 2.32-SNAPSHOT local /path/to/manifoldcf" >&2
      exit 1
    fi
    if [ -z "$MCF_DIST" ]; then
      echo "Error: release type is required (ga, rc, or local)." >&2
      exit 1
    fi

    if [ "$MCF_DIST" = "ga" ]; then
      MCF_DIST_URL="https://dlcdn.apache.org/manifoldcf"
      init_remote "$MCF_VERSION" "$MCF_DIST_URL"
    elif [ "$MCF_DIST" = "rc" ]; then
      MCF_DIST_URL="https://dist.apache.org/repos/dist/dev/manifoldcf"
      init_remote "$MCF_VERSION" "$MCF_DIST_URL"
    elif [ "$MCF_DIST" = "local" ]; then
      if [ -z "$MCF_DIST_URL" ] || [ ! -d "$MCF_DIST_URL" ]; then
        echo "Error: local source path is required and must exist." >&2
        exit 1
      fi
      init_local "$MCF_VERSION" "$MCF_DIST_URL"
    else
      echo "Error: unsupported release type '${MCF_DIST}'. Expected ga, rc, or local." >&2
      exit 1
    fi
    ;;
  build) build ;;
  build_local) build_local ;;
  build_test) build_test ;;
  build_test_local) build_test_local ;;
  build_start) build_start ;;
  build_start_springboot) build_start_springboot ;;
  build_start_local) build_start_local ;;
  start) start ;;
  start_springboot) start_springboot ;;
  start_local) start_local ;;
  stop) stop ;;
  stop_springboot) stop_springboot ;;
  stop_local) stop_local ;;
  unittests) unittests ;;
  integrationtests) integrationtests ;;
  integrationtests_local) integrationtests_local ;;
  test) test_mcf ;;
  clean) clean ;;
  purge) purge ;;
  *)
    echo "Usage: $0 {init|build|build_local|build_test|build_test_local|build_start|build_start_springboot|build_start_local|start|start_springboot|start_local|stop|stop_springboot|stop_local|unittests|integrationtests|integrationtests_local|test|clean|purge}" >&2
    exit 1
    ;;
esac
