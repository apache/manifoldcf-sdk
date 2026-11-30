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

if [ "${MCF_DEBUG:-false}" = "true" ]; then
  JDWP_OPT="-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005"
  if ! grep -q "agentlib:jdwp" ./start-options.env.unix; then
    printf '%s\n%s\n' "$JDWP_OPT" "$(cat ./start-options.env.unix)" > ./start-options.env.unix.tmp
    mv ./start-options.env.unix.tmp ./start-options.env.unix
  fi
fi

exec ./start.sh "$@"
