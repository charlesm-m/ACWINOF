
$ErrorActionPreference = "Stop"

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="ACWINOF"
        Height="570"
        Width="760"
        WindowStartupLocation="CenterScreen"
        Background="#050B18"
        Foreground="White"
        FontFamily="Segoe UI">
    <Grid>
        <StackPanel VerticalAlignment="Center"
                    HorizontalAlignment="Center">
            <TextBlock Text="ACWINOF"
                       FontSize="42"
                       FontWeight="Bold"
                       Foreground="#45B9FF"
                       HorizontalAlignment="Center"/>
            <TextBlock Text="Oficina"
                       FontSize="28"
                       Margin="0,20"
                       HorizontalAlignment="Center"/>
            <Button Content="Ventana funcionando"
                    Width="260"
                    Height="55"
                    Background="#087BEB"
                    Foreground="White"
                    FontSize="17"/>
        </StackPanel>
    </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
[void]$window.ShowDialog()
