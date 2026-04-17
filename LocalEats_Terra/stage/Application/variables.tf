# stage/Application/variables.tf 에 이게 다 있어야 합니다.
variable "db_password" {}
variable "efs_id" {}
variable "naver_client_id" {}
variable "naver_client_secret" {}
variable "kakao_api_key" {}
variable "db_name" { default = "localeats" }
variable "db_user" { default = "admin" }