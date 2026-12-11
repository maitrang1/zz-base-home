---
title: Tải Ảnh và Dữ Liệu Danh Sách Bất Động Sản lên Google Drive
date: 2026-06-30
excerpt: Một liên kết, ứng dụng đơn giản và nhẹ. Ai cũng có thể tải ảnh và dữ liệu biểu mẫu lên Google Drive của riêng mình.
---

**Yêu cầu:** Một tài khoản Google và một tài khoản Cloudflare miễn phí. Chỉ vậy thôi.

Chia sẻ một liên kết. Mọi người mở ra, đăng nhập bằng Google, điền biểu mẫu ngắn và tải ảnh lên. Tất cả đi thẳng vào Google Drive của họ. Không có máy chủ. Không có phí lưu trữ. Không cần cài ứng dụng.

## Nội Dung Lưu Trữ Trên Drive

Mỗi lần tải lên tạo một thư mục có dấu thời gian. Bên trong: ảnh và một tệp dữ liệu nhỏ lưu mọi trường biểu mẫu — loại tin đăng, giá, diện tích, phòng ngủ, phòng tắm, địa chỉ và nhiều hơn nữa.

Thư mục nằm trong Drive của người tải lên. Họ là chủ sở hữu.

## Tổng Hợp Về Một Email — Hoặc Không

Có một cài đặt trong `config.js`: `autoShare`.

Đặt thành `true`. Mỗi lần tải lên sẽ tự động được chia sẻ đến Gmail của bạn. Tất cả tin đăng đến một nơi, trong Drive của bạn, không cần nhờ ai gửi gì.

Đặt thành `false`. Mỗi người giữ tải lên của mình riêng tư. Bạn không thấy. Phù hợp cho nhóm nội bộ nơi mỗi người quản lý tệp của riêng mình.

## Toàn Quyền Tùy Chỉnh Biểu Mẫu

Biểu mẫu đã sẵn sàng cho bất động sản: loại tin đăng, giá, diện tích, phòng ngủ, phòng tắm, tiện ích, địa chỉ, tỉnh thành. Bạn có thể thay đổi bất kỳ nhãn nào, thêm tùy chọn, xóa trường không cần thiết. Một tệp. Không cần lập trình.

## Không có máy chủ, không có chi phí

Đây là ứng dụng thuần trình duyệt. Chạy trong tab trình duyệt. Không có backend. Không có cơ sở dữ liệu. Không có hóa đơn hàng tháng.

Lưu trữ miễn phí trên Cloudflare Pages. Cài đặt mất khoảng 15 phút, một lần duy nhất. Sau đó chia sẻ liên kết và nó tự chạy.

<div class="wrap-form">
<form class="cont-form" data-msg="the gg-drive upload app">
<div class="cont-row">
<input id="cont-email" class="cont-email" type="email" name="email" placeholder="your@email.com" autocomplete="email" required>
<button class="nav-cta form" type="submit">SEND THE UPLOAD APP</button>
</div>
</form>
<p class="cont-status" aria-live="polite"></p>
</div>

> Nhập email của bạn. Chúng tôi gửi một liên kết tệp zip. Bên trong là các tệp chính:
> - `config.js` — tệp duy nhất bạn chỉnh sửa
> - `index.html` — giao diện ứng dụng
> - `browser-upload.js` — toàn bộ logic
> - `service-worker.js` — PWA caching (tăng phiên bản mỗi lần redeploy)
> - `deploy.js` — một lệnh: tăng phiên bản cache rồi deploy
> - `how-to-set-up.md` — hướng dẫn cài đặt, từ đầu đến xong
> - `how-to-use-it.md` — tài liệu tham khảo deploy và sử dụng

Mở `how-to-set-up.md` trước. Nó hướng dẫn từng bước — dự án Google Cloud, khóa OAuth, một chỉnh sửa trong `config.js`, deploy. Không cần biết lập trình.

Một liên kết. Ảnh trong Drive, dữ liệu được lưu, ngăn nắp từ ngày đầu tiên.

Ảnh vào Drive, không server, hộp thư không còn lộn xộn — nếu ứng dụng này giúp được bạn, mời tôi ly cà phê sữa đá. Nhỏ thôi nhưng đủ để tôi làm tiếp ứng dụng sau.

Quyên góp giúp ứng dụng này miễn phí cho tất cả mọi người. Cảm ơn bạn.
