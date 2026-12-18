<#
.SYNOPSIS
PowerShell runner for standalone skill repository ads-utm-ga4-attribution-audit.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/ads-utm-ga4-attribution-audit'
)

$ErrorActionPreference = 'Stop'
$SkillId = '144'
$SkillSlug = 'ads-utm-ga4-attribution-audit'
$RepoUrl = 'https://github.com/vbc-official/ads-utm-ga4-attribution-audit.git'

$RequiredInputs = @(
    @{ Field = 'Danh sách kênh chạy quảng cáo'; Detail = 'Meta, Google, TikTok, Zalo, Cốc Cốc, KOL/Affiliate, Email/ZNS.' },
    @{ Field = 'Hiện trạng GA4 & Website/CRM'; Detail = 'ID GA4 Property, công cụ quản lý thẻ (GTM) và hệ thống CRM/ERP ghi nhận đơn hàng cuối.' },
    @{ Field = 'Danh sách sự kiện Key Events'; Detail = 'Các sự kiện chuyển đổi chính (purchase, generate_lead, begin_checkout) đang cài trên GA4.' },
    @{ Field = 'Số liệu đối soát 30 ngày gần nhất'; Detail = 'Tổng đơn hàng trên Meta/TikTok/Google Ads Manager vs GA4 vs CRM/Sapo/Haravan.' }
)
$Checklist = @(
    'File Google Sheet UTM Builder tự động kèm bộ từ điển `source` / `medium` chuẩn GA4.',
    'Chuỗi Dynamic URL Parameters copy-paste sẵn cho Meta Ads, Google Ads, TikTok Ads, Zalo Ads.',
    'Checklist kiểm toán GA4 (Referral Exclusion, Key Events, Cross-domain tracking, Google Ads linking).',
    'Mẫu bảng đối soát chéo 3 nguồn (Ads Manager vs GA4 vs CRM) hàng tuần.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Chuẩn hóa UTM Tracking, GA4 và đối soát đơn hàng thực tế'
            Category = 'Quảng cáo Trả phí Đa kênh (Paid Ads & Growth)'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
