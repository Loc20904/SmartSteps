/// A view of the child's wardrobe. Ownership and coins stay in child_profile.
class MascotProfile {
  const MascotProfile({this.owned = const {}, this.equipped = ''});

  static const name = 'Miu';
  static const names = {
    'bow': 'Nơ hồng',
    'cap': 'Mũ xanh',
    'crown': 'Vương miện',
  };
  static const prices = {'bow': 20, 'cap': 40, 'crown': 60};
  final Set<String> owned;
  final String equipped;
  String get wearing =>
      owned.contains(equipped) && names.containsKey(equipped) ? equipped : '';
}
