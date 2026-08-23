param(
    [string]$Repository = "ikechukwegbo/enterprise-infrastructure-platform",
    [string]$Branch = "main"
)

$body = @'
{
  "required_status_checks": {
    "strict": true,
    "checks": [
      { "context": "Terraform Deploy" },
      { "context": "Build and Push Docker Image" },
      { "context": "Kubernetes Deploy" },
      { "context": "Production Release" }
    ]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "dismiss_stale_reviews": true,
    "require_code_owner_reviews": false
  },
  "restrictions": null,
  "required_linear_history": false,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "required_conversation_resolution": true
}
'@

$headers = @{ Accept = "application/vnd.github+json"; Authorization = "Bearer $env:GITHUB_TOKEN" }
$uri = "https://api.github.com/repos/$Repository/branches/$Branch/protection"

Invoke-RestMethod -Method Put -Uri $uri -Headers $headers -Body $body -ContentType "application/json"
Write-Host "Branch protection applied to $Branch"
