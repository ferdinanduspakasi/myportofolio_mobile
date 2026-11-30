import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;

const _localApiBaseUrl = kIsWeb
    ? 'http://localhost:8000'
    : 'http://10.0.2.2:8000';
const _deployedApiBaseUrl =
    'https://ferdinandus-pakasi-myportofolio.pws.cs.ui.ac.id';

/// Base URL of the Django REST Framework backend.
///
/// Release builds default to PWS. Debug builds use the local backend unless
/// overridden with `--dart-define=API_BASE_URL=...`.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: kReleaseMode ? _deployedApiBaseUrl : _localApiBaseUrl,
);
