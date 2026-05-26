# Script để chạy AI Classification Demo
# Sử dụng: .\run_ai_demo.ps1 YOUR_GEMINI_API_KEY

param(
    [Parameter(Mandatory=$false)]
    [string]$ApiKey = $env:GEMINI_API_KEY
)

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "  AI Classification Demo Launcher" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# Kiểm tra API key
if ([string]::IsNullOrEmpty($ApiKey)) {
    Write-Host "❌ Lỗi: Chưa cấu hình GEMINI_API_KEY" -ForegroundColor Red
    Write-Host ""
    Write-Host "Cách sử dụng:" -ForegroundColor Yellow
    Write-Host "  1. Với tham số:     .\run_ai_demo.ps1 YOUR_API_KEY" -ForegroundColor White
    Write-Host "  2. Với env var:     `$env:GEMINI_API_KEY='YOUR_API_KEY'; .\run_ai_demo.ps1" -ForegroundColor White
    Write-Host ""
    Write-Host "Lấy API key tại: https://aistudio.google.com/app/apikey" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}

Write-Host "✅ API Key được cấu hình" -ForegroundColor Green
Write-Host "📦 Đang chuẩn bị..." -ForegroundColor Yellow
Write-Host ""

# Di chuyển vào thư mục flutter_application_main
Set-Location -Path "flutter_application_main"

# Chạy flutter với API key
Write-Host "🚀 Khởi chạy demo trên Chrome..." -ForegroundColor Cyan
Write-Host ""

flutter run -d chrome `
    --dart-define=GEMINI_API_KEY=$ApiKey `
    -t lib/ai_test_main.dart

Write-Host ""
Write-Host "✨ Demo đã kết thúc" -ForegroundColor Green
