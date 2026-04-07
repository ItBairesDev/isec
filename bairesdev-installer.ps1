# Tu Client ID de Google Cloud Console
$ClientID = "TU_CLIENT_ID_DE_GOOGLE.apps.googleusercontent.com"
$Scope = "openid email profile"

# 1. Solicitar el código de dispositivo a Google
$DeviceCodeParams = @{
    Uri = "https://oauth2.googleapis.com/device/code"
    Method = "POST"
    Body = @{
        client_id = $ClientID
        scope = $Scope
    }
}

$DeviceAuthResponse = Invoke-RestMethod @DeviceCodeParams

$DeviceCode = $DeviceAuthResponse.device_code
$UserCode = $DeviceAuthResponse.user_code
$VerificationUrl = $DeviceAuthResponse.verification_url
$Interval = $DeviceAuthResponse.interval

# 2. Instruir al usuario
Clear-Host
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host " REQUIERE AUTENTICACIÓN PARA CONTINUAR" -ForegroundColor Yellow
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "1. Abre tu navegador y ve a: $VerificationUrl"
Write-Host "2. Ingresa este código: " -NoNewline; Write-Host $UserCode -ForegroundColor Green
Write-Host "Esperando autorización..."

# 3. Bucle para comprobar si el usuario ya se autenticó
$TokenParams = @{
    Uri = "https://oauth2.googleapis.com/token"
    Method = "POST"
    Body = @{
        client_id = $ClientID
        client_secret = "" # No se requiere para este flujo
        device_code = $DeviceCode
        grant_type = "urn:ietf:params:oauth:grant-type:device_code"
    }
}

$Authenticated = $false
$AccessToken = $null

while (-not $Authenticated) {
    Start-Sleep -Seconds $Interval
    
    try {
        $TokenResponse = Invoke-RestMethod @TokenParams -ErrorAction Stop
        $AccessToken = $TokenResponse.access_token
        $Authenticated = $true
        Write-Host "¡Autenticación exitosa!" -ForegroundColor Green
    } catch {
        $ErrorMessage = $_.ErrorDetails.Message | ConvertFrom-Json
        if ($ErrorMessage.error -eq "authorization_pending") {
            Write-Host "." -NoNewline
        } elseif ($ErrorMessage.error -eq "expired_token") {
            Write-Host "`nEl código ha expirado. Ejecuta el script de nuevo." -ForegroundColor Red
            exit
        } else {
            Write-Host "`nError inesperado: $($ErrorMessage.error)" -ForegroundColor Red
            exit
        }
    }
}

# 4. Validar quién es el usuario (Opcional, para restringir por dominio o correo)
$UserInfoParams = @{
    Uri = "https://www.googleapis.com/oauth2/v3/userinfo"
    Method = "GET"
    Headers = @{ Authorization = "Bearer $AccessToken" }
}

$UserInfo = Invoke-RestMethod @UserInfoParams
Write-Host "Bienvenido/a, $($UserInfo.email)" -ForegroundColor Cyan

# Aquí puedes añadir una validación de seguridad:
if ($UserInfo.email -notmatch "@tuempresa\.com$") {
    Write-Host "ACCESO DENEGADO: Debes usar un correo corporativo." -ForegroundColor Red
    exit
}

# ====================================================================
# A PARTIR DE AQUÍ VA EL CÓDIGO DEL FORMULARIO GRÁFICO (WPF/WinForms)
# ====================================================================