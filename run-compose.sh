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

COMPOSE_FILE_PATH="${PWD}/target/docker-compose/docker-compose.yml"
MCF_PROFILE="${MCF_PROFILE:-docker-hub}"

if [ "${1:-}" = "--spring-boot" ]; then
  MCF_PROFILE="spring-boot"
  shift
fi

COMMAND="${1:-}"

if [ -x "./mvnw" ]; then
  MVN_EXEC="./mvnw"
elif [ -n "${M2_HOME:-}" ] && [ -x "${M2_HOME}/bin/mvn" ]; then
  MVN_EXEC="${M2_HOME}/bin/mvn"
else
  MVN_EXEC="mvn"
fi

MVN_PROFILE_ARGS=()
if [ "$MCF_PROFILE" = "spring-boot" ]; then
  MVN_PROFILE_ARGS=(-Pspring-boot)
elif [ "$MCF_PROFILE" = "local" ]; then
  MVN_PROFILE_ARGS=(-Plocal)
fi

build() {
  echo "Building with Maven (profile=${MCF_PROFILE}, skipping tests)..."
  "$MVN_EXEC" clean install -DskipTests -DskipITs ${MVN_PROFILE_ARGS[@]+"${MVN_PROFILE_ARGS[@]}"}
}

build_mcf() {
  if [ -f "$COMPOSE_FILE_PATH" ]; then
    docker compose -f "$COMPOSE_FILE_PATH" kill mcf-current-project || true
    docker compose -f "$COMPOSE_FILE_PATH" rm -f mcf-current-project || true
  fi
  "$MVN_EXEC" clean install -pl mcf-extensions-jar,mcf-docker-overlay ${MVN_PROFILE_ARGS[@]+"${MVN_PROFILE_ARGS[@]}"}
}

tail_logs() {
  docker compose -f "$COMPOSE_FILE_PATH" logs -f
}

unittests() {
  "$MVN_EXEC" clean test ${MVN_PROFILE_ARGS[@]+"${MVN_PROFILE_ARGS[@]}"}
}

integrationtests() {
  "$MVN_EXEC" clean verify ${MVN_PROFILE_ARGS[@]+"${MVN_PROFILE_ARGS[@]}"}
}

start() {
  docker volume create mcf-postgres-volume >/dev/null
  docker compose -f "$COMPOSE_FILE_PATH" up --build -d --remove-orphans
}

down() {
  if [ -f "$COMPOSE_FILE_PATH" ]; then
    docker compose -f "$COMPOSE_FILE_PATH" down
  fi
}

purge() {
  docker volume rm mcf-postgres-volume || true
}

case "$COMMAND" in
  build_start)
    down
    build
    start
    tail_logs
    ;;
  start)
    start
    tail_logs
    ;;
  stop)
    down
    ;;
  reload_mcf)
    build_mcf
    start
    tail_logs
    ;;
  unittests)
    unittests
    ;;
  integrationtests)
    integrationtests
    ;;
  tail)
    tail_logs
    ;;
  purge)
    down
    purge
    ;;
  *)
    echo "Usage: $0 [--spring-boot] {build_start|start|reload_mcf|stop|unittests|integrationtests|tail|purge}" >&2
    exit 1
    ;;
esac
