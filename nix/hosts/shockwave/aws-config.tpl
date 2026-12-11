# Rendered to ~/.aws/config by `just aws-config`.
# {{ op://... }} references are filled in from 1Password; never put real values here.

[sso-session work-sso-session]
sso_start_url = {{ op://Employee/aws-sso/start-url }}
sso_region = us-east-1

[profile prod-audit]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-prod-audit }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile prod-logarchive]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-prod-logarchive }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile ps]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-production-support }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-west-2
output = json

[profile management]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-management }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile network]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-network }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile coffee]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-coffee }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile fail]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-fail }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile how]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-how }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-west-2
output = json
granted_color = yellow
granted_icon = vacation

[profile io]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-io }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-west-2
output = json
granted_color = orange
granted_icon = circle

[profile lol]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-lol }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile maison]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-maison }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile ninja]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-ninja }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile red]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-red }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile rip]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-rip }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-west-2
output = json

[profile rocks]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-rocks }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-west-2
output = json

[profile wine]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-wine }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile wtf]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-wtf }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-west-2
output = json

[profile services-dev]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-services-dev }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile services-prod]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-services-prod }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile services-sandbox]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-services-sandbox }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile dev-data]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-dev-data }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile prod-data]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-prod-data }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json

[profile prod-accounting]
sso_session = work-sso-session
sso_account_id = {{ op://Employee/aws-sso/account-id-prod-accounting }}
sso_role_name = {{ op://Employee/aws-sso/role-name-devops }}
region = us-east-1
output = json