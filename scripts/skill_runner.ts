import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
