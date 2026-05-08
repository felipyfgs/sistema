# =====================================================
# Script para criar repositorio "sistema" no GitHub
# Rode este script no PowerShell, dentro da pasta do projeto:
#   cd C:\Users\Felipe\Desktop\sistema\home\sistema
#   .\push_to_github.ps1
#
# Pre-requisitos:
#   - GitHub CLI instalado:  winget install GitHub.cli
#   - Estar logado no gh:    gh auth login
# =====================================================

# 1) Garantir que estamos na pasta certa
Set-Location -Path "C:\Users\Felipe\Desktop\sistema\home\sistema"

# 2) Remover lock orfao do git (se existir)
if (Test-Path ".git\index.lock") {
    Remove-Item ".git\index.lock" -Force
    Write-Host "[OK] index.lock removido" -ForegroundColor Green
}

# 3) Verificar se gh esta autenticado
gh auth status
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERRO] Voce precisa rodar 'gh auth login' antes." -ForegroundColor Red
    exit 1
}

# 4) Configurar identidade do git (apenas se nao estiver definida)
$gitName  = git config user.name
$gitEmail = git config user.email
if (-not $gitName)  { git config user.name  "SuKo 5x 1" }
if (-not $gitEmail) { git config user.email "takemichivsmikey@sukoultra.shop" }

# 5) VERIFICACAO DE SEGURANCA - ver o que sera commitado
Write-Host ""
Write-Host "=== VERIFICANDO ARQUIVOS QUE SERAO COMMITADOS ===" -ForegroundColor Yellow
git add -A
git status --short

# 6) Confirmar que arquivos sensiveis NAO entraram
Write-Host ""
Write-Host "=== Confirmando que .env, bd.sql e logs estao ignorados ===" -ForegroundColor Yellow
$sensitive = @(".env", "bd.sql", "storage/logs/laravel.log")
$found = $false
foreach ($f in $sensitive) {
    $check = git ls-files --cached --error-unmatch $f 2>$null
    if ($check) {
        Write-Host "[ALERTA] $f esta no commit!" -ForegroundColor Red
        $found = $true
    } else {
        Write-Host "[OK] $f esta ignorado" -ForegroundColor Green
    }
}
if ($found) {
    Write-Host "ABORTANDO. Corrija o .gitignore antes de continuar." -ForegroundColor Red
    exit 1
}

# 7) Confirmar com o usuario antes de prosseguir
Write-Host ""
$confirm = Read-Host "Tudo certo? Vou criar o repo PUBLICO 'sistema' e fazer push. Continuar? (s/n)"
if ($confirm -ne "s") {
    Write-Host "Cancelado pelo usuario." -ForegroundColor Yellow
    exit 0
}

# 8) Commit inicial
git commit -m "Initial commit"

# 9) Criar repositorio publico no GitHub e fazer push
gh repo create sistema --public --source=. --remote=origin --push

Write-Host ""
Write-Host "[PRONTO] Repositorio criado e push feito!" -ForegroundColor Green
gh repo view --web
