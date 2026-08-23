$ErrorActionPreference = 'Stop'

$repo = 'ikechukwegbo/enterprise-infrastructure-platform'
$secrets = @{
    DOCKER_USERNAME = 'your-dockerhub-username'
    DOCKER_PASSWORD = 'your-dockerhub-password'
    AWS_REGION = 'us-east-1'
    AWS_ROLE_TO_ASSUME = 'arn:aws:iam::<ACCOUNT_ID>:role/github-actions-oidc-role'
}

foreach ($secret in $secrets.GetEnumerator()) {
    $name = $secret.Key
    $value = $secret.Value
    $body = @{ value = $value } | ConvertTo-Json

    $headers = @{
        Authorization = "Bearer $env:GITHUB_TOKEN"
        Accept = 'application/vnd.github+json'
    }

    $uri = "https://api.github.com/repos/$repo/actions/secrets/$name"
    Invoke-RestMethod -Method Put -Uri $uri -Headers $headers -Body $body -ContentType 'application/json' | Out-Null
    Write-Host "Set GitHub secret: $name"
}
