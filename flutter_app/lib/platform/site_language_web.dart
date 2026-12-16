import 'package:web/web.dart' as web;

/// The surrounding page follows the same language as the active game save.
void setSiteLanguage(String language) {
  web.document.documentElement?.setAttribute(
    'lang',
    language == 'en' ? 'en' : 'zh-CN',
  );
}
