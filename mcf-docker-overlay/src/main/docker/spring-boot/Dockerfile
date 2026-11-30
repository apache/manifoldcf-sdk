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

FROM apache/manifoldcf:${manifoldcf.version}-spring-boot

LABEL maintainer="Apache ManifoldCF Developers <dev@manifoldcf.apache.org>"

ARG MCF_USER=manifoldcf
ARG MCF_GROUP=manifoldcf
ARG APP_DIR=/usr/share/manifoldcf

ENV MCF_DEBUG=false

USER root
COPY --chown=${MCF_USER}:${MCF_GROUP} connectors.xml ${APP_DIR}/
COPY --chown=${MCF_USER}:${MCF_GROUP} properties.xml ${APP_DIR}/example-spring-boot/
COPY --chown=${MCF_USER}:${MCF_GROUP} logging.xml ${APP_DIR}/example-spring-boot/
COPY --chown=${MCF_USER}:${MCF_GROUP} application.properties ${APP_DIR}/example-spring-boot/
COPY --chown=${MCF_USER}:${MCF_GROUP} extensions/*.jar ${APP_DIR}/connector-lib/
COPY --chown=${MCF_USER}:${MCF_GROUP} entrypoint.sh ${APP_DIR}/example-spring-boot/entrypoint.sh
RUN chmod +x ${APP_DIR}/example-spring-boot/entrypoint.sh

USER ${MCF_USER}
EXPOSE 8345 5005
WORKDIR ${APP_DIR}/example-spring-boot
CMD ["./entrypoint.sh"]
