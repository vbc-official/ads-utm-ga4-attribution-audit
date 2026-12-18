#!/usr/bin/env python3
"""Python runner and input validator for ads-utm-ga4-attribution-audit."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "144",
  "slug": "ads-utm-ga4-attribution-audit",
  "title": "Chuẩn hóa UTM Tracking, GA4 và đối soát đơn hàng thực tế",
  "description": "Thiết lập hệ thống gắn thẻ UTM chuẩn hóa đa kênh, kiểm toán cấu hình Google Analytics 4 (GA4) và xây dựng quy trình đối soát số liệu giữa nền tảng quảng cáo (Meta/TikTok/Google) với đơn hàng thực tế trên CRM.",
  "category": "Quảng cáo Trả phí Đa kênh (Paid Ads & Growth)",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Danh sách kênh chạy quảng cáo",
      "detail": "Meta, Google, TikTok, Zalo, Cốc Cốc, KOL/Affiliate, Email/ZNS."
    },
    {
      "field": "Hiện trạng GA4 & Website/CRM",
      "detail": "ID GA4 Property, công cụ quản lý thẻ (GTM) và hệ thống CRM/ERP ghi nhận đơn hàng cuối."
    },
    {
      "field": "Danh sách sự kiện Key Events",
      "detail": "Các sự kiện chuyển đổi chính (purchase, generate_lead, begin_checkout) đang cài trên GA4."
    },
    {
      "field": "Số liệu đối soát 30 ngày gần nhất",
      "detail": "Tổng đơn hàng trên Meta/TikTok/Google Ads Manager vs GA4 vs CRM/Sapo/Haravan."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Ban hành bộ quy chuẩn UTM Taxonomy toàn công ty",
      "actions": [
        "Quy định chữ thường toàn bộ (lowercase), không dấu, dùng gạch dưới `_` hoặc gạch ngang `-`, tuyệt đối không dùng khoảng trắng hoặc ký tự đặc biệt.",
        "Chuẩn hóa giá trị `utm_source` (facebook, tiktok, google, zalo) và `utm_medium` (cpc, paid_social, display, affiliate, zns) khớp chính xác bảng Default Channel Group của GA4."
      ]
    },
    {
      "stepTitle": "Cấu hình Dynamic URL Parameters trên từng nền tảng Ads",
      "actions": [
        "Trên Meta Ads: dùng bộ tham số động `utm_source=facebook&utm_medium=paid_social&utm_campaign={{campaign.name}}&utm_content={{ad.name}}&utm_term={{adset.name}}`.",
        "Trên Google Ads: bật Auto-tagging (GCLID) và bổ sung Tracking Template cấp tài khoản; trên TikTok Ads dùng macro `__CAMPAIGN_NAME__`, `__AID_NAME__`, `__CID_NAME__`."
      ]
    },
    {
      "stepTitle": "Kiểm toán cấu hình GA4 và luồng lưu giữ UTM vào CRM",
      "actions": [
        "Kiểm tra GA4: liên kết tài khoản Google Ads/Merchant Center, bật Google Signals, kiểm tra thời gian lưu dữ liệu (14 tháng) và loại trừ Referral (cổng thanh toán VNPay, MoMo, ZaloPay) khỏi Referral Exclusion List.",
        "Cài đặt script lưu UTM từ URL vào Cookie/LocalStorage trên Website và truyền ngầm (Hidden Fields) vào Form/Đơn hàng khi khách đặt hàng."
      ]
    },
    {
      "stepTitle": "Xử lý hiện tượng mất UTM và Over-attribution",
      "actions": [
        "Kiểm tra các link rút gọn hoặc chuyển hướng 301/302 (ví dụ bấm từ trang trung gian) xem có làm rơi mất chuỗi UTM và fbclid/gclid không.",
        "Giải thích rõ tỷ lệ trùng lặp (Overlap): 1 khách có thể vừa xem video Meta (1-day view) vừa search tên shop trên Google, cả 2 nền tảng đều nhận công."
      ]
    },
    {
      "stepTitle": "Thiết lập bảng đối soát 3 nguồn (Ads Manager - GA4 - CRM) hàng tuần",
      "actions": [
        "Lập bảng đối soát tỷ lệ sai lệch: Số đơn CRM (Source of Truth) vs GA4 vs Tổng đơn báo cáo từ các nền tảng Ads.",
        "Tính hệ số quy đổi thực tế (Discount Factor) cho từng kênh để điều chỉnh Target CPA/ROAS trên Ads Manager sát với thực tế."
      ]
    }
  ],
  "rules": [
    "Quy tắc đặt tên UTM bắt buộc: `lowercase`, chỉ dùng `[a-z0-9_-]`, khớp chuẩn `utm_medium` của GA4 (cpc, paid_social) để không rơi vào Unassigned.",
    "Bắt buộc thêm cổng thanh toán (pay.vnpay.vn, momo.vn, zalopay.vn) vào 'List unwanted referrals' trong GA4 nếu không doanh thu sẽ bị ghi nhận cho cổng thanh toán thay vì kênh Ads.",
    "Nguồn sự thật duy nhất (Source of Truth) cho doanh thu tài chính: Đơn hàng thành công trên CRM/ERP đã trừ hủy hoàn, KHÔNG phải cột Purchase Value trên Ads Manager."
  ],
  "pitfalls": [
    "Dùng chữ hoa/thường lẫn lộn (`Facebook`, `facebook`, `FB`) khiến dữ liệu trong GA4 bị tách thành 3 dòng khác nhau.",
    "Quên loại trừ cổng thanh toán (VNPay/MoMo/OnePay) trong GA4 khiến 40%-60% đơn hàng thanh toán online bị ghi nhận nguồn là Referral từ cổng thanh toán.",
    "Không truyền Hidden UTM vào CRM, dẫn đến biết khách đặt hàng nhưng không biết chính xác chiến dịch/mẫu quảng cáo nào tạo ra đơn đó."
  ],
  "checklist": [
    "File Google Sheet UTM Builder tự động kèm bộ từ điển `source` / `medium` chuẩn GA4.",
    "Chuỗi Dynamic URL Parameters copy-paste sẵn cho Meta Ads, Google Ads, TikTok Ads, Zalo Ads.",
    "Checklist kiểm toán GA4 (Referral Exclusion, Key Events, Cross-domain tracking, Google Ads linking).",
    "Mẫu bảng đối soát chéo 3 nguồn (Ads Manager vs GA4 vs CRM) hàng tuần."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
