import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../model.dart';
import '../storage/database.dart';

/// A customer review, as a store reports it.
@immutable
class ReviewRecord {
  const ReviewRecord({
    required this.appId,
    required this.channel,
    required this.id,
    required this.day,
    required this.rating,
    this.title,
    this.body,
    this.author,
    this.country,
    this.language,
    this.version,
    this.reply,
  });

  final String appId;
  final Channel channel;

  /// The store's id.
  final String id;
  final String day;

  /// 1 to 5 stars.
  final int rating;
  final String? title;
  final String? body;
  final String? author;
  final String? country;
  final String? language;
  final String? version;
  final String? reply;
}

extension ReviewQueries on KestrelDatabase {
  /// Saves [records], replacing reviews already saved.
  Future<void> saveReviews(Iterable<ReviewRecord> records) => batch((b) {
    for (final r in records) {
      b.insert(
        reviews,
        ReviewsCompanion.insert(
          appId: r.appId,
          channel: r.channel,
          reviewId: r.id,
          day: r.day,
          rating: r.rating,
          title: Value(r.title),
          body: Value(r.body),
          author: Value(r.author),
          country: Value(r.country),
          language: Value(r.language),
          version: Value(r.version),
          reply: Value(r.reply),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
  });

  /// Every review of an app, newest first.
  Future<List<ReviewRow>> reviewsOf(String appId) =>
      (select(reviews)
            ..where((r) => r.appId.equals(appId))
            ..orderBy([(r) => OrderingTerm.desc(r.day), (r) => OrderingTerm.asc(r.reviewId)]))
          .get();
}
