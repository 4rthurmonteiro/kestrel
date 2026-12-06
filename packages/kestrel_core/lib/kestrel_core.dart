/// Core library for Kestrel: data sources, metrics, storage and config.
///
/// All logic lives here. The CLI and the desktop app are thin layers on top.
/// See docs/ARCHITECTURE.md.
library;

export 'src/config/config.dart';
export 'src/config/config_parser.dart';
export 'src/config/config_template.dart';
export 'src/credentials/credential_requirements.dart';
export 'src/credentials/credential_store.dart';
export 'src/credentials/file_credential_store.dart';
export 'src/doctor/doctor.dart';
export 'src/http/fixtures.dart';
export 'src/http/http_cache.dart';
export 'src/http/kestrel_http_client.dart';
export 'src/http/system_http_client.dart';
export 'src/model.dart';
export 'src/paths.dart';
export 'src/storage/database.dart';
export 'src/version.dart';
