# ==============================================================================
# 1. AUTENTICACIÓN OAUTH (Validación de Google)
# ==============================================================================
$ClientID = "512978007445-bj3pmdir3ploved2314f3dpqmgaml454.apps.googleusercontent.com"
$Scope = "openid email profile"

$DeviceCodeParams = @{
    Uri = "https://oauth2.googleapis.com/device/code"
    Method = "POST"
    Body = @{ client_id = $ClientID; scope = $Scope }
}

# Descomenta estas líneas cuando tengas tu Client ID listo para usar OAuth
<#
$DeviceAuthResponse = Invoke-RestMethod @DeviceCodeParams
Clear-Host
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host " REQUIERE AUTENTICACIÓN PARA CONTINUAR" -ForegroundColor Yellow
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "1. Abre tu navegador y ve a: $($DeviceAuthResponse.verification_url)"
Write-Host "2. Ingresa este código: " -NoNewline; Write-Host $($DeviceAuthResponse.user_code) -ForegroundColor Green

$Authenticated = $false
while (-not $Authenticated) {
    Start-Sleep -Seconds $DeviceAuthResponse.interval
    try {
        $TokenResponse = Invoke-RestMethod -Uri "https://oauth2.googleapis.com/token" -Method POST -Body @{
            client_id = $ClientID; device_code = $DeviceAuthResponse.device_code; grant_type = "urn:ietf:params:oauth:grant-type:device_code"
        } -ErrorAction Stop
        $AccessToken = $TokenResponse.access_token
        $Authenticated = $true
    } catch {
        $err = $_.ErrorDetails.Message | ConvertFrom-Json
        if ($err.error -eq "expired_token") { Write-Host "`nCódigo expirado." -ForegroundColor Red; exit }
    }
}
#>

# ==============================================================================
# 2. RECOPILACIÓN DE DATOS DEL SISTEMA
# ==============================================================================
$currentUser = $env:USERNAME
$hostname = $env:COMPUTERNAME
$compSystem = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS

$manufacturer = $compSystem.Manufacturer
$model = $compSystem.Model
$serial = $bios.SerialNumber

# ==============================================================================
# 3. INTERFAZ GRÁFICA (WPF / WinForms)
# ==============================================================================
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = "Aprovisionamiento IT"
# Aumentamos el tamaño de la ventana para que quepa la información
$form.Size = New-Object System.Drawing.Size(420, 450)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false

# --- CUADRO DE TEXTO SUPERIOR (Información del Equipo) ---
$infoBox = New-Object System.Windows.Forms.RichTextBox
$infoBox.Location = New-Object System.Drawing.Point(40, 20)
$infoBox.Size = New-Object System.Drawing.Size(320, 90)
$infoBox.ReadOnly = $true
$infoBox.BackColor = $form.BackColor # Para que parezca texto normal, no un input
$infoBox.BorderStyle = 'None'
$infoBox.Font = New-Object System.Drawing.Font("Segoe UI", 10)

# Lógica para colorear y escribir el nombre de usuario
$infoBox.SelectionColor = "Black"
$infoBox.AppendText("Usuario:   ")

if ($currentUser -notmatch "^[a-zA-Z]+\.[a-zA-Z]+$") {
    $infoBox.SelectionColor = "Red"
    $infoBox.SelectionFont = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
} else {
    $infoBox.SelectionColor = "DarkGreen"
}
$infoBox.AppendText("$currentUser`n")
$infoBox.SelectionFont = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)

# Escribir el resto de la información en negro
$infoBox.SelectionColor = "Black"
$infoBox.AppendText("Equipo:    $manufacturer $model`n")
$infoBox.AppendText("Serial:    $serial`n")
$infoBox.AppendText("Hostname:  $hostname`n")

$form.Controls.Add($infoBox)

# --- BOTONES (Desplazados hacia abajo para dar espacio al texto) ---
$startY = 120
$btnHeight = 40
$spacing = 10

$btnMDM = New-Object System.Windows.Forms.Button
$btnMDM.Location = New-Object System.Drawing.Point(60, $startY)
$btnMDM.Size = New-Object System.Drawing.Size(280, $btnHeight)
$btnMDM.Text = "1. Forzar Instalación de MDM"
$btnMDM.Add_Click({ [System.Windows.Forms.MessageBox]::Show("Instalando MDM...", "Acción") })
$form.Controls.Add($btnMDM)

$btnCS = New-Object System.Windows.Forms.Button
$btnCS.Location = New-Object System.Drawing.Point(60, ($startY + $btnHeight + $spacing))
$btnCS.Size = New-Object System.Drawing.Size(280, $btnHeight)
$btnCS.Text = "2. Instalar CrowdStrike EDR"
$btnCS.Add_Click({ [System.Windows.Forms.MessageBox]::Show("Instalando EDR...", "Acción") })
$form.Controls.Add($btnCS)

$btnInv = New-Object System.Windows.Forms.Button
$btnInv.Location = New-Object System.Drawing.Point(60, ($startY + ($btnHeight*2) + ($spacing*2)))
$btnInv.Size = New-Object System.Drawing.Size(280, $btnHeight)
$btnInv.Text = "3. Registrar en Inventario"
$btnInv.Add_Click({ [System.Windows.Forms.MessageBox]::Show("Registrado S/N: $serial", "Inventario") })
$form.Controls.Add($btnInv)

$btnUser = New-Object System.Windows.Forms.Button
$btnUser.Location = New-Object System.Drawing.Point(60, ($startY + ($btnHeight*3) + ($spacing*3)))
$btnUser.Size = New-Object System.Drawing.Size(280, $btnHeight)
$btnUser.Text = "4. Corregir Nombre de Usuario"
$btnUser.Add_Click({
    if ($currentUser -notmatch "^[a-zA-Z]+\.[a-zA-Z]+$") {
        [System.Windows.Forms.MessageBox]::Show("Aquí se lanzaría el script de corrección.", "Corrección")
    } else {
        [System.Windows.Forms.MessageBox]::Show("El usuario ya tiene un formato válido.", "Aviso")
    }
})
$form.Controls.Add($btnUser)

# Mostrar la ventana en pantalla
$form.ShowDialog() | Out-Null
