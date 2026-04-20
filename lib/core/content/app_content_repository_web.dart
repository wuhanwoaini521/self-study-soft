import 'app_content_repository.dart';

AppContentRepository createAppContentRepository({String? rootPath}) {
  throw UnsupportedError(
    'Reading Markdown content from local paths is not supported on web.',
  );
}
