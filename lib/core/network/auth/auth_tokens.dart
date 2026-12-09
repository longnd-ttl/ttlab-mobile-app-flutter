import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_tokens.freezed.dart';
part 'auth_tokens.g.dart';

@freezed
abstract class AuthTokens with _$AuthTokens {
  const AuthTokens._();

  const factory AuthTokens({
    required String accessToken,
    required DateTime accessTokenExpiresAt,
    required String refreshToken,
  }) = _AuthTokens;

  factory AuthTokens.fromJson(Map<String, dynamic> json) =>
      _$AuthTokensFromJson(json);

  /// Reads the `data` of a login or refresh-token response, where each token
  /// is `{token, expiresIn, expiredAt}`.
  ///
  /// The expiry is computed from `expiresIn` against [now] because the
  /// device clock may differ from the server's; `expiredAt` is only a
  /// fallback. When the response carries no refresh token, the server keeps
  /// the old one valid, so [currentRefreshToken] is kept.
  factory AuthTokens.fromServer(
    Map<String, dynamic> data, {
    required DateTime now,
    String? currentRefreshToken,
  }) {
    final access = data['accessToken'] as Map<String, dynamic>;
    final refresh = data['refreshToken'];
    final expiresIn = access['expiresIn'] as int? ?? 0;
    final refreshToken = refresh is Map<String, dynamic>
        ? refresh['token'] as String?
        : null;
    return AuthTokens(
      accessToken: access['token'] as String,
      accessTokenExpiresAt: expiresIn > 0
          ? now.add(Duration(seconds: expiresIn))
          : DateTime.parse(access['expiredAt'] as String),
      refreshToken: refreshToken ?? currentRefreshToken!,
    );
  }

  /// Refreshing 30 s early keeps a request from leaving with a token that
  /// expires while it is in flight.
  bool expiresSoon(DateTime now) =>
      !now.add(const Duration(seconds: 30)).isBefore(accessTokenExpiresAt);
}
