import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../config/config.dart';
import '../model.dart';
import '../storage/database.dart';

/// What a language model needs to draft a reply to a review: [instructions]
/// say who is writing and how, [prompt] is the review.
@immutable
class ReplyPrompt {
  const ReplyPrompt({required this.instructions, required this.prompt});

  final String instructions;
  final String prompt;
}

/// The rules the stores set for developer replies.
abstract final class ReviewReplies {
  /// Google Play rejects replies longer than about 350 characters.
  static const googlePlayLimit = 350;

  /// App Store Connect takes up to 5,970 characters.
  static const appStoreLimit = 5970;

  static int limitFor(Channel channel) => channel == Channel.googlePlay ? googlePlayLimit : appStoreLimit;

  /// Whether the store takes a reply to [review]. Google Play reviews with
  /// only stars have no review id in the reports, so they cannot be
  /// answered.
  static bool canReply(ReviewRow review) => switch (review.channel) {
    Channel.appStore => true,
    Channel.googlePlay => !review.reviewId.contains('|'),
    Channel.google => false,
  };

  /// The prompt for drafting a reply to [review] of [app], as its developer.
  static ReplyPrompt draftPrompt(AppConfig app, ReviewRow review) {
    final limit = limitFor(review.channel);
    final about = app.about;
    final instructions = [
      'You are the developer of the app "${app.name}" and you answer customer reviews on '
          '${review.channel.label}.',
      if (about != null && about.isNotEmpty) 'About the app: $about',
      if (app.model == BusinessModel.paid) 'It is a paid app.',
      'Write the reply the developer will post under the review, in the language the review is written in. '
          'Thank the reviewer and answer what they actually said.',
      'Never promise anything. Do not say the developer is working on, planning, looking into or improving '
          'anything, and do not mention updates, fixes or future versions: the developer has not committed to '
          'them. When the reviewer criticizes something, acknowledge it plainly and, if the description above '
          'allows, suggest something they can do in the app today. Never invent facts about the app that are '
          'not given here, and do not explain why the app is the way it is.',
      'Plain text, no markdown, no emojis, no placeholders and no signature. Two or three sentences, '
          'well under $limit characters. Output only the reply.',
    ].join('\n\n');
    final title = review.title ?? '';
    final body = review.body ?? '';
    final prompt = [
      'Rating: ${review.rating} of 5 stars',
      if (review.language case final l?) 'Language: $l',
      if (review.country case final c?) 'Country: ${c.toUpperCase()}',
      if (title.isNotEmpty) 'Title: $title',
      body.isEmpty ? 'The reviewer left only the rating, without text.' : 'Review: $body',
    ].join('\n');
    return ReplyPrompt(instructions: instructions, prompt: prompt);
  }
}

extension ReviewReplyQueries on KestrelDatabase {
  /// Records [reply] as the developer's answer to [review].
  Future<void> saveReviewReply(ReviewRow review, String reply) =>
      (update(reviews)..where(
            (r) =>
                r.appId.equals(review.appId) &
                r.channel.equalsValue(review.channel) &
                r.reviewId.equals(review.reviewId),
          ))
          .write(ReviewsCompanion(reply: Value(reply)));
}
