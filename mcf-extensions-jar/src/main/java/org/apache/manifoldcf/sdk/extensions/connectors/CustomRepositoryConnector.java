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

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.apache.manifoldcf.agents.interfaces.RepositoryDocument;
import org.apache.manifoldcf.agents.interfaces.ServiceInterruption;
import org.apache.manifoldcf.core.interfaces.ConfigParams;
import org.apache.manifoldcf.core.interfaces.IHTTPOutput;
import org.apache.manifoldcf.core.interfaces.IPostParameters;
import org.apache.manifoldcf.core.interfaces.IThreadContext;
import org.apache.manifoldcf.core.interfaces.ManifoldCFException;
import org.apache.manifoldcf.core.interfaces.Specification;
import org.apache.manifoldcf.core.interfaces.SpecificationNode;
import org.apache.manifoldcf.crawler.connectors.BaseRepositoryConnector;
import org.apache.manifoldcf.crawler.interfaces.IExistingVersions;
import org.apache.manifoldcf.crawler.interfaces.IProcessActivity;
import org.apache.manifoldcf.crawler.interfaces.ISeedingActivity;

/**
 * Reference Repository Connector provided by the Apache ManifoldCF SDK.
 *
 * <p>Demonstrates connection lifecycle, configuration &amp; job specification UI tabs using
 * Velocity templates and i18n bundles, seeding, and document ingestion.
 */
public class CustomRepositoryConnector extends BaseRepositoryConnector {

  public static final String ACTIVITY_FETCH = "fetch";

  public static final String PARAM_ENDPOINT_URL = "endpointUrl";
  public static final String PARAM_API_TOKEN = "apiToken";
  public static final String SPEC_NODE_SEED_QUERY = "seedQuery";
  public static final String SPEC_ATTR_VALUE = "value";

  private static final String EDIT_CONFIG_HEADER = "editConfiguration.js";
  private static final String EDIT_CONFIG_SERVER = "editConfiguration_Server.html";
  private static final String VIEW_CONFIG = "viewConfiguration.html";
  private static final String EDIT_SPEC_HEADER = "editSpecification.js";
  private static final String EDIT_SPEC_QUERY = "editSpecification_Query.html";
  private static final String VIEW_SPEC = "viewSpecification.html";

  protected String endpointUrl = null;
  protected String apiToken = null;

  @Override
  public String[] getActivitiesList() {
    return new String[] {ACTIVITY_FETCH};
  }

  @Override
  public int getMaxDocumentRequest() {
    return 10;
  }

  @Override
  public void connect(final ConfigParams configParams) {
    super.connect(configParams);
    this.endpointUrl = configParams.getParameter(PARAM_ENDPOINT_URL);
    this.apiToken = configParams.getObfuscatedParameter(PARAM_API_TOKEN);
  }

  @Override
  public void disconnect() throws ManifoldCFException {
    this.endpointUrl = null;
    this.apiToken = null;
    super.disconnect();
  }

  @Override
  public String check() throws ManifoldCFException {
    if (endpointUrl == null || endpointUrl.isBlank()) {
      return "Endpoint URL is required";
    }
    try {
      final URI uri = URI.create(endpointUrl.trim());
      final String scheme = uri.getScheme();
      if (scheme == null || (!"http".equalsIgnoreCase(scheme) && !"https".equalsIgnoreCase(scheme))) {
        return "Endpoint URL must use http or https scheme";
      }
      if (uri.getHost() == null || uri.getHost().isBlank()) {
        return "Endpoint URL must include a valid host";
      }
    } catch (IllegalArgumentException e) {
      return "Invalid Endpoint URL: " + e.getMessage();
    }
    return super.check();
  }

  @Override
  public String addSeedDocuments(
      final ISeedingActivity activities,
      final Specification spec,
      final String lastSeedVersion,
      final long seedTime,
      final int jobMode)
      throws ManifoldCFException, ServiceInterruption {
    final String query = extractSeedQuery(spec);
    final String seedId = (query == null || query.isBlank()) ? "sample-doc-1" : "sample-" + query.trim();
    activities.addSeedDocument(seedId);
    return Long.toString(seedTime);
  }

  @Override
  public void processDocuments(
      final String[] documentIdentifiers,
      final IExistingVersions statuses,
      final Specification spec,
      final IProcessActivity activities,
      final int jobMode,
      final boolean usesDefaultAuthority)
      throws ManifoldCFException, ServiceInterruption {
    for (final String docId : documentIdentifiers) {
      final String versionString = "1.0";
      if (!activities.checkDocumentNeedsReindexing(docId, versionString)) {
        continue;
      }

      final long startTime = System.currentTimeMillis();
      final String content = "Sample document '" + docId + "' from " + (endpointUrl != null ? endpointUrl : "SDK");
      final byte[] bytes = content.getBytes(StandardCharsets.UTF_8);

      final RepositoryDocument rd = new RepositoryDocument();
      rd.setFileName(docId + ".txt");
      rd.setMimeType("text/plain; charset=UTF-8");
      rd.addField("source_endpoint", endpointUrl != null ? endpointUrl : "");
      try (ByteArrayInputStream is = new ByteArrayInputStream(bytes)) {
        rd.setBinary(is, bytes.length);
        final String docUri = (endpointUrl != null ? endpointUrl.replaceAll("/+$", "") : "https://example.org")
            + "/documents/" + docId;
        activities.ingestDocumentWithException(docId, versionString, docUri, rd);
        activities.recordActivity(
            startTime, ACTIVITY_FETCH, (long) bytes.length, docId, "OK", null, null);
      } catch (IOException e) {
        throw new ManifoldCFException("Failed to read sample document stream", e);
      }
    }
  }

  @Override
  public void outputConfigurationHeader(
      final IThreadContext threadContext,
      final IHTTPOutput out,
      final Locale locale,
      final ConfigParams parameters,
      final List<String> tabsArray)
      throws ManifoldCFException, IOException {
    tabsArray.add(Messages.getString(locale, "CustomRepositoryConnector.ServerTabName"));
    Messages.outputResourceWithVelocity(out, locale, EDIT_CONFIG_HEADER, buildConfigMap(parameters));
  }

  @Override
  public void outputConfigurationBody(
      final IThreadContext threadContext,
      final IHTTPOutput out,
      final Locale locale,
      final ConfigParams parameters,
      final String tabName)
      throws ManifoldCFException, IOException {
    final Map<String, Object> context = buildConfigMap(parameters);
    context.put("TabName", tabName);
    Messages.outputResourceWithVelocity(out, locale, EDIT_CONFIG_SERVER, context);
  }

  @Override
  public String processConfigurationPost(
      final IThreadContext threadContext,
      final IPostParameters variableContext,
      final Locale locale,
      final ConfigParams parameters)
      throws ManifoldCFException {
    final String url = variableContext.getParameter(PARAM_ENDPOINT_URL);
    if (url != null) {
      parameters.setParameter(PARAM_ENDPOINT_URL, url.trim());
    }
    final String token = variableContext.getParameter(PARAM_API_TOKEN);
    if (token != null) {
      parameters.setObfuscatedParameter(PARAM_API_TOKEN, variableContext.mapKeyToPassword(token));
    }
    return null;
  }

  @Override
  public void viewConfiguration(
      final IThreadContext threadContext,
      final IHTTPOutput out,
      final Locale locale,
      final ConfigParams parameters)
      throws ManifoldCFException, IOException {
    Messages.outputResourceWithVelocity(out, locale, VIEW_CONFIG, buildConfigMap(parameters));
  }

  @Override
  public void outputSpecificationHeader(
      final IHTTPOutput out,
      final Locale locale,
      final Specification os,
      final int connectionSequenceNumber,
      final List<String> tabsArray)
      throws ManifoldCFException, IOException {
    tabsArray.add(Messages.getString(locale, "CustomRepositoryConnector.QueryTabName"));
    final Map<String, Object> context = buildSpecMap(os, connectionSequenceNumber);
    Messages.outputResourceWithVelocity(out, locale, EDIT_SPEC_HEADER, context);
  }

  @Override
  public void outputSpecificationBody(
      final IHTTPOutput out,
      final Locale locale,
      final Specification os,
      final int connectionSequenceNumber,
      final int actualSequenceNumber,
      final String tabName)
      throws ManifoldCFException, IOException {
    final Map<String, Object> context = buildSpecMap(os, connectionSequenceNumber);
    context.put("TabName", tabName);
    context.put("SelectedNum", Integer.toString(actualSequenceNumber));
    Messages.outputResourceWithVelocity(out, locale, EDIT_SPEC_QUERY, context);
  }

  @Override
  public String processSpecificationPost(
      final IPostParameters variableContext,
      final Locale locale,
      final Specification os,
      final int connectionSequenceNumber)
      throws ManifoldCFException {
    final String seqPrefix = "s" + connectionSequenceNumber + "_";
    final String seedQuery = variableContext.getParameter(seqPrefix + SPEC_NODE_SEED_QUERY);
    if (seedQuery != null) {
      int i = 0;
      while (i < os.getChildCount()) {
        if (SPEC_NODE_SEED_QUERY.equals(os.getChild(i).getType())) {
          os.removeChild(i);
        } else {
          i++;
        }
      }
      final SpecificationNode node = new SpecificationNode(SPEC_NODE_SEED_QUERY);
      node.setAttribute(SPEC_ATTR_VALUE, seedQuery.trim());
      os.addChild(os.getChildCount(), node);
    }
    return null;
  }

  @Override
  public void viewSpecification(
      final IHTTPOutput out,
      final Locale locale,
      final Specification os,
      final int connectionSequenceNumber)
      throws ManifoldCFException, IOException {
    Messages.outputResourceWithVelocity(out, locale, VIEW_SPEC, buildSpecMap(os, connectionSequenceNumber));
  }

  private static Map<String, Object> buildConfigMap(final ConfigParams parameters) {
    final Map<String, Object> map = new HashMap<>();
    final String url = parameters.getParameter(PARAM_ENDPOINT_URL);
    final String token = parameters.getObfuscatedParameter(PARAM_API_TOKEN);
    map.put("ENDPOINT_URL", url != null ? url : "https://example.org/api");
    map.put("API_TOKEN", token != null ? token : "");
    return map;
  }

  private static Map<String, Object> buildSpecMap(final Specification os, final int connectionSequenceNumber) {
    final Map<String, Object> map = new HashMap<>();
    final String query = extractSeedQuery(os);
    map.put("SEQNUM", Integer.toString(connectionSequenceNumber));
    map.put("SEED_QUERY", query != null ? query : "");
    return map;
  }

  private static String extractSeedQuery(final Specification os) {
    if (os == null) {
      return null;
    }
    for (int i = 0; i < os.getChildCount(); i++) {
      final SpecificationNode node = os.getChild(i);
      if (SPEC_NODE_SEED_QUERY.equals(node.getType())) {
        return node.getAttributeValue(SPEC_ATTR_VALUE);
      }
    }
    return null;
  }
}
