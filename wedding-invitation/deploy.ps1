# Deploy wedding invitation to the public web
# Run in PowerShell:  cd C:\Users\krish\wedding-invitation; .\deploy.ps1

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

Write-Host "`n=== Wedding Invitation — Public Deploy ===`n" -ForegroundColor Magenta

# Option 1: GitHub Pages (free, permanent URL)
if (Get-Command gh -ErrorAction SilentlyContinue) {
    $auth = gh auth status 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "GitHub CLI detected. Deploying to GitHub Pages...`n" -ForegroundColor Cyan

        if (-not (Test-Path .git)) {
            git init
            git branch -M main
        }

        git add index.html .gitignore
        git diff --cached --quiet
        if ($LASTEXITCODE -ne 0) {
            git commit -m "Add wedding invitation site"
        }

        $remote = git remote get-url origin 2>$null
        if (-not $remote) {
            gh repo create wedding-invitation --public --source=. --remote=origin --push
        } else {
            git push -u origin main
        }

        $user = gh api user -q .login
        gh api "repos/$user/wedding-invitation/pages" -X POST `
            -f "build_type=legacy" `
            -f "source[branch]=main" `
            -f "source[path]=/" 2>$null

        Write-Host "`nDone! Your site will be live in 1–2 minutes at:`n" -ForegroundColor Green
        Write-Host "  https://$user.github.io/wedding-invitation/`n" -ForegroundColor Yellow
        exit 0
    }
}

# Option 2: Netlify CLI (instant URL, no repo needed)
if (Get-Command npx -ErrorAction SilentlyContinue) {
    Write-Host "Deploying with Netlify... (browser login may open)`n" -ForegroundColor Cyan
    npx --yes netlify-cli deploy --prod --dir=.
    Write-Host "`nNetlify printed your live URL above.`n" -ForegroundColor Green
    exit 0
}

# Fallback instructions
Write-Host "No deploy tool found. Easiest option — Netlify Drop (no install):`n" -ForegroundColor Yellow
Write-Host "  1. Open https://app.netlify.com/drop"
Write-Host "  2. Drag this folder into the browser:"
Write-Host "     $PSScriptRoot"
Write-Host "  3. You get an instant public URL (e.g. https://something.netlify.app)`n"
Write-Host "Or install GitHub CLI: https://cli.github.com/ then re-run this script.`n"
