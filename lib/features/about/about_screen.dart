import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/content/content_repository.dart';
import '../../core/localization/arabic_diacritics.dart';
import '../../core/models/content_models.dart';
import '../../l10n/app_localizations.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({
    this.contentCatalog,
    this.onEnableReviewerAccess,
    super.key,
  });

  final ContentCatalog? contentCatalog;
  final Future<bool> Function()? onEnableReviewerAccess;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();
  DateTime? _firstVersionTapAt;
  int _versionTapCount = 0;
  late final Future<ContentCatalog> _catalog = widget.contentCatalog == null
      ? _loadCatalog()
      : Future.value(widget.contentCatalog);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: FutureBuilder<ContentCatalog>(
        future: _catalog,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.contentLoadError));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final catalog = snapshot.data!;
          final sources = <String, ContentSource>{};
          final reviewers = <String>{};
          for (final lesson in catalog.lessons) {
            for (final source in lesson.sources) {
              sources[source.id] = source;
            }
            final reviewer = lesson.review.reviewer;
            if (lesson.review.status == ReviewStatus.approved &&
                reviewer != null) {
              reviewers.add(reviewer);
            }
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _AboutSection(
                title: l10n.aboutAppVersionTitle,
                child: FutureBuilder<PackageInfo>(
                  future: _packageInfo,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(l10n.aboutAppVersionError);
                    }
                    if (!snapshot.hasData) {
                      return const LinearProgressIndicator();
                    }
                    final info = snapshot.data!;
                    final version = Text(
                      l10n.aboutAppVersion(info.version),
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.start,
                    );
                    if (defaultTargetPlatform != TargetPlatform.android ||
                        widget.onEnableReviewerAccess == null) {
                      return version;
                    }
                    return InkWell(
                      onTap: _handleVersionTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: version,
                      ),
                    );
                  },
                ),
              ),
              _AboutSection(
                title: l10n.aboutPurposeTitle,
                child: Text(l10n.aboutPurposeBody),
              ),
              _AboutSection(
                title: l10n.aboutCompanyTitle,
                child: Text(l10n.aboutCompanyBody),
              ),
              _AboutSection(
                title: l10n.aboutResourcesTitle,
                child: Column(
                  children: [
                    for (final source in sources.values)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.menu_book_outlined),
                        title: ArabicDiacriticsText(
                          '${l10n.aboutResourceTitleLabel}: '
                          '${source.title.forLanguage(languageCode)}',
                        ),
                        subtitle: ArabicDiacriticsText(
                          '${l10n.aboutResourceAuthorLabel}: '
                          '${source.author.forLanguage(languageCode)}\n'
                          '${l10n.aboutResourceCitationLabel}: '
                          '${source.citation.forLanguage(languageCode)}',
                        ),
                      ),
                  ],
                ),
              ),
              _AboutSection(
                title: l10n.aboutReviewersTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.school_outlined),
                      title: Text(l10n.aboutReviewerName),
                      subtitle: Text(l10n.aboutReviewerCredentials),
                    ),
                    for (final reviewer in reviewers)
                      if (reviewer != l10n.aboutReviewerName)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.verified_outlined),
                          title: Text(reviewer),
                        ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static Future<ContentCatalog> _loadCatalog() async {
    return const ContentRepository().load();
  }

  void _handleVersionTap() {
    final now = DateTime.now();
    if (_firstVersionTapAt == null ||
        now.difference(_firstVersionTapAt!) > const Duration(seconds: 5)) {
      _firstVersionTapAt = now;
      _versionTapCount = 0;
    }
    _versionTapCount++;
    if (_versionTapCount < 7) return;
    _firstVersionTapAt = null;
    _versionTapCount = 0;
    unawaited(_enableReviewerAccess());
  }

  Future<void> _enableReviewerAccess() async {
    final enabled = await widget.onEnableReviewerAccess?.call() ?? false;
    if (!mounted || !enabled) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).androidReviewerAccessEnabled,
        ),
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
