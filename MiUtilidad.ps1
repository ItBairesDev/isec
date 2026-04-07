# Cargar la librería para crear interfaces gráficas
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Crear el formulario principal (la ventana)
$form = New-Object System.Windows.Forms.Form
$form.Text = "Utilidad de IT Empresarial"
$form.Size = New-Object System.Drawing.Size(400,350)
$form.StartPosition = "CenterScreen"

# --- BOTÓN 1: Instalar MDM ---
$btnMDM = New-Object System.Windows.Forms.Button
$btnMDM.Location = New-Object System.Drawing.Point(50,30)
$btnMDM.Size = New-Object System.Drawing.Size(280,40)
$btnMDM.Text = "1. Forzar Instalación de MDM"
$btnMDM.Add_Click({
    # Aquí va la lógica de tu MDM. Ejemplo con un instalador MSI:
    # Start-Process "msiexec.exe" -ArgumentList "/i `"\\servidor\compartido\mdm_agent.msi`" /qn" -Wait
    [System.Windows.Forms.MessageBox]::Show("Instalación de MDM iniciada (Simulación).", "MDM")
})
$form.Controls.Add($btnMDM)

# --- BOTÓN 2: Instalar CrowdStrike ---
$btnCS = New-Object System.Windows.Forms.Button
$btnCS.Location = New-Object System.Drawing.Point(50,80)
$btnCS.Size = New-Object System.Drawing.Size(280,40)
$btnCS.Text = "2. Instalar CrowdStrike EDR"
$btnCS.Add_Click({
    # Lógica de CrowdStrike. Requiere tu Customer ID (CID):
    # Start-Process "\\servidor\compartido\WindowsSensor.exe" -ArgumentList "/install /quiet /norestart CID=TU_CID_AQUI" -Wait
    [System.Windows.Forms.MessageBox]::Show("Instalando CrowdStrike (Simulación).", "Seguridad")
})
$form.Controls.Add($btnCS)

# --- BOTÓN 3: Registro en Inventario ---
$btnInv = New-Object System.Windows.Forms.Button
$btnInv.Location = New-Object System.Drawing.Point(50,130)
$btnInv.Size = New-Object System.Drawing.Size(280,40)
$btnInv.Text = "3. Registrar Número de Serie"
$btnInv.Add_Click({
    # Obtener el número de serie de la BIOS
    $serial = (Get-CimInstance Win32_BIOS).SerialNumber
    $hostname = $env:COMPUTERNAME
    
    # Ejemplo de envío a una API de inventario (como Snipe-IT o similar):
    # $body = @{ Serial = $serial; Name = $hostname } | ConvertTo-Json
    # Invoke-RestMethod -Uri "https://tu-inventario.com/api/devices" -Method Post -Body $body -ContentType "application/json"
    
    [System.Windows.Forms.MessageBox]::Show("Equipo $hostname registrado con S/N: $serial", "Inventario")
})
$form.Controls.Add($btnInv)

# --- BOTÓN 4: Validar y Cambiar Nombre de Usuario ---
$btnUser = New-Object System.Windows.Forms.Button
$btnUser.Location = New-Object System.Drawing.Point(50,180)
$btnUser.Size = New-Object System.Drawing.Size(280,40)
$btnUser.Text = "4. Validar formato Nombre.Apellido"
$btnUser.Add_Click({
    $currentUser = $env:USERNAME
    # Usamos una expresión regular para verificar si tiene el formato palabra.palabra
    if ($currentUser -notmatch "^[a-zA-Z]+\.[a-zA-Z]+$") {
        
        $msgBox = [System.Windows.Forms.MessageBox]::Show(
            "El usuario actual es '$currentUser' y no sigue el formato 'nombre.apellido'. ¿Deseas cambiarlo?",
            "Validación de Usuario",
            [System.Windows.Forms.MessageBoxButtons]::YesNo
        )
        
        if ($msgBox -eq 'Yes') {
            # Aquí podrías abrir otra ventana pequeña para pedir el nuevo nombre, o usar un input de consola.
            # Este es un ejemplo simplificado de cómo se aplicaría el cambio en un usuario local:
            # Rename-LocalUser -Name $currentUser -NewName "juan.perez"
            [System.Windows.Forms.MessageBox]::Show("Se ejecutaría el cambio de nombre. (Nota: el perfil de carpeta se mantiene igual).", "Aviso")
        }
    } else {
        [System.Windows.Forms.MessageBox]::Show("El usuario '$currentUser' ya tiene un formato correcto.", "OK")
    }
})
$form.Controls.Add($btnUser)

# Mostrar la ventana
$form.ShowDialog() | Out-Null