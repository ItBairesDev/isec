# ==============================================================================
# 1. OAUTH AUTHENTICATION (Google)
# ==============================================================================
$ClientID = "512978007445-bj3pmdir3ploved2314f3dpqmgaml454.apps.googleusercontent.com"
$Scope = "openid email profile"

$DeviceCodeParams = @{
    Uri = "https://oauth2.googleapis.com/device/code"
    Method = "POST"
    Body = @{ client_id = $ClientID; scope = $Scope }
}

# Solicitar el código a Google
$DeviceAuthResponse = Invoke-RestMethod @DeviceCodeParams

Clear-Host
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host " AUTHENTICATION REQUIRED TO CONTINUE" -ForegroundColor Yellow
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "1. Open your browser and go to: $($DeviceAuthResponse.verification_url)"
Write-Host "2. Enter this code: " -NoNewline; Write-Host $($DeviceAuthResponse.user_code) -ForegroundColor Green

$Authenticated = $false
while (-not $Authenticated) {
    Start-Sleep -Seconds $DeviceAuthResponse.interval
    try {
        $TokenResponse = Invoke-RestMethod -Uri "https://oauth2.googleapis.com/token" -Method POST -Body @{
            client_id = $ClientID; device_code = $DeviceAuthResponse.device_code; grant_type = "urn:ietf:params:oauth:grant-type:device_code"
        } -ErrorAction Stop
        $AccessToken = $TokenResponse.access_token
        $Authenticated = $true
        
        # OBTENER EL CORREO DEL USUARIO AUTENTICADO
        $UserInfo = Invoke-RestMethod -Uri "https://www.googleapis.com/oauth2/v3/userinfo" -Headers @{ Authorization = "Bearer $AccessToken" }
        $userEmail = $UserInfo.email
        Write-Host "`nAuthentication successful!" -ForegroundColor Green

    } catch {
        # Manejo de errores robusto para Windows PowerShell 5.1
        if ($_.Exception.Response) {
            $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
            $errBody = $reader.ReadToEnd() | ConvertFrom-Json
            
            if ($errBody.error -eq "authorization_pending") {
                # El usuario aún no ha puesto el código en el navegador, imprimimos un punto para mostrar que sigue esperando
                Write-Host "." -NoNewline
            } elseif ($errBody.error -eq "expired_token") {
                Write-Host "`nCode expired. Please run the script again." -ForegroundColor Red
                exit
            } else {
                Write-Host "`nUnexpected Auth Error: $($errBody.error)" -ForegroundColor Red
                exit
            }
        } else {
            # Si hay un error de red (ej. se cae el internet)
            Write-Host "`nNetwork Error: $_" -ForegroundColor Red
            exit
        }
    }
}

# ==============================================================================
# 2. SYSTEM DATA COLLECTION
# ==============================================================================
$currentUser = $env:USERNAME
$hostname = $env:COMPUTERNAME
$compSystem = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS

$manufacturer = $compSystem.Manufacturer
$model = $compSystem.Model
$serial = $bios.SerialNumber

# ==============================================================================
# 3. GRAPHICAL USER INTERFACE (WPF / WinForms)
# ==============================================================================
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = "IT Provisioning Tool"
$form.Size = New-Object System.Drawing.Size(420, 500) 
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false

# --- INFO BOX (Top) ---
$infoBox = New-Object System.Windows.Forms.RichTextBox
$infoBox.Location = New-Object System.Drawing.Point(40, 20)
$infoBox.Size = New-Object System.Drawing.Size(320, 130)
$infoBox.ReadOnly = $true
$infoBox.BackColor = $form.BackColor 
$infoBox.BorderStyle = 'None'
$infoBox.Font = New-Object System.Drawing.Font("Segoe UI", 10)

# Lógica para colorear el Username
$infoBox.SelectionColor = "Black"
$infoBox.AppendText("User:             ")

if ($currentUser -notmatch "^[a-zA-Z]+\.[a-zA-Z]+$") {
    $infoBox.SelectionColor = "Red"
    $infoBox.SelectionFont = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
} else {
    $infoBox.SelectionColor = "DarkGreen"
}
$infoBox.AppendText("$currentUser`n")
$infoBox.SelectionFont = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)

# Resto de la información 
$infoBox.SelectionColor = "Black"
$infoBox.AppendText("Email:            $userEmail`n")
$infoBox.AppendText("Manufacturer:     $manufacturer`n")
$infoBox.AppendText("Model:            $model`n")
$infoBox.AppendText("Serial Number:    $serial`n")
$infoBox.AppendText("Hostname:         $hostname`n")

$form.Controls.Add($infoBox)

# --- DIVIDER LINE ---
$divider = New-Object System.Windows.Forms.Label
$divider.BorderStyle = [System.Windows.Forms.BorderStyle]::Fixed3D
$divider.Location = New-Object System.Drawing.Point(20, 160)
$divider.Size = New-Object System.Drawing.Size(365, 2)
$form.Controls.Add($divider)

# --- BUTTONS ---
$startY = 180 
$btnHeight = 40
$spacing = 10

$btnMDM = New-Object System.Windows.Forms.Button
$btnMDM.Location = New-Object System.Drawing.Point(60, $startY)
$btnMDM.Size = New-Object System.Drawing.Size(280, $btnHeight)
$btnMDM.Text = "1. Force MDM Installation"
$btnMDM.Add_Click({ [System.Windows.Forms.MessageBox]::Show("Installing MDM...", "Action") })
$form.Controls.Add($btnMDM)

$btnCS = New-Object System.Windows.Forms.Button
$btnCS.Location = New-Object System.Drawing.Point(60, ($startY + $btnHeight + $spacing))
$btnCS.Size = New-Object System.Drawing.Size(280, $btnHeight)
$btnCS.Text = "2. Install CrowdStrike EDR"
$btnCS.Add_Click({ [System.Windows.Forms.MessageBox]::Show("Installing EDR...", "Action") })
$form.Controls.Add($btnCS)

$btnInv = New-Object System.Windows.Forms.Button
$btnInv.Location = New-Object System.Drawing.Point(60, ($startY + ($btnHeight*2) + ($spacing*2)))
$btnInv.Size = New-Object System.Drawing.Size(280, $btnHeight)
$btnInv.Text = "3. Register in Inventory"
$btnInv.Add_Click({ [System.Windows.Forms.MessageBox]::Show("Registered S/N: $serial", "Inventory") })
$form.Controls.Add($btnInv)

$btnUser = New-Object System.Windows.Forms.Button
$btnUser.Location = New-Object System.Drawing.Point(60, ($startY + ($btnHeight*3) + ($spacing*3)))
$btnUser.Size = New-Object System.Drawing.Size(280, $btnHeight)
$btnUser.Text = "4. Fix Username Format"
$btnUser.Add_Click({
    if ($currentUser -notmatch "^[a-zA-Z]+\.[a-zA-Z]+$") {
        [System.Windows.Forms.MessageBox]::Show("Correction script would launch here.", "Correction")
    } else {
        [System.Windows.Forms.MessageBox]::Show("The user already has a valid format.", "Notice")
    }
})
$form.Controls.Add($btnUser)

# Show Window
$form.ShowDialog() | Out-Null
