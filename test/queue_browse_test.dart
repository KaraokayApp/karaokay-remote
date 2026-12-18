import 'package:flutter_test/flutter_test.dart';
import 'package:remote/core/utils/duration_formatter.dart';
import 'package:remote/core/utils/search_keyword_service.dart';

void main() {
  test('SearchKeywordService generates query tokens', () {
    final tokens = SearchKeywordService.tokensForQuery('Bohemian Rhapsody');
    expect(tokens, contains('bohemian'));
    expect(tokens, contains('rhapsody'));
    expect(tokens, contains('bohe'));
  });

  test('DurationFormatter parses ISO 8601 durations', () {
    expect(DurationFormatter.parseIso8601('PT3M30S'), 210);
    expect(DurationFormatter.formatSeconds(210), '3:30');
    expect(DurationFormatter.formatIso('PT1H2M3S'), '1:02:03');
  });
}
