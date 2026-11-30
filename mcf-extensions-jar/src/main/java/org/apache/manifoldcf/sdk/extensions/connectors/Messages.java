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

import java.util.Locale;
import java.util.Map;
import org.apache.manifoldcf.core.interfaces.IHTTPOutput;
import org.apache.manifoldcf.core.interfaces.ManifoldCFException;

/**
 * Internationalization and Velocity template helper for {@link CustomRepositoryConnector}.
 */
public class Messages extends org.apache.manifoldcf.ui.i18n.Messages {

  public static final String DEFAULT_BUNDLE_NAME =
      "org.apache.manifoldcf.sdk.extensions.connectors.common";
  public static final String DEFAULT_PATH_NAME =
      "org.apache.manifoldcf.sdk.extensions.connectors";

  protected Messages() {
  }

  public static String getString(final Locale locale, final String messageKey) {
    return getString(DEFAULT_BUNDLE_NAME, locale, messageKey, null);
  }

  public static String getString(final Locale locale, final String messageKey, final Object[] args) {
    return getString(DEFAULT_BUNDLE_NAME, locale, messageKey, args);
  }

  public static String getString(
      final String bundleName, final Locale locale, final String messageKey, final Object[] args) {
    return getString(Messages.class, bundleName, locale, messageKey, args);
  }

  public static void outputResourceWithVelocity(
      final IHTTPOutput output,
      final Locale locale,
      final String resourceKey,
      final Map<String, Object> contextObjects)
      throws ManifoldCFException {
    outputResourceWithVelocity(
        output, Messages.class, DEFAULT_BUNDLE_NAME, DEFAULT_PATH_NAME, locale, resourceKey, contextObjects);
  }
}
