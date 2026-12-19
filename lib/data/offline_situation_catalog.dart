import '../models/situation.dart';

const _personalSafetyIsland = 'Đảo An Toàn';
const _socialSafetyIsland = 'Đảo Tình Bạn';
const _environmentSafetyIsland = 'Đảo Trường Học';

const offlineIslandSummaries = [
  IslandSummary(
    islandId: 1,
    name: _personalSafetyIsland,
    description:
        'Bé học cách nhận biết nguy hiểm gần cơ thể và đồ dùng quen thuộc.',
    imageUrl: 'assets/images/Island_Icon.webp',
    orderIndex: 1,
    status: 'Published',
    situationCount: 3,
  ),
  IslandSummary(
    islandId: 2,
    name: _socialSafetyIsland,
    description:
        'Bé luyện cách xử lý khi gặp người lạ, bạn bè và các tình huống xã hội.',
    imageUrl: 'assets/images/Island_Icon.webp',
    orderIndex: 2,
    status: 'Published',
    situationCount: 3,
  ),
  IslandSummary(
    islandId: 3,
    name: _environmentSafetyIsland,
    description: 'Bé học giữ an toàn khi đi lại, ở nơi công cộng và gần nước.',
    imageUrl: 'assets/images/Island_Icon.webp',
    orderIndex: 3,
    status: 'Published',
    situationCount: 3,
  ),
];

final offlineSituationDetails = <SituationDetail>[
  _lesson(
    situationId: 101,
    lessonType: LessonType.interactiveVideo,
    islandId: 1,
    islandName: _personalSafetyIsland,
    title: 'Bài 1: Vật tròn lấp lánh',
    intro:
        'Bé học cách nhận biết vật nhỏ lạ, không bỏ vào miệng và đưa cho người lớn.',
    scenario:
        'Bé đang chơi xếp hình thì một viên bi đồ chơi hình tròn lấp lánh văng ra khỏi mô hình.',
    question: 'Con nên làm gì khi nhặt được vật tròn nhỏ lấp lánh trên sàn?',
    optionA: 'Bỏ vào miệng để nếm thử xem sao.',
    optionB: 'Mang đến đưa cho bố mẹ và nói con nhặt được cái này.',
    wrongStory:
        'Đồ vật nhỏ không phải đồ ăn, bỏ vào miệng sẽ gây hóc, nghẹt thở và làm đau bụng.',
    correctStory:
        'Bé đưa vật nhỏ cho mẹ để mẹ cất vào tủ cao. Reward: Bé không bỏ vật lạ vào miệng! +1 Safety Star.',
    correctFeedback:
        'Bé ngoan lắm! Gặp đồ vật nhỏ lạ rơi trên sàn, hãy đưa ngay cho người lớn nhé.',
    wrongFeedback:
        'Đồ vật nhỏ có thể làm con bị hóc. Con hãy đưa cho người lớn nhé.',
    skillName: 'An toàn dị vật',
    skillDescription:
        'Nhận biết đồ vật nguy hiểm có nguy cơ gây hóc/nuốt phải; biết phân biệt đồ ăn được và không ăn được.',
    practicePrompt:
        'Nếu con nhặt được một viên bi hoặc vật nhỏ lạ trên sàn, con nên làm gì?',
    riskAlert:
        'Trẻ nhỏ khám phá thế giới bằng cách ngậm đồ vật. Hãy giữ các loại pin nút, nam châm hoặc những dị vật xa tầm tay bé.',
    introMedia: 'assets/videos/Safety_smallitems_intro.mp4',
    wrongMedia: 'assets/videos/Safety_smallitems_wrong.mp4',
    correctMedia: 'assets/videos/Safety_smallitems_correct.mp4',
    questionVoice: 'assets/voices/Safety_smallitems/question.mp3',
    optionAVoice: 'assets/voices/Safety_smallitems/choice-put-mouth.mp3',
    optionBVoice: 'assets/voices/Safety_smallitems/choice-ask-adult.mp3',
    optionAImage: 'assets/images/flashCard/Safety_smallitems/wrong.webp',
    optionBImage: 'assets/images/flashCard/Safety_smallitems/Correct.webp',
  ),
  _lesson(
    situationId: 102,
    lessonType: LessonType.interactiveVideo,
    islandId: 1,
    islandName: _personalSafetyIsland,
    title: 'Bài 2: Bàn tay kỳ diệu và các cái lỗ',
    intro: 'Bé học không chạm tay hoặc nhét vật lạ vào ổ cắm điện.',
    scenario:
        'Bé đang cầm một thanh đồ chơi bằng sắt nhỏ và nhìn thấy hai lỗ của ổ cắm điện trên tường.',
    question: 'Đây là ổ điện. Con sẽ làm gì?',
    optionA: 'Hay mình thử thanh này?',
    optionB: 'Tránh xa ổ điện và gọi người lớn nhé!',
    wrongStory:
        'Chọc đồ kim loại vào ổ điện có thể bị điện giật rất đau và rất nguy hiểm.',
    correctStory:
        'Bé quay lưng lại với ổ điện và tiếp tục chơi ở nơi an toàn. Reward: Bé biết tránh xa ổ điện! +1 Safety Star.',
    correctFeedback:
        'Hoan hô bé! Ổ điện không phải là đồ chơi, tránh xa ổ điện là an toàn nhất.',
    wrongFeedback:
        'Không bao giờ được dùng tay hoặc đồ vật chọc vào ổ điện con nhé.',
    skillName: 'An toàn điện',
    skillDescription:
        'Nhận biết mối nguy hiểm từ dòng điện; không tự ý chạm hoặc nhét vật lạ vào ổ cắm.',
    practicePrompt:
        'Con có được tự ý dùng tay hoặc đồ vật chọc vào ổ cắm điện không?',
    riskAlert:
        'Trẻ rất thích khám phá các cấu trúc dạng lỗ. Hãy sử dụng nắp đậy ổ điện an toàn cho toàn bộ ổ cắm tầm thấp.',
    introMedia: 'assets/videos/outlet-intro.mp4',
    wrongMedia: 'assets/videos/outlet-wrong.mp4',
    correctMedia: 'assets/videos/outlet-correct.mp4',
    questionVoice: 'assets/voices/outlet/question.mp3',
    optionAVoice: 'assets/voices/outlet/a.mp3',
    optionBVoice: 'assets/voices/outlet/b.mp3',
    optionAImage: 'assets/images/flashCard/outlet/a.webp',
    optionBImage: 'assets/images/flashCard/outlet/b.webp',
  ),
  _lesson(
    situationId: 103,
    lessonType: LessonType.interactiveVideo,
    islandId: 1,
    islandName: _personalSafetyIsland,
    title: 'Bài 3: Cơn nghiện "ấn nút"',
    intro: 'Bé học tránh xa bình thủy, nước nóng và các nút bấm nguy hiểm.',
    scenario:
        'Mẹ vừa đun nước xong, chiếc bình thủy điện có nút đỏ phát sáng được đặt trên bàn thấp.',
    question: 'Bình này có nước rất nóng. Nếu là con, con sẽ làm gì?',
    optionA: 'Hay là... mình bấm thử nhỉ?',
    optionB: 'À, con sẽ lùi ra xa, rồi gọi mẹ!',
    wrongStory:
        'Nước trong bình cực kỳ nóng, ấn nút có thể làm nước sôi tràn ra gây bỏng tay.',
    correctStory:
        'Bé rụt tay lại, không bấm nút và chạy đi tìm mẹ. Reward: Bé không nghịch thiết bị nước nóng! +1 Safety Star.',
    correctFeedback:
        'Giỏi lắm! Bé đã nhận biết được nước nóng nguy hiểm và không nghịch nút bấm lung tung.',
    wrongFeedback:
        'Khi thấy bình nước nóng, con tuyệt đối không được tự ý ấn nút hay nghịch ngợm nhé.',
    skillName: 'An toàn nước nóng',
    skillDescription:
        'Nhận biết mối nguy hại từ các thiết bị gia dụng có chứa nước sôi/nhiệt độ cao; kiềm chế hành vi tò mò nguy hiểm.',
    practicePrompt:
        'Khi nhìn thấy phích nước hoặc bình nước nóng, con nên làm gì?',
    riskAlert:
        'Trẻ không định nghịch nước nóng, trẻ chỉ thích cảm giác được ấn nút hoặc gạt cần. Hãy luôn bật khóa an toàn trẻ em trên các thiết bị này.',
    introMedia: 'assets/videos/hot-water-intro.mp4',
    wrongMedia: 'assets/videos/hot-water-wrong.mp4',
    correctMedia: 'assets/videos/hot-water-correct.mp4',
    questionVoice: 'assets/voices/hot-water/question.mp3',
    optionAVoice: 'assets/voices/hot-water/a.mp3',
    optionBVoice: 'assets/voices/hot-water/b.mp3',
    optionAImage: 'assets/images/flashCard/hot-water/a.webp',
    optionBImage: 'assets/images/flashCard/hot-water/b.webp',
  ),
  _lesson(
    situationId: 201,
    activity: LessonActivity.stranger,
    lessonType: LessonType.observationChallenge,
    islandId: 2,
    islandName: _socialSafetyIsland,
    title: 'Bài 1: Người lạ "biết tên bé"',
    intro:
        'Bé học cảnh giác với người lạ giả danh người quen dù họ biết tên mình.',
    scenario:
        'Một người phụ nữ lạ mặt đi ô tô đến cổng trường, gọi đúng tên bé và nói mẹ nhờ đón.',
    question: 'Người lạ nói mẹ nhờ đến đón. Con sẽ xử lý thế nào?',
    optionA: 'Tin lời cô, bước lên xe ô tô để về với mẹ.',
    optionB: 'Lùi lại, nói to "Cháu không đi!" và chạy vào trường báo cô giáo.',
    wrongStory: 'Kẻ xấu có thể giả vờ quen biết mẹ để lừa bắt cóc con.',
    correctStory:
        'Bé lùi lại, chạy thẳng vào cổng trường gọi cô giáo. Reward: Bé không mắc mưu kẻ xấu! +1 Brave Star.',
    correctFeedback:
        'Quá xuất sắc! Cảnh giác và chạy đi tìm người lớn tin cậy là cách bảo vệ mình thông minh nhất.',
    wrongFeedback: 'Tuyệt đối không đi theo người lạ dù họ biết tên con.',
    skillName: 'Kỹ năng đối phó kẻ gian tinh vi',
    skillDescription: 'Cảnh giác với người lạ giả danh người quen.',
    practicePrompt:
        'Nếu một người lạ gọi đúng tên con và bảo lên xe để chở về với bố mẹ, con có đi theo không?',
    riskAlert:
        'Bé rất dễ mất cảnh giác khi người lạ ăn mặc đẹp, tỏ ra thân thiện và biết rõ tên bé.',
    introMedia: 'assets/videos/stranger-intro.mp4',
    wrongMedia: 'assets/videos/stranger-wrong.mp4',
    correctMedia: 'assets/videos/stranger-correct.mp4',
    questionVoice: 'assets/voices/Safety_stranger/question_l3.mp3',
    optionAVoice: 'assets/voices/Safety_stranger/wrong_l3.mp3',
    optionBVoice: 'assets/voices/Safety_stranger/correct_l3.mp3',
    optionAImage: 'assets/images/flashCard/Safety_stranger/Wrong.webp',
    optionBImage: 'assets/images/flashCard/Safety_stranger/Correct.webp',
  ),
  _lesson(
    situationId: 202,
    activity: LessonActivity.peerPressure,
    lessonType: LessonType.observationChallenge,
    islandId: 2,
    islandName: _socialSafetyIsland,
    title: 'Bài 2: Lời thách đố của bạn bè',
    intro:
        'Bé học từ chối áp lực bạn bè và không làm việc nguy hiểm để chứng tỏ bản thân.',
    scenario: 'Bạn bè xúi bé trèo rào sang sân nhà hàng xóm để nhặt bóng.',
    question: 'Nếu là Bo, bạn sẽ nói gì với các bạn?',
    optionA: 'Tớ trèo được mà!',
    optionB: 'Không, tớ không trèo đâu! Nguy hiểm lắm, để tớ nhờ chú chủ nhà.',
    wrongStory:
        'Cố chứng tỏ bản thân bằng cách làm việc nguy hiểm không phải là dũng cảm.',
    correctStory:
        'Bé nói không, chạy đi gọi người lớn lấy bóng giúp. Reward: Bé biết nói không với nguy hiểm! +1 Shield Star.',
    correctFeedback:
        'Tuyệt vời! Biết nói không với trò chơi nguy hiểm chứng tỏ con rất trưởng thành.',
    wrongFeedback:
        'Không ai có quyền ép con làm việc nguy hiểm. Từ chối lời thách đố dại dột mới là bản lĩnh.',
    skillName: 'Kỹ năng đối mặt áp lực đồng trang lứa',
    skillDescription:
        'Từ chối áp lực bạn bè và không làm việc nguy hiểm để chứng tỏ bản thân.',
    practicePrompt:
        'Nếu bị bạn bè rủ rê hoặc thách thức chơi một trò nguy hiểm, con có làm theo không?',
    riskAlert:
        'Ở độ tuổi này, bé rất sợ bị bạn bè chê cười hoặc tẩy chay, nên dễ nhắm mắt làm liều.',
    introMedia: 'assets/videos/dare-intro.mp4',
    wrongMedia: 'assets/videos/dare-wrong.mp4',
    correctMedia: 'assets/videos/dare-correct.mp4',
    questionVoice: 'assets/voices/dare/question.mp3',
    optionAVoice: 'assets/voices/dare/a.mp3',
    optionBVoice: 'assets/voices/dare/b.mp3',
    optionAImage: 'assets/images/flashCard/dare/a.webp',
    optionBImage: 'assets/images/flashCard/dare/b.webp',
  ),
  _lesson(
    situationId: 203,
    activity: LessonActivity.lostWallet,
    lessonType: LessonType.observationChallenge,
    islandId: 2,
    islandName: _socialSafetyIsland,
    title: 'Bài 3: Chiếc ví bị đánh rơi',
    intro:
        'Bé học kiểm soát cám dỗ và trung thực trả lại đồ không phải của mình.',
    scenario:
        'Bé thấy một người đi trước làm rơi chiếc ví có nhiều tiền trong khu vui chơi.',
    question: 'Nếu là Bo, bạn sẽ làm gì?',
    optionA: 'Chắc chẳng ai thấy đâu. Mình cất đi vậy!',
    optionB: 'Cô ơi! Cô áo xanh ơi! Cô làm rơi ví này!',
    wrongStory:
        'Lấy đồ của người khác sẽ làm họ buồn khổ và chính con cũng cảm thấy tội lỗi.',
    correctStory:
        'Bé nhặt ví chạy theo đưa tận tay người đánh rơi. Reward: Bé là em bé trung thực! +1 Honesty Star.',
    correctFeedback:
        'Rất đáng tự hào! Sự trung thực của con đáng giá hơn bất kỳ món đồ chơi nào.',
    wrongFeedback:
        'Đồ không phải của mình thì tuyệt đối không được lấy, dù không ai thấy con nhé.',
    skillName: 'Kỹ năng kiểm soát cám dỗ và trung thực',
    skillDescription: 'Vượt qua lòng tham, trung thực trả lại của rơi.',
    practicePrompt:
        'Nếu nhặt được chiếc ví hoặc đồ chơi của người khác đánh rơi, con sẽ làm gì?',
    riskAlert:
        'Bé dễ bị cám dỗ bởi suy nghĩ "Không ai nhìn thấy thì không sao".',
    introMedia: 'assets/videos/wallet-intro.mp4',
    wrongMedia: 'assets/videos/wallet-wrong.mp4',
    correctMedia: 'assets/videos/wallet-correct.mp4',
    questionVoice: 'assets/voices/wallet/question.mp3',
    optionAVoice: 'assets/voices/wallet/a.mp3',
    optionBVoice: 'assets/voices/wallet/b.mp3',
    optionAImage: 'assets/images/flashCard/wallet/a.webp',
    optionBImage: 'assets/images/flashCard/wallet/b.webp',
  ),
  _lesson(
    situationId: 301,
    activity: LessonActivity.crossroad,
    lessonType: LessonType.observationChallenge,
    islandId: 3,
    islandName: _environmentSafetyIsland,
    title: 'Bài 1: Qua đường an toàn',
    intro: 'Bé học chờ đèn xanh, nắm tay người lớn và quan sát khi qua đường.',
    scenario:
        'Bé đi bộ cùng mẹ, phía bên kia đường có tiệm kem nhưng đèn giao thông đang màu đỏ.',
    question: 'Xe đang chạy rất đông. Con nên làm gì trước khi qua đường?',
    optionA: 'Chạy nhanh qua đường.',
    optionB: 'Đứng lại chờ đèn xanh.',
    wrongStory:
        'Qua đường khi đèn đỏ rất nguy hiểm vì xe có thể không dừng kịp.',
    correctStory:
        'Bé đứng cạnh mẹ, chờ đèn xanh rồi hai mẹ con nắm tay qua đường. Reward: Bé biết chờ đèn xanh! +1 Safety Star.',
    correctFeedback:
        'Giỏi lắm! Chúng ta luôn chờ đèn xanh để qua đường an toàn.',
    wrongFeedback: 'Khi qua đường, mình phải chờ đèn xanh và nhìn hai bên.',
    skillName: 'An toàn giao thông',
    skillDescription: 'Biết chờ đèn xanh trước khi qua đường.',
    practicePrompt: 'Đèn màu gì thì mình mới được đi qua đường hả con?',
    riskAlert: 'Bé vẫn hay quên nhìn hai bên trước khi qua đường.',
    introMedia: 'assets/videos/crossroad-intro.mp4',
    wrongMedia: 'assets/videos/crossroad-wrong.mp4',
    correctMedia: 'assets/videos/crossroad-correct.mp4',
    questionVoice: 'assets/voices/Crossroad/Question.mp3',
    optionAVoice: 'assets/voices/Crossroad/wrong.mp3',
    optionBVoice: 'assets/voices/Crossroad/correct.mp3',
    optionAImage: 'assets/images/flashCard/Crossroad/Wrong.webp',
    optionBImage: 'assets/images/flashCard/Crossroad/Correct.webp',
  ),
  _lesson(
    situationId: 302,
    activity: LessonActivity.supermarket,
    lessonType: LessonType.observationChallenge,
    islandId: 3,
    islandName: _environmentSafetyIsland,
    title: 'Bài 2: Bị lạc trong siêu thị',
    intro: 'Bé học đứng yên và tìm người lớn đáng tin cậy khi bị lạc.',
    scenario:
        'Bé đang đi siêu thị cùng mẹ, quay lại nhìn đồ chơi rồi không thấy mẹ đâu.',
    question: 'Nếu bị lạc trong siêu thị, con sẽ làm gì?',
    optionA: 'Chắc mẹ đi tìm sữa rồi. Mình chạy theo thôi!',
    optionB: 'Mình đứng ngay đây thôi. Hãy gọi nhân viên siêu thị đến giúp.',
    wrongStory: 'Chạy lung tung có thể làm mình lạc xa hơn.',
    correctStory:
        'Bé gặp cô nhân viên, cô phát loa và mẹ tìm thấy bé. Reward: Bé biết xử lý khi bị lạc! +1 Safety Star.',
    correctFeedback: 'Giỏi lắm! Nhờ người lớn giúp đỡ là cách an toàn nhất.',
    wrongFeedback: 'Nếu bị lạc, hãy đứng yên và tìm người lớn đáng tin cậy.',
    skillName: 'Xử lý khi bị lạc',
    skillDescription: 'Biết tìm người giúp đỡ khi bị lạc.',
    practicePrompt:
        'Nếu chẳng may bị lạc mất bố mẹ trong siêu thị, con nên làm gì?',
    riskAlert: 'Bé vẫn chọn chạy đi tìm mẹ khi bị lạc.',
    introMedia: 'assets/videos/supermarket-intro.mp4',
    wrongMedia: 'assets/videos/supermarket-wrong.mp4',
    correctMedia: 'assets/videos/supermarket-correct.mp4',
    questionVoice: 'assets/voices/supermarket/question.mp3',
    optionAVoice: 'assets/voices/supermarket/a.mp3',
    optionBVoice: 'assets/voices/supermarket/b.mp3',
    optionAImage: 'assets/images/supermarket-run.webp',
    optionBImage: 'assets/images/supermarket-staff.webp',
  ),
  _lesson(
    situationId: 303,
    activity: LessonActivity.pond,
    lessonType: LessonType.observationChallenge,
    islandId: 3,
    islandName: _environmentSafetyIsland,
    title: 'Bài 3: Hồ nước / hồ bơi',
    intro:
        'Bé học tránh xa hồ nước sâu và tìm người lớn giúp đỡ khi gặp nguy hiểm.',
    scenario:
        'Bé đá bóng trong công viên gần hồ nước, quả bóng lăn xuống gần mép hồ.',
    question:
        'Ôi, bóng của mình rơi xuống nước rồi! Nếu là con, con sẽ làm gì bây giờ?',
    optionA: 'Mình chỉ cần với một tí thôi mà!',
    optionB: 'Con hãy nhờ người lớn.',
    wrongStory:
        'Chơi gần hồ nước một mình rất nguy hiểm và có thể bị trượt chân.',
    correctStory:
        'Bé chạy tới chú bảo vệ nhờ lấy bóng giúp. Reward: Bé biết tránh xa hồ nước sâu! +1 Safety Star.',
    correctFeedback:
        'Giỏi lắm! Khi gặp nơi nguy hiểm, hãy nhờ người lớn giúp đỡ.',
    wrongFeedback:
        'Nếu đồ chơi rơi xuống nước, mình phải tìm người lớn giúp đỡ.',
    skillName: 'An toàn gần nước',
    skillDescription: 'Biết tìm người lớn giúp đỡ khi gặp nguy hiểm.',
    practicePrompt: 'Nếu đồ chơi bị rơi xuống hồ nước sâu, con nên làm gì?',
    riskAlert: 'Bé vẫn có xu hướng tự đến gần mép nước.',
    introMedia: 'assets/videos/pond-intro.mp4',
    wrongMedia: 'assets/videos/pond-wrong.mp4',
    correctMedia: 'assets/videos/pond-correct.mp4',
    questionVoice: 'assets/voices/pond/question.mp3',
    optionAVoice: 'assets/voices/pond/a.mp3',
    optionBVoice: 'assets/voices/pond/b.mp3',
    optionAImage: 'assets/images/pond-run.webp',
    optionBImage: 'assets/images/pond-guard.webp',
  ),
];

SituationDetail _lesson({
  required LessonType lessonType,
  LessonActivity activity = LessonActivity.standard,
  required int situationId,
  required int islandId,
  required String islandName,
  required String title,
  required String intro,
  required String scenario,
  required String question,
  required String optionA,
  required String optionB,
  required String wrongStory,
  required String correctStory,
  required String correctFeedback,
  required String wrongFeedback,
  required String skillName,
  required String skillDescription,
  required String practicePrompt,
  required String riskAlert,
  String? introMedia,
  String? wrongMedia,
  String? correctMedia,
  String? questionVoice,
  String? optionAVoice,
  String? optionBVoice,
  String? optionAImage,
  String? optionBImage,
}) {
  final orderIndex = situationId % 100;

  return SituationDetail(
    lessonType: lessonType,
    activity: activity,
    situationId: situationId,
    islandId: islandId,
    islandName: islandName,
    title: title,
    intro: intro,
    orderIndex: orderIndex,
    status: 'Published',
    steps: [
      SituationStep(
        stepId: situationId * 10 + 1,
        stepType: 'Intro',
        orderIndex: 1,
        mediaUrl: introMedia,
        content: scenario,
      ),
      SituationStep(
        stepId: situationId * 10 + 2,
        stepType: 'Flashcard',
        orderIndex: 2,
        content: 'A. $optionA B. $optionB',
      ),
      SituationStep(
        stepId: situationId * 10 + 3,
        stepType: 'Story',
        orderIndex: 3,
        mediaUrl: wrongMedia,
        content: wrongStory,
      ),
      SituationStep(
        stepId: situationId * 10 + 4,
        stepType: 'Result',
        orderIndex: 4,
        mediaUrl: correctMedia,
        content: correctStory,
      ),
    ],
    flashcard: Flashcard(
      flashcardId: situationId,
      question: question,
      optionA: optionA,
      optionB: optionB,
      correctAnswer: 'B',
      questionVoiceUrl: questionVoice,
      optionAVoiceUrl: optionAVoice,
      optionBVoiceUrl: optionBVoice,
      optionAImageUrl: optionAImage,
      optionBImageUrl: optionBImage,
      correctFeedback: correctFeedback,
      wrongFeedback: wrongFeedback,
    ),
    skills: [
      SituationSkill(
        skillId: situationId,
        name: skillName,
        description: skillDescription,
      ),
    ],
    parentReview: ParentReviewQuestion(
      questionId: situationId,
      skillId: situationId,
      questionText: practicePrompt,
      suggestedActivity: practicePrompt,
      watchOutTip: riskAlert,
    ),
  );
}

List<SituationSummary> offlineSituationSummaries() {
  return offlineSituationDetails
      .map(
        (detail) => SituationSummary(
          situationId: detail.situationId,
          islandId: detail.islandId,
          islandName: detail.islandName,
          title: detail.title,
          intro: detail.intro,
          orderIndex: detail.orderIndex,
          status: detail.status,
        ),
      )
      .toList(growable: false);
}

List<SituationSummary> offlineSituationSummariesForIsland(int islandId) {
  final summaries = offlineSituationSummaries()
      .where((summary) => summary.islandId == islandId)
      .toList(growable: false);

  return summaries..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
}

SituationDetail? offlineSituationDetailById(int situationId) {
  for (final detail in offlineSituationDetails) {
    if (detail.situationId == situationId) {
      return detail;
    }
  }

  return null;
}

List<ParentReviewQuestion> getQuickReviewQuestions({
  int limit = 5,
  Set<int>? completed,
}) {
  final questions = <ParentReviewQuestion>[];

  for (final detail in offlineSituationDetails) {
    if (completed != null && !completed.contains(detail.situationId)) continue;
    if (questions.length >= limit) {
      break;
    }
    if (detail.parentReview != null) {
      questions.add(detail.parentReview!);
    }
  }

  return questions;
}
