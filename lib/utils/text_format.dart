class TextFormat {
  static String count(int number, String word) {
    return number == 1 ? '1 $word' : '$number ${word}s';
  }
}
