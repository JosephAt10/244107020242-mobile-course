class HttpsEndpointPolicy {
  const HttpsEndpointPolicy._();

  static bool allows(Uri uri, Set<String> allowedHosts) =>
      uri.scheme == 'https' &&
      uri.userInfo.isEmpty &&
      uri.port == 443 &&
      allowedHosts.contains(uri.host.toLowerCase());
}
