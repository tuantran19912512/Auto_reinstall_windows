# =====================================================================
#  WinAuto - handover.ps1
#  Màn hình "HỆ THỐNG ĐÃ SẴN SÀNG" — hiện 1 lần duy nhất ở lần đăng
#  nhập đầu tiên của Windows mới (sau Install cuối cùng).
# =====================================================================
param([string]$Mode = 'auto')
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms
$ErrorActionPreference = 'SilentlyContinue'

$logDir = 'C:\WinAuto\logs'
$logFile = $null
$okN = 0; $warnN = 0; $errN = 0; $result = $null
if ($Mode -eq 'ok') {
    $okN = 47; $warnN = 2; $errN = 0
    $result = [pscustomobject]@{ minutes = 38 }
}
elseif ($Mode -eq 'err') {
    $okN = 30; $warnN = 5; $errN = 3
    $result = [pscustomobject]@{ minutes = 41 }
}
else {
    $logFile = Get-ChildItem -LiteralPath $logDir -Filter 'postinstall-*.log' -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($logFile) {
        $lines = @(Get-Content -LiteralPath $logFile.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)
        $okN = @($lines | Where-Object { $_ -match '\[OK\s*\]' }).Count
        $warnN = @($lines | Where-Object { $_ -match '\[WARN\s*\]' }).Count
        $errN = @($lines | Where-Object { $_ -match '\[ERR\s*\]' }).Count
    }
    $resultFile = Join-Path $logDir 'postinstall-result.json'
    if (Test-Path -LiteralPath $resultFile) {
        try { $result = Get-Content -LiteralPath $resultFile -Raw -Encoding UTF8 | ConvertFrom-Json } catch { }
    }
}

$isBad = ($errN -gt 0)
$minutes = $(if ($result) { $result.minutes } else { '—' })
$when = $(if ($logFile) { $logFile.LastWriteTime.ToString('dd/MM/yyyy HH:mm') } else { (Get-Date).ToString('dd/MM/yyyy') })
$osInfo = ''
try {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    $osInfo = ($os.Caption -replace 'Microsoft\s*', '') + ' • Build ' + $os.BuildNumber
} catch { $osInfo = 'Windows' }

$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="WinAuto" WindowStyle="None" WindowState="Maximized"
        WindowStartupLocation="CenterScreen" ResizeMode="NoResize"
        Topmost="True" ShowInTaskbar="False" FontFamily="Segoe UI"
        Cursor="Hand">
  <Window.Resources>
    <SolidColorBrush x:Key="Blue" Color="#2563EB"/>
    <SolidColorBrush x:Key="BlueDark" Color="#1D4ED8"/>
    <SolidColorBrush x:Key="Green" Color="#15803D"/>
    <SolidColorBrush x:Key="Ink" Color="#16202C"/>
    <SolidColorBrush x:Key="Sub" Color="#6B7C8D"/>
    <SolidColorBrush x:Key="CardLine" Color="#E1E8F0"/>
  </Window.Resources>

  <Grid>
    <Grid.Background>
      <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
        <GradientStop Color="#0B1220" Offset="0"/>
        <GradientStop Color="#111B33" Offset="0.55"/>
        <GradientStop Color="#16243F" Offset="1"/>
      </LinearGradientBrush>
    </Grid.Background>

    <!-- Card -->
    <Border Width="560" Padding="34,28,34,26" CornerRadius="18" VerticalAlignment="Center" HorizontalAlignment="Center">
      <Border.Background><SolidColorBrush Color="#FFFFFF"/></Border.Background>
      <Border.Effect>
        <DropShadowEffect BlurRadius="60" ShadowDepth="0" Opacity="0.45"/>
      </Border.Effect>

      <Grid>
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <StackPanel Grid.Row="0" Orientation="Horizontal" Margin="0,0,0,10">
          <Border Width="54" Height="54" CornerRadius="14" Margin="0,0,14,0">
            <Border.Background>
              <SolidColorBrush Color="#E9F7EE"/>
            </Border.Background>
            <TextBlock x:Name="Icon" Text="&#xE73E;" FontFamily="Segoe MDL2 Assets"
                       FontSize="30" Foreground="#15803D"
                       HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <StackPanel VerticalAlignment="Center">
            <TextBlock x:Name="Title" Text="HỆ THỐNG ĐÃ SẴN SÀNG"
                       FontSize="26" FontWeight="Bold" Foreground="#16202C"/>
            <TextBlock x:Name="Sub" Text="Windows đã được cài đặt &amp; cấu hình tự động."
                       FontSize="12.5" Foreground="#6B7C8D" Margin="0,2,0,0"/>
          </StackPanel>
        </StackPanel>

        <Border Grid.Row="1" Height="1" Background="#E1E8F0" Margin="0,4,0,14"/>

        <StackPanel Grid.Row="2">
          <TextBlock x:Name="Li1" Text="✓ Driver, Wi-Fi và thiết bị đã khôi phục" FontSize="13" Foreground="#23303E" Margin="0,2,0,3"/>
          <TextBlock x:Name="Li2" Text="✓ Phần mềm đã cài, bloatware đã dọn" FontSize="13" Foreground="#23303E" Margin="0,2,0,3"/>
          <TextBlock x:Name="Li3" Text="✓ WinRE, font VNI, bộ gõ tiếng Việt đã cấu hình" FontSize="13" Foreground="#23303E" Margin="0,2,0,3"/>
          <TextBlock x:Name="Li4" Text="✓ Cấu hình bảo mật &amp; khởi động đã hoàn tất" FontSize="13" Foreground="#23303E" Margin="0,2,0,3"/>
        </StackPanel>

        <Border Grid.Row="3" Background="#F4F8FE" CornerRadius="10" Padding="12,8" Margin="0,10,0,0">
          <StackPanel>
            <TextBlock x:Name="SysLine" Text="PC-OFFICE  •  Windows 10 Pro" FontSize="13.5" FontWeight="SemiBold" Foreground="#2563EB"/>
            <TextBlock x:Name="StatLine" Text="Xong lúc ...   •   N bước hoàn tất   •   0 lỗi" FontSize="11" Foreground="#8797A8" Margin="0,2,0,0"/>
          </StackPanel>
        </Border>

        <TextBlock Grid.Row="4" Text="Mọi cấu hình đã được lưu. Bạn có thể bắt đầu sử dụng ngay."
                   FontSize="11.5" Foreground="#8797A8" Margin="2,12,0,0" TextWrapping="Wrap"/>

        <Button x:Name="BtnOk" Grid.Row="5" Content="BẮT ĐẦU SỬ DỤNG"
                FontSize="15" FontWeight="SemiBold" Foreground="White"
                Padding="0,14" Margin="0,16,0,0" Cursor="Hand"
                BorderThickness="0" Focusable="False">
          <Button.Background>
            <SolidColorBrush Color="#2563EB"/>
          </Button.Background>
          <Button.Triggers>
            <EventTrigger RoutedEvent="Button.MouseEnter"><BeginStoryboard><Storyboard><ColorAnimation Storyboard.TargetName="BtnOk" Storyboard.TargetProperty="(Button.Background).(SolidColorBrush.Color)" To="#1D4ED8" Duration="0:0:0.15"/></Storyboard></BeginStoryboard></EventTrigger>
            <EventTrigger RoutedEvent="Button.MouseLeave"><BeginStoryboard><Storyboard><ColorAnimation Storyboard.TargetName="BtnOk" Storyboard.TargetProperty="(Button.Background).(SolidColorBrush.Color)" To="#2563EB" Duration="0:0:0.15"/></Storyboard></BeginStoryboard></EventTrigger>
          </Button.Triggers>
        </Button>

        <TextBlock Grid.Row="6" x:Name="Foot" Text="WinAuto — hoàn tất tự động"
                   FontSize="10" Foreground="#A9B7C9" HorizontalAlignment="Center" Margin="0,10,0,0"/>
      </Grid>
    </Border>
  </Grid>
</Window>
'@

try {
    [xml]$xml = $xaml
    $reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
    $win = [System.Windows.Markup.XamlReader]::Load($reader)

    $tb = { param($name) $win.FindName($name) }
    $icon = & $tb 'Icon'; $title = & $tb 'Title'; $sub = & $tb 'Sub'
    $li1 = & $tb 'Li1'; $li2 = & $tb 'Li2'; $li3 = & $tb 'Li3'; $li4 = & $tb 'Li4'
    $sys = & $tb 'SysLine'; $stat = & $tb 'StatLine'; $foot = & $tb 'Foot'; $btn = & $tb 'BtnOk'

    if ($isBad) {
        $icon.Text = [char]0xEA39  # WarningMDL2? use \u26A0-ish via Segoe MDL2 '!' glyph E783? keep simple: '!'
        $icon.Text = '!'
        $icon.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#B91C1C')
        $icon.FontFamily = New-Object System.Windows.Media.FontFamily('Segoe UI')
        $icon.FontSize = 34
        $title.Text = 'CÀI ĐẶT CHƯA HOÀN TẤT'
        $sub.Text = 'Có ' + $errN + ' lỗi trong quá trình cài đặt tự động.'
        $li1.Text = '✕ Vui lòng liên hệ kỹ thuật viên của bạn'
        $li1.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#B91C1C')
        $li2.Text = 'Log chi tiết: C:\WinAuto\logs\postinstall-*.log'
        $li2.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#6B7C8D')
        $li3.Text = 'Nút "WinAuto - Nhật ký cài đặt" trên Desktop có đầy đủ thông tin'
        $li3.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#6B7C8D')
        $li4.Visibility = 'Collapsed'
        $btn.Content = 'ĐÃ HIỂU'
        $stat.Text = ('Xong lúc ' + $when + '  •  ' + $okN + ' mục OK  •  ' + $warnN + ' cảnh báo  •  ' + $errN + ' LỖI')
    } else {
        $stat.Text = ('Xong lúc ' + $when + '  •  ' + $okN + ' mục OK  •  ' + $warnN + ' cảnh báo  •  0 lỗi')
        $sys.Text = ($env:COMPUTERNAME + '  •  ' + $osInfo)
    }

    $win.Add_KeyDown({
        param($s, $e)
        if ($e.Key -eq 'Escape' -or $e.Key -eq 'Enter' -or $e.Key -eq 'Space') { $s.Close() }
    })
    $btn.Add_Click({ $win.Close() })

    [void]$win.ShowDialog()
} catch {
    # Nếu WPF fail: hiện MessageBox đơn giản
    $msg = $(if ($isBad) { 'CÀI ĐẶT CHƯA HOÀN TẤT — vui lòng liên hệ kỹ thuật (' + $errN + ' lỗi).' } else { 'HỆ THỐNG ĐÃ SẴN SÀNG.' })
    [void][System.Windows.Forms.MessageBox]::Show($msg, 'WinAuto')
}
