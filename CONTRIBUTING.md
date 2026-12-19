# Đóng góp cho SmartSteps

Bạn có thể bắt đầu bằng cách báo lỗi, sửa hướng dẫn, kiểm thử trên thiết bị thật hoặc đề xuất bài học. Hãy trao đổi lịch sự và tập trung vào vấn đề cụ thể.

## Từ ý tưởng đến PR

1. Tìm trong [Issues](https://github.com/Loc20904/SmartSteps/issues) để tránh trùng lặp. Với tính năng mới, mở Feature Request (FR), nêu người dùng, tình huống và kết quả mong đợi. Chờ @Loc20904 phản hồi về phạm vi trước khi đầu tư vào thay đổi lớn.
2. [Fork repo](https://github.com/Loc20904/SmartSteps/fork). Thay YOUR_USER bằng tên GitHub của bạn và đặt tên nhánh theo công việc.

```sh
git clone https://github.com/YOUR_USER/SmartSteps.git
cd SmartSteps
git remote add upstream https://github.com/Loc20904/SmartSteps.git
git fetch upstream
git switch -c docs/lesson-replay upstream/main
```

3. Đọc [quy ước dự án](AGENTS.md) và [hướng dẫn chạy](README.md). Giữ mỗi PR tập trung vào một vấn đề. Với thay đổi Flutter, chạy các lệnh sau và ghi kết quả trong PR.

```sh
flutter pub get
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn --dart-define=FEEDBACK_URL=
```

4. Kiểm tra các tệp sẽ gửi. Ví dụ dưới đây dành cho bản sửa tài liệu.

```sh
git status --short
git add README.md
git diff --cached
git commit -m "docs: clarify lesson replay"
git push -u origin HEAD
```

5. Mở [Pull Request](https://github.com/Loc20904/SmartSteps/compare) từ nhánh trên fork vào **Loc20904/SmartSteps → main**. Liên kết issue bằng `Closes #123` nếu PR giải quyết trọn vẹn issue đó. Chọn Draft nếu còn đang làm.
6. Khi sẵn sàng, chọn **Ready for review**. Nếu có yêu cầu sửa, đẩy commit lên cùng nhánh để cập nhật PR. @Loc20904 xem xét bản cuối và quyết định merge hoặc đóng PR. Việc đồng ý với FR chưa đảm bảo PR sẽ được merge.

## Dữ liệu và nội dung

- Dùng hồ sơ giả khi kiểm thử. Không đưa dữ liệu trẻ em, thông tin đăng nhập hay khoá riêng vào mã, ảnh hoặc log.
- Chỉ gửi mã và tài nguyên bạn có quyền đóng góp. Ghi nguồn và điều kiện sử dụng của hình ảnh, nhạc, giọng đọc và video.
- Với bài học mới, kiểm tra cả lựa chọn đúng và sai, phát lại, thoát giữa chừng và lưu tiến độ. Ghi rõ nếu chưa thử trên Safari iOS.
