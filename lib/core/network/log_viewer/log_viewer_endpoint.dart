/// Accepts `IP:port` (`192.168.8.82:8080`), which becomes `http://IP:port`,
/// or a full http(s) URL. Returns null when the input is not a usable
/// endpoint.
Uri? parseLogViewerEndpoint(String input) {
  final text = input.trim();
  if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
  final uri = Uri.tryParse(text.contains('://') ? text : 'http://$text');
  if (uri == null) return null;
  final isHttp = uri.scheme == 'http' || uri.scheme == 'https';
  if (!isHttp || uri.host.isEmpty || uri.port > 65535) return null;
  return uri;
}
