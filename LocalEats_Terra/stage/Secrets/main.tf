# ==========================================
# LocalEats 앱 시크릿 (Secrets Manager)
# ==========================================
# Terraform은 시크릿 "컨테이너"만 생성합니다.
# 실제 값은 apply 후 AWS 콘솔에서 직접 입력하세요.
#
# 입력할 JSON 형식:
# {
#   "SECRET_KEY":           "django-insecure-...",
#   "DB_READONLY_PASSWORD": "...",
#   "NAVER_CLIENT_ID":      "...",
#   "NAVER_CLIENT_SECRET":  "...",
#   "KAKAO_REST_API_KEY":   "..."
# }
# ==========================================

resource "aws_secretsmanager_secret" "app" {
  name        = "/localeats/${var.env}/app"
  description = "LocalEats ${var.env} 환경 앱 시크릿 (Django SECRET_KEY, API 키 등)"

  # 시크릿 삭제 시 즉시 삭제 (복구 기간 없음) - 비용 절감
  recovery_window_in_days = 0

  tags = {
    Name = "/localeats/${var.env}/app"
  }
}
