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

# Usage: ./sign-release-artifacts.sh <GPG_KEY_OR_EMAIL> <MANIFOLDCF_SDK_VERSION>
# Example: ./sign-release-artifacts.sh dev@manifoldcf.apache.org 1.1.0

set -euo pipefail

GPG_LOCAL_USER="${1:-}"
MCF_SDK_VERSION="${2:-}"

if [ -z "$GPG_LOCAL_USER" ] || [ -z "$MCF_SDK_VERSION" ]; then
  echo "Usage: $0 <GPG_KEY_OR_EMAIL> <MANIFOLDCF_SDK_VERSION>" >&2
  exit 1
fi

for archive in \
  "target/apache-manifoldcf-sdk-${MCF_SDK_VERSION}-src.tar.gz" \
  "target/apache-manifoldcf-sdk-${MCF_SDK_VERSION}-src.zip"; do
  if [ ! -f "$archive" ]; then
    echo "Error: release archive not found: ${archive}" >&2
    exit 1
  fi
  gpg --local-user "$GPG_LOCAL_USER" --armor --output "${archive}.asc" --detach-sig "$archive"
  gpg --print-md SHA512 "$archive" > "${archive}.sha512"
done

echo "Signed artifacts (.asc and .sha512) generated for Apache ManifoldCF SDK ${MCF_SDK_VERSION}."
