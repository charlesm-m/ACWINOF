
$ErrorActionPreference = "Stop"

# ACWINOF - Configuración remota
$script:OfficeUrls = @(
    "https://raw.githubusercontent.com/charlesm-m/ACWINOF/main/office.exe",
    "https://raw.githubusercontent.com/charlesm-m/ACWINOF/main/ACWINOF/office.exe"
)

# Compatibilidad con descargas HTTPS
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Cargar componentes WPF
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

# Interfaz
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="ACWINOF"
        Height="570" Width="760"
        WindowStartupLocation="CenterScreen"
        ResizeMode="CanMinimize"
        Background="#050B18"
        Foreground="White"
        FontFamily="Segoe UI">

    <Window.Resources>
        <Style TargetType="Button" x:Key="DownloadButton">
            <Setter Property="Background" Value="#087BEE"/>
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="FontSize" Value="19"/>
            <Setter Property="FontWeight" Value="Bold"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Width" Value="300"/>
            <Setter Property="Height" Value="62"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}"
                                CornerRadius="13">
                            <ContentPresenter
                                HorizontalAlignment="Center"
                                VerticalAlignment="Center"/>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid>
        <Grid.Background>
            <RadialGradientBrush>
                <GradientStop Color="#142F61" Offset="0"/>
                <GradientStop Color="#050B18" Offset="1"/>
            </RadialGradientBrush>
        </Grid.Background>

        <Grid.RowDefinitions>
            <RowDefinition Height="75"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="55"/>
        </Grid.RowDefinitions>

        <Border Grid.Row="0"
                BorderBrush="#263B5B"
                BorderThickness="0,0,0,1">
            <Grid Margin="28,0">
                <TextBlock Text="◆  ACWINOF"
                           FontSize="20"
                           FontWeight="Bold"
                           VerticalAlignment="Center"
                           Foreground="#45B9FF"/>
                <TextBlock Text="MÓDULO 01"
                           HorizontalAlignment="Right"
                           VerticalAlignment="Center"
                           Foreground="#68B9FF"
                           FontSize="10"/>
            </Grid>
        </Border>

        <StackPanel Grid.Row="1"
                    VerticalAlignment="Center"
                    HorizontalAlignment="Center">

            <Border Width="105"
                    Height="105"
                    CornerRadius="25"
                    Background="#102B54"
                    BorderBrush="#168AFF"
                    BorderThickness="1"
                    Margin="0,0,0,25">
                <TextBlock Text="W"
                           FontSize="65"
                           FontWeight="Bold"
                           Foreground="#29B9FF"
                           HorizontalAlignment="Center"
                           VerticalAlignment="Center"/>
            </Border>

            <TextBlock Text="APLICACIONES"
                       Foreground="#65BAFF"
                       FontSize="11"
                       FontWeight="Bold"
                       HorizontalAlignment="Center"
                       Margin="0,0,0,10"/>

            <TextBlock Text="Oficina"
                       FontSize="43"
                       FontWeight="Bold"
                       HorizontalAlignment="Center"/>

            <TextBlock Text="Descarga y ejecuta la aplicación de Oficina."
                       Foreground="#9DAECB"
                       FontSize="14"
                       Margin="0,12,0,30"
                       HorizontalAlignment="Center"/>

            <Button Name="DownloadButton"
                    Style="{StaticResource DownloadButton}"
                    Content="↓    Descargar"/>

            <TextBlock Name="StatusText"
                       Text="●  Listo para descargar"
                       Foreground="#8FA9CA"
                       FontSize="12"
                       Margin="0,22,0,0"
                       HorizontalAlignment="Center"/>
        </StackPanel>

        <Border Grid.Row="2"
                BorderBrush="#263B5B"
                BorderThickness="0,1,0,0">
            <TextBlock Text="ACWINOF  •  TU CENTRO DE APLICACIONES"
                       Foreground="#667995"
                       FontSize="10"
                       HorizontalAlignment="Center"
                       VerticalAlignment="Center"/>
        </Border>
    </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

$button = $window.FindName("DownloadButton")
$status = $window.FindName("StatusText")

$button.Add_Click({

    $dialog = New-Object System.Windows.Forms.SaveFileDialog
    $dialog.Title = "Descargar Oficina"
    $dialog.FileName = "office.exe"
    $dialog.Filter = "Aplicación EXE (*.exe)|*.exe"

    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
        return
    }

    $button.IsEnabled = $false
    $status.Text = "Descargando aplicación..."

    try {
        $downloaded = $false
        $lastError = ""

        foreach ($url in $script:OfficeUrls) {
            try {
                Invoke-WebRequest -Uri $url `
                    -OutFile $dialog.FileName `
                    -UseBasicParsing `
                    -ErrorAction Stop

                if ((Test-Path $dialog.FileName) -and
                    (Get-Item $dialog.FileName).Length -gt 0) {
                    $downloaded = $true
                    break
                }
            }
            catch {
                $lastError = $_.Exception.Message
            }
        }

        if (-not $downloaded) {
            throw "No se pudo descargar office.exe. Comprueba que el archivo esté publicado en GitHub. $lastError"
        }

        $status.Text = "✓ Archivo descargado correctamente"

        [System.Windows.MessageBox]::Show(
            "Archivo guardado correctamente.",
            "ACWINOF",
            "OK",
            "Information"
        ) | Out-Null
    }
    catch {
        $status.Text = "Error durante la descarga"

        [System.Windows.MessageBox]::Show(
            $_.Exception.Message,
            "Error de ACWINOF",
            "OK",
            "Error"
        ) | Out-Null
    }
    finally {
        $button.IsEnabled = $true
    }
})

[void]$window.ShowDialog()
