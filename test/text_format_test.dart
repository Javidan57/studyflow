import 'package:flutter_test/flutter_test.dart';
import 'package:studyflow/utils/text_format.dart';

void main() {
  test('count uses singular and plural words', () {
    expect(TextFormat.count(1, 'task'), '1 task');
    expect(TextFormat.count(0, 'task'), '0 tasks');
    expect(TextFormat.count(3, 'task'), '3 tasks');
  });
}
