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

FROM eclipse-temurin:25-jre-resolute

LABEL maintainer="Apache ManifoldCF Developers <dev@manifoldcf.apache.org>"

ARG MCF_VERSION=${manifoldcf.version}
ARG MCF_USER=manifoldcf
ARG MCF_USER_ID=100001
ARG MCF_GROUP=manifoldcf
ARG MCF_GROUP_ID=100002
ARG APP_DIR=/usr/share/manifoldcf

ENV MCF_DEBUG=false

RUN set -ex; \
    apt-get update; \
    apt-get install -y --no-install-recommends wget ca-certificates iputils-ping dnsutils; \
    rm -rf /var/lib/apt/lists/*; \
    groupadd -r --gid "${MCF_GROUP_ID}" "${MCF_GROUP}"; \
    useradd -r --uid "${MCF_USER_ID}" --gid "${MCF_GROUP_ID}" "${MCF_USER}"; \
    wget -q "https://dlcdn.apache.org/manifoldcf/apache-manifoldcf-${MCF_VERSION}/apache-manifoldcf-${MCF_VERSION}-bin.tar.gz"; \
    tar -xzf "apache-manifoldcf-${MCF_VERSION}-bin.tar.gz"; \
    mv "apache-manifoldcf-${MCF_VERSION}" "${APP_DIR}"; \
    rm -f "apache-manifoldcf-${MCF_VERSION}-bin.tar.gz"; \
    chown -R "${MCF_USER_ID}:${MCF_GROUP_ID}" "${APP_DIR}"; \
    chmod +x "${APP_DIR}/example/start.sh"

COPY --chown=${MCF_USER_ID}:${MCF_GROUP_ID} connectors.xml ${APP_DIR}/
COPY --chown=${MCF_USER_ID}:${MCF_GROUP_ID} properties.xml ${APP_DIR}/example/
COPY --chown=${MCF_USER_ID}:${MCF_GROUP_ID} logging.xml ${APP_DIR}/example/
COPY --chown=${MCF_USER_ID}:${MCF_GROUP_ID} extensions/*.jar ${APP_DIR}/connector-lib/
COPY --chown=${MCF_USER_ID}:${MCF_GROUP_ID} entrypoint.sh ${APP_DIR}/example/entrypoint.sh
RUN chmod +x "${APP_DIR}/example/entrypoint.sh"

USER ${MCF_USER}
EXPOSE 8345 5005
WORKDIR ${APP_DIR}/example
CMD ["./entrypoint.sh"]
