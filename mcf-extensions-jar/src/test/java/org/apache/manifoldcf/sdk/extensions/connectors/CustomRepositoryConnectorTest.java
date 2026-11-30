/*
 * Licensed to the Apache Software Foundation (ASF) under one or more
 * contributor license agreements.  See the NOTICE file distributed with
 * this work for additional information regarding copyright ownership.
 * The ASF licenses this file to You under the Apache License, Version 2.0
 * (the "License"); you may not use this file except in compliance with
 * the License.  You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
package org.apache.manifoldcf.sdk.extensions.connectors;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import org.apache.manifoldcf.agents.interfaces.RepositoryDocument;
import org.apache.manifoldcf.core.interfaces.ConfigParams;
import org.apache.manifoldcf.core.interfaces.Specification;
import org.apache.manifoldcf.core.interfaces.SpecificationNode;
import org.apache.manifoldcf.crawler.interfaces.IExistingVersions;
import org.apache.manifoldcf.crawler.interfaces.IProcessActivity;
import org.apache.manifoldcf.crawler.interfaces.ISeedingActivity;
import org.junit.jupiter.api.Test;

class CustomRepositoryConnectorTest {

  @Test
  void checkValidatesEndpointUrl() throws Exception {
    final CustomRepositoryConnector connector = new CustomRepositoryConnector();
    final ConfigParams params = new ConfigParams();
    connector.connect(params);
    assertEquals("Endpoint URL is required", connector.check());

    params.setParameter(CustomRepositoryConnector.PARAM_ENDPOINT_URL, "ftp://invalid.example");
    connector.connect(params);
    assertTrue(connector.check().contains("http or https"));

    params.setParameter(CustomRepositoryConnector.PARAM_ENDPOINT_URL, "https://example.org/api");
    connector.connect(params);
    assertEquals("Connection working", connector.check());
    connector.disconnect();
  }

  @Test
  void activitiesAndSeedingUseConfiguredQuery() throws Exception {
    final CustomRepositoryConnector connector = new CustomRepositoryConnector();
    assertArrayEquals(new String[] {CustomRepositoryConnector.ACTIVITY_FETCH}, connector.getActivitiesList());

    final ISeedingActivity seedingActivity = mock(ISeedingActivity.class);
    final Specification spec = new Specification();
    final SpecificationNode node = new SpecificationNode(CustomRepositoryConnector.SPEC_NODE_SEED_QUERY);
    node.setAttribute(CustomRepositoryConnector.SPEC_ATTR_VALUE, "invoices");
    spec.addChild(0, node);

    final String version = connector.addSeedDocuments(seedingActivity, spec, "", 12345L, 0);
    assertEquals("12345", version);
    verify(seedingActivity).addSeedDocument("sample-invoices");
  }

  @Test
  void processDocumentsIngestsSampleDocument() throws Exception {
    final CustomRepositoryConnector connector = new CustomRepositoryConnector();
    final ConfigParams params = new ConfigParams();
    params.setParameter(CustomRepositoryConnector.PARAM_ENDPOINT_URL, "https://example.org/api");
    connector.connect(params);

    final IProcessActivity activity = mock(IProcessActivity.class);
    final IExistingVersions versions = mock(IExistingVersions.class);
    when(activity.checkDocumentNeedsReindexing("sample-doc-1", "1.0")).thenReturn(true);

    connector.processDocuments(
        new String[] {"sample-doc-1"}, versions, new Specification(), activity, 0, true);

    verify(activity).ingestDocumentWithException(
        eq("sample-doc-1"), eq("1.0"), eq("https://example.org/api/documents/sample-doc-1"), any(RepositoryDocument.class));
    verify(activity).recordActivity(
        anyLong(), eq(CustomRepositoryConnector.ACTIVITY_FETCH), anyLong(), eq("sample-doc-1"), eq("OK"), eq(null), eq(null));
    connector.disconnect();
  }
}
