enum AppEnvironment {
  dev,
  stg,
  prod;

  /// Falls back to [prod] for a missing or unknown name, so a release build
  /// that forgot `--dart-define=APP_ENV` never ships the dev tools.
  static AppEnvironment fromName(String name) =>
      values.firstWhere((env) => env.name == name, orElse: () => prod);

  bool get hasLogViewer => this != prod;
}
