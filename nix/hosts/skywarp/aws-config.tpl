# Rendered to ~/.aws/config by `just aws-config`.

[sso-session xyz-session-sso]
sso_start_url = {{ op://Dev/aws-sso/start-url }}
sso_region = us-east-1

[profile xyz]
sso_session = xyz-session-sso
sso_account_id = {{ op://Dev/aws-sso/xyz-account-id }}
sso_role_name = {{ op://Dev/aws-sso/xyz-role }}
region = us-east-1
output = json
