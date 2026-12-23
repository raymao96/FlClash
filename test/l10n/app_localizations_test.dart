import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('load resolves accessors for every supported locale', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final appLocalizations = loadAppLocalizations(locale);

      expect(currentAppLocalizations.localeName, appLocalizations.localeName);
      expect(appLocalizations.dashboard, isNotEmpty);
      expect(appLocalizations.proxies, isNotEmpty);
      expect(appLocalizations.settings, isNotEmpty);
      expect(appLocalizations.secondsCount(30), contains('30'));
      expect(appLocalizations.geoUpdated('geoip'), contains('geoip'));
    }
  });

  test('delegate recognizes only supported locales', () {
    expect(AppLocalizations.delegate.isSupported(const Locale('en')), isTrue);
    expect(AppLocalizations.delegate.isSupported(const Locale('de')), isFalse);
    expect(
      AppLocalizations.delegate.shouldReload(AppLocalizations.delegate),
      isFalse,
    );
  });

  group('resolveAppLocale', () {
    test('maps Hans script to Simplified Chinese even for TW region', () {
      expect(
        resolveAppLocale(null, const [
          Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hans',
            countryCode: 'CN',
          ),
        ]),
        const Locale('zh'),
      );
      expect(
        resolveAppLocale(null, const [
          Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hans',
            countryCode: 'TW',
          ),
        ]),
        const Locale('zh'),
      );
    });

    test('maps only TW Traditional Chinese to zh_TW', () {
      expect(
        resolveAppLocale(null, const [
          Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
            countryCode: 'TW',
          ),
        ]),
        const Locale('zh', 'TW'),
      );
      expect(
        resolveAppLocale(null, const [Locale('zh', 'TW')]),
        const Locale('zh', 'TW'),
      );
      expect(
        resolveAppLocale(null, const [
          Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
            countryCode: 'HK',
          ),
        ]),
        const Locale('zh'),
      );
      expect(
        resolveAppLocale(null, const [Locale('zh', 'CN')]),
        const Locale('zh'),
      );
      expect(
        resolveAppLocale(null, const [Locale('zh', 'SG')]),
        const Locale('zh'),
      );
      expect(
        resolveAppLocale(null, const [Locale('zh', 'MO')]),
        const Locale('zh'),
      );
    });

    test('resolves non-Chinese locales and falls back to en', () {
      expect(
        resolveAppLocale(null, const [Locale('en', 'US')]),
        const Locale('en'),
      );
      expect(
        resolveAppLocale(null, const [Locale('de', 'DE'), Locale('ja', 'JP')]),
        const Locale('ja'),
      );
      expect(
        resolveAppLocale(null, const [Locale('de', 'DE')]),
        const Locale('en'),
      );
      expect(resolveAppLocale(null, const []), const Locale('en'));
    });

    test('savedLocale overrides system locales', () {
      expect(
        resolveAppLocale(const Locale('zh', 'TW'), const [
          Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hans',
            countryCode: 'CN',
          ),
        ]),
        const Locale('zh', 'TW'),
      );
      expect(
        resolveAppLocale(const Locale('en'), const [Locale('zh', 'TW')]),
        const Locale('en'),
      );
      expect(
        resolveAppLocale(const Locale('zh'), const [Locale('zh', 'TW')]),
        const Locale('zh'),
      );
    });

    test('loadAppLocalizations normalizes zh-Hans-TW to zh', () {
      final loaded = loadAppLocalizations(
        const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hans',
          countryCode: 'TW',
        ),
      );
      expect(loaded.localeName, 'zh');
      expect(currentAppLocalizations.localeName, 'zh');
    });
  });
}
