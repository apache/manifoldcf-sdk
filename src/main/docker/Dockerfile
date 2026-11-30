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

FROM maven:3.9-eclipse-temurin-25

ARG MCF_VERSION=2.31
ARG MCF_SOURCE_DIR=/usr/src/manifoldcf

ARG ANT_VERSION=1.10.15
ARG ANT_HOME=/opt/ant
ARG MCF_DIST_URL=https://dlcdn.apache.org/manifoldcf

RUN set -ex; \
    apt-get update; \
    apt-get install -y --no-install-recommends wget ca-certificates; \
    rm -rf /var/lib/apt/lists/*; \
    wget -q "https://archive.apache.org/dist/ant/binaries/apache-ant-${ANT_VERSION}-bin.tar.gz"; \
    wget -q "https://archive.apache.org/dist/ant/binaries/apache-ant-${ANT_VERSION}-bin.tar.gz.sha512"; \
    echo "$(cat apache-ant-${ANT_VERSION}-bin.tar.gz.sha512)  apache-ant-${ANT_VERSION}-bin.tar.gz" | sha512sum -c -; \
    tar -zxf "apache-ant-${ANT_VERSION}-bin.tar.gz" -C /opt/; \
    ln -s "/opt/apache-ant-${ANT_VERSION}" "${ANT_HOME}"; \
    rm -f "apache-ant-${ANT_VERSION}-bin.tar.gz" "apache-ant-${ANT_VERSION}-bin.tar.gz.sha512"; \
    update-alternatives --install "/usr/bin/ant" "ant" "${ANT_HOME}/bin/ant" 1; \
    update-alternatives --set "ant" "${ANT_HOME}/bin/ant"

RUN set -ex; \
    wget -q "${MCF_DIST_URL}/apache-manifoldcf-${MCF_VERSION}/apache-manifoldcf-${MCF_VERSION}-src.tar.gz"; \
    tar -xzf "apache-manifoldcf-${MCF_VERSION}-src.tar.gz"; \
    mv "apache-manifoldcf-${MCF_VERSION}" "${MCF_SOURCE_DIR}"; \
    rm -f "apache-manifoldcf-${MCF_VERSION}-src.tar.gz"

WORKDIR ${MCF_SOURCE_DIR}
