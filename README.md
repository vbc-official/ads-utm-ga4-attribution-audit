# Chuẩn hóa UTM Tracking, GA4 và đối soát đơn hàng thực tế

> **Nhóm chuyên môn:** Quảng cáo Trả phí Đa kênh (Paid Ads & Growth) | **Kho độc lập:** `vbc-official/ads-utm-ga4-attribution-audit` | **Giấy phép:** MIT

Thiết lập hệ thống gắn thẻ UTM chuẩn hóa đa kênh, kiểm toán cấu hình Google Analytics 4 (GA4) và xây dựng quy trình đối soát số liệu giữa nền tảng quảng cáo (Meta/TikTok/Google) với đơn hàng thực tế trên CRM.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Chuẩn hóa UTM Tracking, GA4 và đối soát đơn hàng thực tế** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Số liệu chuyển đổi cộng gộp từ Meta, TikTok và Google cộng lại lớn hơn 150%-200% tổng số đơn hàng thực tế của công ty (Over-attribution).
- Báo cáo GA4 hiển thị lượng lớn doanh thu rơi vào mục 'Unassigned', 'Direct' hoặc '(not set)' do gắn sai hoặc thiếu UTM.
- Cần chuẩn hóa quy ước đặt UTM cho toàn bộ đội ngũ Marketing, KOL/Affiliate và Email/ZNS để đo đúng hiệu quả từng chiến dịch.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `ads-utm-ga4-attribution-audit` để thực hiện: Chuẩn hóa UTM Tracking, GA4 và đối soát đơn hàng thực tế."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Chuẩn hóa UTM Tracking, GA4 và đối soát đơn hàng thực tế."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Chuẩn hóa UTM Tracking, GA4 và đối soát đơn hàng thực tế."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Chuẩn tham số UTM của Google Analytics 4: `utm_source`, `utm_medium`, `utm_campaign`, `utm_content`, `utm_term`, `utm_id` và quy tắc phân nhóm Default Channel Group trong GA4.
- Sự khác biệt mô hình phân bổ (Attribution Models): Meta (7-day click, 1-day view) vs Google Ads (Data-driven Attribution) vs GA4 (Data-driven / Last-click) vs CRM (First/Last Touch).
- Quy tắc không ghi đè GCLID/FBCLID/TTCLID bằng các tham số chuyển hướng URL (URL Redirects làm mất UTM).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Danh sách kênh chạy quảng cáo** | Meta, Google, TikTok, Zalo, Cốc Cốc, KOL/Affiliate, Email/ZNS. |
| **Hiện trạng GA4 & Website/CRM** | ID GA4 Property, công cụ quản lý thẻ (GTM) và hệ thống CRM/ERP ghi nhận đơn hàng cuối. |
| **Danh sách sự kiện Key Events** | Các sự kiện chuyển đổi chính (purchase, generate_lead, begin_checkout) đang cài trên GA4. |
| **Số liệu đối soát 30 ngày gần nhất** | Tổng đơn hàng trên Meta/TikTok/Google Ads Manager vs GA4 vs CRM/Sapo/Haravan. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Danh sách kênh chạy quảng cáo": "<Meta, Google, TikTok, Zalo, Cốc Cốc, KOL/Affilia>",
  "Hiện trạng GA4 & Website/CRM": "<ID GA4 Property, công cụ quản lý thẻ (GTM) và hệ>",
  "Danh sách sự kiện Key Events": "<Các sự kiện chuyển đổi chính (purchase, generate>",
  "Số liệu đối soát 30 ngày gần nhất": "<Tổng đơn hàng trên Meta/TikTok/Google Ads Manage>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Ban hành bộ quy chuẩn UTM Taxonomy toàn công ty
  - Quy định chữ thường toàn bộ (lowercase), không dấu, dùng gạch dưới `_` hoặc gạch ngang `-`, tuyệt đối không dùng khoảng trắng hoặc ký tự đặc biệt.
  - Chuẩn hóa giá trị `utm_source` (facebook, tiktok, google, zalo) và `utm_medium` (cpc, paid_social, display, affiliate, zns) khớp chính xác bảng Default Channel Group của GA4.

### Bước 2: Cấu hình Dynamic URL Parameters trên từng nền tảng Ads
  - Trên Meta Ads: dùng bộ tham số động `utm_source=facebook&utm_medium=paid_social&utm_campaign={{campaign.name}}&utm_content={{ad.name}}&utm_term={{adset.name}}`.
  - Trên Google Ads: bật Auto-tagging (GCLID) và bổ sung Tracking Template cấp tài khoản; trên TikTok Ads dùng macro `__CAMPAIGN_NAME__`, `__AID_NAME__`, `__CID_NAME__`.

### Bước 3: Kiểm toán cấu hình GA4 và luồng lưu giữ UTM vào CRM
  - Kiểm tra GA4: liên kết tài khoản Google Ads/Merchant Center, bật Google Signals, kiểm tra thời gian lưu dữ liệu (14 tháng) và loại trừ Referral (cổng thanh toán VNPay, MoMo, ZaloPay) khỏi Referral Exclusion List.
  - Cài đặt script lưu UTM từ URL vào Cookie/LocalStorage trên Website và truyền ngầm (Hidden Fields) vào Form/Đơn hàng khi khách đặt hàng.

### Bước 4: Xử lý hiện tượng mất UTM và Over-attribution
  - Kiểm tra các link rút gọn hoặc chuyển hướng 301/302 (ví dụ bấm từ trang trung gian) xem có làm rơi mất chuỗi UTM và fbclid/gclid không.
  - Giải thích rõ tỷ lệ trùng lặp (Overlap): 1 khách có thể vừa xem video Meta (1-day view) vừa search tên shop trên Google, cả 2 nền tảng đều nhận công.

### Bước 5: Thiết lập bảng đối soát 3 nguồn (Ads Manager - GA4 - CRM) hàng tuần
  - Lập bảng đối soát tỷ lệ sai lệch: Số đơn CRM (Source of Truth) vs GA4 vs Tổng đơn báo cáo từ các nền tảng Ads.
  - Tính hệ số quy đổi thực tế (Discount Factor) cho từng kênh để điều chỉnh Target CPA/ROAS trên Ads Manager sát với thực tế.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Quy tắc đặt tên UTM bắt buộc: `lowercase`, chỉ dùng `[a-z0-9_-]`, khớp chuẩn `utm_medium` của GA4 (cpc, paid_social) để không rơi vào Unassigned.
- Bắt buộc thêm cổng thanh toán (pay.vnpay.vn, momo.vn, zalopay.vn) vào 'List unwanted referrals' trong GA4 nếu không doanh thu sẽ bị ghi nhận cho cổng thanh toán thay vì kênh Ads.
- Nguồn sự thật duy nhất (Source of Truth) cho doanh thu tài chính: Đơn hàng thành công trên CRM/ERP đã trừ hủy hoàn, KHÔNG phải cột Purchase Value trên Ads Manager.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Dùng chữ hoa/thường lẫn lộn (`Facebook`, `facebook`, `FB`) khiến dữ liệu trong GA4 bị tách thành 3 dòng khác nhau.
- [!] Quên loại trừ cổng thanh toán (VNPay/MoMo/OnePay) trong GA4 khiến 40%-60% đơn hàng thanh toán online bị ghi nhận nguồn là Referral từ cổng thanh toán.
- [!] Không truyền Hidden UTM vào CRM, dẫn đến biết khách đặt hàng nhưng không biết chính xác chiến dịch/mẫu quảng cáo nào tạo ra đơn đó.

### Checklist đầu ra bắt buộc
- [ ] File Google Sheet UTM Builder tự động kèm bộ từ điển `source` / `medium` chuẩn GA4.
- [ ] Chuỗi Dynamic URL Parameters copy-paste sẵn cho Meta Ads, Google Ads, TikTok Ads, Zalo Ads.
- [ ] Checklist kiểm toán GA4 (Referral Exclusion, Key Events, Cross-domain tracking, Google Ads linking).
- [ ] Mẫu bảng đối soát chéo 3 nguồn (Ads Manager vs GA4 vs CRM) hàng tuần.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/ads-utm-ga4-attribution-audit.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\ads-utm-ga4-attribution-audit` (Windows) hoặc `~/.gemini/config/plugins/ads-utm-ga4-attribution-audit` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/ads-utm-ga4-attribution-audit/` vào `.agents/skills/ads-utm-ga4-attribution-audit` hoặc `.claude/skills/ads-utm-ga4-attribution-audit`.

### Cấu trúc tệp trong Repository
```text
ads-utm-ga4-attribution-audit/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/ads-utm-ga4-attribution-audit/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
