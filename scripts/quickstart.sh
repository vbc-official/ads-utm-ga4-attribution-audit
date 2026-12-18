#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="144"
SKILL_SLUG="ads-utm-ga4-attribution-audit"
REPO_URL="https://github.com/vbc-official/ads-utm-ga4-attribution-audit.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Danh sách kênh chạy quảng cáo" "Meta, Google, TikTok, Zalo, Cốc Cốc, KOL/Affiliate, Email/ZNS."
  printf '  - %s: %s\n' "Hiện trạng GA4 & Website/CRM" "ID GA4 Property, công cụ quản lý thẻ (GTM) và hệ thống CRM/ERP ghi nhận đơn hàng cuối."
  printf '  - %s: %s\n' "Danh sách sự kiện Key Events" "Các sự kiện chuyển đổi chính (purchase, generate_lead, begin_checkout) đang cài trên GA4."
  printf '  - %s: %s\n' "Số liệu đối soát 30 ngày gần nhất" "Tổng đơn hàng trên Meta/TikTok/Google Ads Manager vs GA4 vs CRM/Sapo/Haravan."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] File Google Sheet UTM Builder tự động kèm bộ từ điển `source` / `medium` chuẩn GA4."
  printf '%s\n' "2. [ ] Chuỗi Dynamic URL Parameters copy-paste sẵn cho Meta Ads, Google Ads, TikTok Ads, Zalo Ads."
  printf '%s\n' "3. [ ] Checklist kiểm toán GA4 (Referral Exclusion, Key Events, Cross-domain tracking, Google Ads linking)."
  printf '%s\n' "4. [ ] Mẫu bảng đối soát chéo 3 nguồn (Ads Manager vs GA4 vs CRM) hàng tuần."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Ban hành bộ quy chuẩn UTM Taxonomy toàn công ty"
  printf '   - %s\n' "Quy định chữ thường toàn bộ (lowercase), không dấu, dùng gạch dưới `_` hoặc gạch ngang `-`, tuyệt đối không dùng khoảng trắng hoặc ký tự đặc biệt."
  printf '   - %s\n' "Chuẩn hóa giá trị `utm_source` (facebook, tiktok, google, zalo) và `utm_medium` (cpc, paid_social, display, affiliate, zns) khớp chính xác bảng Default Channel Group của GA4."
  printf '%s\n' "2. Cấu hình Dynamic URL Parameters trên từng nền tảng Ads"
  printf '   - %s\n' "Trên Meta Ads: dùng bộ tham số động `utm_source=facebook&utm_medium=paid_social&utm_campaign={{campaign.name}}&utm_content={{ad.name}}&utm_term={{adset.name}}`."
  printf '   - %s\n' "Trên Google Ads: bật Auto-tagging (GCLID) và bổ sung Tracking Template cấp tài khoản; trên TikTok Ads dùng macro `__CAMPAIGN_NAME__`, `__AID_NAME__`, `__CID_NAME__`."
  printf '%s\n' "3. Kiểm toán cấu hình GA4 và luồng lưu giữ UTM vào CRM"
  printf '   - %s\n' "Kiểm tra GA4: liên kết tài khoản Google Ads/Merchant Center, bật Google Signals, kiểm tra thời gian lưu dữ liệu (14 tháng) và loại trừ Referral (cổng thanh toán VNPay, MoMo, ZaloPay) khỏi Referral Exclusion List."
  printf '   - %s\n' "Cài đặt script lưu UTM từ URL vào Cookie/LocalStorage trên Website và truyền ngầm (Hidden Fields) vào Form/Đơn hàng khi khách đặt hàng."
  printf '%s\n' "4. Xử lý hiện tượng mất UTM và Over-attribution"
  printf '   - %s\n' "Kiểm tra các link rút gọn hoặc chuyển hướng 301/302 (ví dụ bấm từ trang trung gian) xem có làm rơi mất chuỗi UTM và fbclid/gclid không."
  printf '   - %s\n' "Giải thích rõ tỷ lệ trùng lặp (Overlap): 1 khách có thể vừa xem video Meta (1-day view) vừa search tên shop trên Google, cả 2 nền tảng đều nhận công."
  printf '%s\n' "5. Thiết lập bảng đối soát 3 nguồn (Ads Manager - GA4 - CRM) hàng tuần"
  printf '   - %s\n' "Lập bảng đối soát tỷ lệ sai lệch: Số đơn CRM (Source of Truth) vs GA4 vs Tổng đơn báo cáo từ các nền tảng Ads."
  printf '   - %s\n' "Tính hệ số quy đổi thực tế (Discount Factor) cho từng kênh để điều chỉnh Target CPA/ROAS trên Ads Manager sát với thực tế."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Quy tắc đặt tên UTM bắt buộc: `lowercase`, chỉ dùng `[a-z0-9_-]`, khớp chuẩn `utm_medium` của GA4 (cpc, paid_social) để không rơi vào Unassigned."
  printf '  * %s\n' "Bắt buộc thêm cổng thanh toán (pay.vnpay.vn, momo.vn, zalopay.vn) vào 'List unwanted referrals' trong GA4 nếu không doanh thu sẽ bị ghi nhận cho cổng thanh toán thay vì kênh Ads."
  printf '  * %s\n' "Nguồn sự thật duy nhất (Source of Truth) cho doanh thu tài chính: Đơn hàng thành công trên CRM/ERP đã trừ hủy hoàn, KHÔNG phải cột Purchase Value trên Ads Manager."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
