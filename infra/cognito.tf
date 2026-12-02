resource "aws_cognito_user_pool" "admin" {
  provider            = aws.ap_southeast_1
  name                = "machi-portfolio-admin"
  deletion_protection = "ACTIVE"

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  # 自分でのアカウント登録を禁止（管理者が作ったユーザーしかログインできない）
  admin_create_user_config {
    allow_admin_create_user_only = true
  }

  # MFA は必須。認証アプリ（TOTP）を使う
  mfa_configuration = "ON"
  software_token_mfa_configuration {
    enabled = true
  }

  password_policy {
    minimum_length                   = 14
    require_lowercase                = true
    require_uppercase                = true
    require_numbers                  = true
    require_symbols                  = true
    temporary_password_validity_days = 3
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }
}

# 管理者グループ（Ktor 側で、このグループに入っているかを確かめる）
resource "aws_cognito_user_group" "admin" {
  provider     = aws.ap_southeast_1
  name         = "admin"
  user_pool_id = aws_cognito_user_pool.admin.id
}

# Android アプリ用のクライアント
resource "aws_cognito_user_pool_client" "admin_android" {
  provider     = aws.ap_southeast_1
  name         = "admin-android"
  user_pool_id = aws_cognito_user_pool.admin.id

  generate_secret = false # スマホアプリには秘密を置けない。代わりに PKCE を使う

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["openid", "email"]
  supported_identity_providers         = ["COGNITO"]
  callback_urls                        = ["com.kmachida.admin:/callback"]
  logout_urls                          = ["com.kmachida.admin:/logout"]

  # パスワードを直接送るログイン方式は使わない（ブラウザのログイン画面だけ）
  explicit_auth_flows = ["ALLOW_REFRESH_TOKEN_AUTH"]

  prevent_user_existence_errors = "ENABLED"
  enable_token_revocation       = true

  access_token_validity  = 60
  id_token_validity      = 60
  refresh_token_validity = 30
  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }
}

# ログイン画面の URL（https://<domain>.auth.ap-southeast-1.amazoncognito.com）
resource "aws_cognito_user_pool_domain" "admin" {
  provider              = aws.ap_southeast_1
  domain                = "kmachida-admin"
  user_pool_id          = aws_cognito_user_pool.admin.id
  managed_login_version = 2
}

# ログイン画面の見た目（Cognito の標準のデザインを使う）
resource "aws_cognito_managed_login_branding" "admin_android" {
  provider                    = aws.ap_southeast_1
  user_pool_id                = aws_cognito_user_pool.admin.id
  client_id                   = aws_cognito_user_pool_client.admin_android.id
  use_cognito_provided_values = true
}