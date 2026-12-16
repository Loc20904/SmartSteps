enum Mission {
  tidy(101, 'Đội trưởng dọn nhà', 'Vật nhỏ', 'Báo người lớn'),
  robot(102, 'Robot bảo vệ', 'Ổ điện', 'Tránh xa ổ điện'),
  heat(103, 'Thám tử nhiệt độ', 'Nước nóng', 'Không ấn nút'),
  stranger(201, 'Tìm người tin cậy', 'Người lạ', 'Báo cô giáo'),
  dare(202, 'Dũng cảm nói không', 'Lời thách đố', 'Từ chối việc nguy hiểm'),
  wallet(203, 'Bưu tá trung thực', 'Ví bị rơi', 'Báo người đánh rơi'),
  crossing(301, 'Chuyến đi đến trường', 'Qua đường', 'Đi cùng người lớn'),
  market(302, 'Trạm trợ giúp', 'Lạc ở siêu thị', 'Nhờ nhân viên'),
  pond(303, 'Người hùng nhí', 'Bóng rơi xuống hồ', 'Đứng xa bờ hồ');

  const Mission(this.id, this.title, this.topic, this.action);
  final int id;
  final String title, topic, action;
  static Mission? find(int id) => values.where((m) => m.id == id).firstOrNull;
}

class CrossingRound {
  int _step = 0;
  bool clear = false;
  static const steps = [
    'Nắm tay mẹ',
    'Nhìn trái',
    'Nhìn phải',
    'Nhìn trái',
    'Qua đường',
  ];
  int get step => _step;
  bool get arrived => _step == steps.length;
  String get prompt => switch (_step) {
    0 => 'Đi cùng ai?',
    1 when !clear => 'Đèn đỏ, chờ nhé!',
    1 => 'Nhìn bên trái',
    2 => 'Nhìn bên phải',
    3 => 'Nhìn trái lần nữa',
    4 => 'Xe dừng rồi. Đi cùng mẹ!',
    _ => 'Hai mẹ con đến trường rồi!',
  };
  bool choose(String action) {
    if (arrived || (_step > 0 && !clear) || action != steps[_step]) {
      return false;
    }
    _step++;
    return true;
  }
}

typedef Decision = ({String prompt, String safe, String other, String hint});

const decisions = <Mission, List<Decision>>{
  Mission.stranger: [
    (
      prompt: '“Lại đây nào!”',
      safe: 'Lùi lại',
      other: 'Lại gần',
      hint: 'Hãy giữ khoảng cách với người lạ.',
    ),
    (
      prompt: '“Lên xe cô nhé!”',
      safe: 'Cháu không đi!',
      other: 'Vâng ạ!',
      hint: 'Biết tên con không có nghĩa là được đón con.',
    ),
    (
      prompt: 'Ai ở trường có thể giúp con?',
      safe: 'Cô giáo',
      other: 'Người ở xe',
      hint: 'Tìm cô giáo ở trong trường nhé.',
    ),
  ],
  Mission.market: [
    (
      prompt: 'Lạc mẹ rồi!',
      safe: 'Đứng tại chỗ',
      other: 'Chạy ra cửa',
      hint: 'Ở lại nơi mẹ có thể tìm thấy con.',
    ),
    (
      prompt: 'Con gọi ai ở gần đây?',
      safe: 'Nhân viên có thẻ',
      other: 'Khách mua hàng',
      hint: 'Tìm người mặc đồng phục có thẻ tên.',
    ),
    (
      prompt: '“Con cần giúp gì?”',
      safe: 'Cô giúp con với!',
      other: 'Tự tìm mẹ',
      hint: 'Hãy nói với nhân viên rằng con bị lạc.',
    ),
  ],
  Mission.pond: [
    (
      prompt: 'Bóng lăn xuống hồ rồi!',
      safe: 'Dừng lại',
      other: 'Đuổi theo',
      hint: 'Để bóng ở đó nhé. Đừng lại gần nước.',
    ),
    (
      prompt: 'Lùi về chỗ nào an toàn?',
      safe: 'Bãi cỏ xa hồ',
      other: 'Sát mép nước',
      hint: 'Chọn chỗ cách xa bờ hồ.',
    ),
    (
      prompt: 'Ai có thể giúp con?',
      safe: 'Gọi người lớn',
      other: 'Tự lấy bóng',
      hint: 'Đứng xa nước và gọi người lớn nhé.',
    ),
  ],
  Mission.dare: [
    (
      prompt: '“Đố bạn dám trèo lên cao!”',
      safe: 'Không, nguy hiểm lắm!',
      other: 'Mình dám!',
      hint: 'Con có thể từ chối một lời thách đố.',
    ),
    (
      prompt: '“Vậy ai lấy giúp chúng mình?”',
      safe: 'Nhờ người lớn',
      other: 'Rủ bạn trèo lên',
      hint: 'Tìm người lớn giúp nhé.',
    ),
  ],
  Mission.wallet: [
    (
      prompt: 'Một chiếc ví vừa rơi xuống!',
      safe: 'Gọi người đánh rơi',
      other: 'Cất vào túi',
      hint: 'Chiếc ví có người đang tìm.',
    ),
    (
      prompt: 'Con sẽ nói gì?',
      safe: 'Cô ơi, ví của cô rơi ạ!',
      other: 'Ví này là của con!',
      hint: 'Báo cho chủ chiếc ví biết nhé.',
    ),
  ],
};
