import '../data/offline_situation_catalog.dart';
import 'situation.dart';

List<Flashcard> practiceCards(Set<int> completed) => [
  for (final lesson in offlineSituationDetails)
    if (completed.contains(lesson.situationId) && lesson.flashcard != null)
      lesson.flashcard!,
];

/// Practice stays in memory and never grants lesson credit.
class PracticeRound {
  PracticeRound(List<Flashcard> cards) : _cards = List.of(cards)..shuffle() {
    _prepare();
  }
  final List<Flashcard> _cards;
  int _index = 0;
  int get number => _index + 1;
  int get total => _cards.length;
  Flashcard get card => _cards[_index];
  bool get last => number == total;
  bool finished = false;
  bool? correct;
  late List<String> options;

  void _prepare() {
    correct = null;
    options = ['A', 'B']..shuffle();
  }

  void answer(String choice) {
    if (correct == null && !finished) correct = choice == card.correctAnswer;
  }

  void advance() {
    if (correct == null || finished) return;
    if (correct!) {
      if (last) {
        finished = true;
        return;
      }
      _index++;
    }
    _prepare();
  }
}
