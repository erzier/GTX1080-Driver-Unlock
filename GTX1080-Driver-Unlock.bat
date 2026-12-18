@echo off
setlocal
set "GPU_GUI_FILE=%~f0"
powershell.exe -NoProfile -STA -Command "& { $p=$env:GPU_GUI_FILE; $id=[Security.Principal.WindowsIdentity]::GetCurrent(); $pr=New-Object Security.Principal.WindowsPrincipal($id); if(-not $pr.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){Start-Process -FilePath $p -Verb RunAs; return}; $s=[IO.File]::ReadAllText($p,[Text.Encoding]::UTF8); & ([scriptblock]::Create($s.Substring($s.LastIndexOf('# GUI_PAYLOAD')))) }"
exit /b %errorlevel%
# GUI_PAYLOAD
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'
$base = 'SYSTEM\CurrentControlSet\Control\Class\{4D36E968-E325-11CE-BFC1-08002BE10318}'
$names = @('SuppressClassList','SuppressClassList','RmDisableSec2','RmDisableSec2Load','RmDisableBsp','RmDisableBspLoad','RmDisableMsenc','RMNvdecUseAltUcodeImage','RmDisableDHKeyExchange')
$notes = @('抑制SEC2功能 <<<<<< 【推荐】','抑制解码功能','禁用SEC2功能（约等于 95A1）','禁用SEC2加载','禁用解码功能（约等于 C2B0）','禁用解码加载','禁用编码功能','使用备用 NVDEC 微码镜像','禁用 DH 密钥交换 <<<<<< 【推荐】')
$notesEn = @('Suppress SEC2 function <<<<<< [Recommended]','Suppress decoding function','Disable SEC2 function (approx. 95A1)','Disable SEC2 loading','Disable decoding function (approx. C2B0)','Disable decoding loading','Disable encoding function','Use alternate NVDEC microcode image','Disable DH key exchange <<<<<< [Recommended]')
$script:lang = if ([Globalization.CultureInfo]::CurrentUICulture.Name -in @('zh-CN','zh-SG','zh-Hans')) {'zh'} else {'en'}
$english = @{
    '搜索显卡型号'='GPU model'
    '重新搜索'='Search again'
    '选择显卡实例'='GPU instance'
    '备份注册表'='Back up registry'
    '强制修改'='Force changes'
    '应用修改'='Apply changes'
    '重新读取'='Reload'
    '只用 -- 95A1 / SEC2 -- 数值，可能导致系统崩溃！'='Using only -- 95A1 / SEC2 -- may cause a system crash!'
    '注册表项不存在'='Registry key does not exist'
    'SuppressClassList 类型异常，已停止修改'='Unexpected SuppressClassList type; changes stopped'
    '请输入关键词'='Enter search keywords'
    '找不到显卡驱动注册表目录'='GPU driver registry directory not found'
    '未找到匹配显卡，请先安装驱动，然后重新搜索。'='No matching GPU found. Install the driver and search again.'
    '注册表已被其他程序修改，请重新读取后再操作。'='The registry has been modified by another program. Reload before proceeding.'
    '备份失败，未修改注册表'='Backup failed; the registry was not modified'
    '未备份注册表'='Registry not backed up'
    '完成'='Completed'
    '操作失败'='Operation failed'
}
function UiText([string]$text) {
    if($script:lang -eq 'zh'){return $text}
    if($english.ContainsKey($text)){return $english[$text]}
    if($text -match '^驱动版本：(.*)    已读取当前配置$'){
        $version=$Matches[1]
        if($version -eq '未知'){$version='Unknown'}
        return ('Driver version: '+$version+'    Current configuration loaded')
    }
    if($text -match '^(.*) 类型异常，已停止修改$'){return ('Unexpected '+$Matches[1]+' type; changes stopped')}
    if($text -match '^备份：(.*)$'){return ('Backup: '+$Matches[1])}
    return $text
}
$script:infoText=''
function SetInfo([string]$text){
    $script:infoText=$text
    $info.Text=UiText $text
}
$f = New-Object Windows.Forms.Form
$f.Text = '锁驱1080显卡注册表解锁工具 -- Ver 0.61 -- 20261218'
$f.ClientSize = New-Object Drawing.Size(800,536)
$f.StartPosition = 'CenterScreen'
$f.FormBorderStyle = 'FixedDialog'
$f.MaximizeBox = $false
$f.Font = New-Object Drawing.Font('Microsoft YaHei UI',10)
function Control($type,$text,$x,$y,$w,$h) {
    $c = New-Object "Windows.Forms.$type"
    $c.Text=$text
    $c.SetBounds($x,$y,$w,$h)
    $f.Controls.Add($c)
    return $c
}
$searchLabel=Control Label '搜索显卡型号' 15 20 95 26
$q=Control TextBox 'NVIDIA + 1080' 115 17 490 28
$search=Control Button '重新搜索' 615 15 110 32
$gpuLabel=Control Label '选择显卡实例' 15 60 95 26
$combo=Control ComboBox '' 115 56 610 30
$combo.DropDownStyle='DropDownList'
$info=Control Label '' 15 94 710 42
$checks=@(); $fields=@(); $noteLabels=@()
for($i=0;$i -lt $names.Count;$i++){
    $y=140+32*$i
    $checks+=Control CheckBox $names[$i] 15 $y 295 28
    $v=if($i -eq 0){'95A1'}elseif($i -eq 1){'C2B0'}else{'1'}
    $t=Control TextBox $v 315 $y 95 26
    $t.ReadOnly=$true
    $fields+=$t
    $note=Control Label $notes[$i] 425 $y 360 28
    if($i -eq 0 -or $i -eq 8){$note.ForeColor=[Drawing.Color]::Green}
    $noteLabels+=$note
}
$warn=Control Label '' 15 433 770 42
$warn.ForeColor=[Drawing.Color]::Firebrick
$autoBackup=Control CheckBox '备份注册表' 15 486 145 34
$autoBackup.Checked=$false
$force=Control CheckBox '强制修改' 165 486 155 34
$force.Checked=$false
$langBox=Control ComboBox '' 330 489 92 30
$langBox.DropDownStyle='DropDownList'
[void]$langBox.Items.Add('English')
[void]$langBox.Items.Add('简体中文')
$langBox.SelectedIndex=if($script:lang -eq 'zh'){1}else{0}
$apply=Control Button '应用修改' 640 486 120 34
$refresh=Control Button '重新读取' 510 486 120 34
$script:loading=$false
$script:ready=$false
$script:original=@()
$script:tokens=@()
$script:snapshot=''
function Key($write=$false){
    [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($base+'\'+$combo.SelectedItem.Number,$write)
}
function Snapshot($k){
    $a=@()
    foreach($n in ($names | Select-Object -Unique)){
        if($k.GetValueNames() -contains $n){
            $a+=@($n,$k.GetValueKind($n).ToString(),$k.GetValue($n,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames))
        }
    }
    ConvertTo-Json -InputObject $a -Compress -Depth 5
}
function Validate {
    if($script:loading){return}
    if(!$script:ready){$apply.Enabled=$false;$warn.Text='';return}
    $sec=$checks[0].Checked -or $checks[2].Checked
    $bsp=$checks[1].Checked -or $checks[4].Checked -or $checks[5].Checked -or $checks[7].Checked -or $checks[8].Checked
    $added=$false; $changed=$false
    for($j=0;$j -lt $names.Count;$j++){
        if($checks[$j].Checked -ne $script:original[$j]){$changed=$true}
        if($j -ne 3 -and $checks[$j].Checked -and -not $script:original[$j]){$added=$true}
    }
    $bad=$sec -and -not $bsp
    $warn.Text=if($bad){UiText '只用 -- 95A1 / SEC2 -- 数值，可能导致系统崩溃！'}else{''}
    $apply.Enabled=$script:ready -and $changed -and (-not $bad -or $force.Checked)
}
function LoadValues {
    $script:loading=$true; $script:ready=$false; $apply.Enabled=$false
    try{
        foreach($c in $checks){$c.Checked=$false;$c.Enabled=$false}
        if($null -eq $combo.SelectedItem){return}
        $k=Key
        if(!$k){throw '注册表项不存在'}
        try{
            $script:snapshot=Snapshot $k
            $script:tokens=@()
            if($k.GetValueNames() -contains 'SuppressClassList'){
                if($k.GetValueKind('SuppressClassList') -ne 'String'){throw 'SuppressClassList 类型异常，已停止修改'}
                $script:tokens=@(([string]$k.GetValue('SuppressClassList')).Split(',') | ForEach-Object {$_.Trim()} | Where-Object {$_})
            }
            $checks[0].Checked=$script:tokens -contains '95A1'
            $checks[1].Checked=$script:tokens -contains 'C2B0'
            for($j=2;$j -lt $names.Count;$j++){
                if($k.GetValueNames() -contains $names[$j]){
                    if($k.GetValueKind($names[$j]) -ne 'DWord'){throw ($names[$j]+' 类型异常，已停止修改')}
                    $checks[$j].Checked=$k.GetValue($names[$j]) -eq 1
                }
            }
            $script:original=@($checks | ForEach-Object {$_.Checked})
            SetInfo ('驱动版本：'+$k.GetValue('DriverVersion','未知')+'    已读取当前配置')
            $script:ready=$true
            foreach($c in $checks){$c.Enabled=$true}
        }finally{$k.Close()}
    }catch{SetInfo $_.Exception.Message}
    finally{$script:loading=$false; Validate}
}
function Scan {
    $combo.Items.Clear()
    LoadValues
    try{
        $words=@($q.Text -split '[+\s]+' | Where-Object {$_})
        if(!$words.Count){SetInfo '请输入关键词';return}
        $root=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($base)
        if(!$root){throw '找不到显卡驱动注册表目录'}
        try{
            foreach($num in ($root.GetSubKeyNames() | Where-Object {$_ -match '^\d{4}$'} | Sort-Object)){
                $k=$root.OpenSubKey($num)
                if(!$k){continue}
                try{
                    foreach($field in @('Device Description','DriverDesc')){
                        $desc=[string]$k.GetValue($field,'')
                        $ok=$true
                        foreach($word in $words){if($desc.IndexOf($word,[StringComparison]::OrdinalIgnoreCase) -lt 0){$ok=$false;break}}
                        if($ok){
                            $item=New-Object PSObject -Property @{Number=$num;Display="$num - $desc"}
                            [void]$combo.Items.Add($item)
                            break
                        }
                    }
                }finally{$k.Close()}
            }
        }finally{$root.Close()}
        if($combo.Items.Count){$combo.SelectedIndex=0}else{SetInfo '未找到匹配显卡，请先安装驱动，然后重新搜索。'}
    }catch{SetInfo $_.Exception.Message}
}
$combo.DisplayMember='Display'
$combo.Add_SelectedIndexChanged({LoadValues})
$search.Add_Click({Scan})
$refresh.Add_Click({LoadValues})
foreach($c in $checks){$c.Add_CheckedChanged({Validate})}
$force.Add_CheckedChanged({Validate})
$apply.Add_Click({
    Validate
    if(!$apply.Enabled){return}
    $backup=$null
    try{
        $k=Key $true
        if(!$k){throw '注册表项不存在'}
        try{
            if((Snapshot $k) -cne $script:snapshot){throw '注册表已被其他程序修改，请重新读取后再操作。'}
            if($autoBackup.Checked){
                $dir=[IO.Path]::GetDirectoryName($env:GPU_GUI_FILE)
                $backup=Join-Path $dir ('NVIDIA_{0}_{1}.reg' -f $combo.SelectedItem.Number,(Get-Date -Format yyyyMMdd_HHmmss_fff))
                $target='HKLM\'+$base+'\'+$combo.SelectedItem.Number
                & reg.exe export $target $backup /y | Out-Null
                if($LASTEXITCODE -ne 0){throw '备份失败，未修改注册表'}
            }
            if($checks[0].Checked -ne $script:original[0] -or $checks[1].Checked -ne $script:original[1]){
                $tokens=@($script:tokens | Where-Object {$_ -notin @('95A1','C2B0')})
                if($checks[0].Checked){$tokens+='95A1'}
                if($checks[1].Checked){$tokens+='C2B0'}
                if($tokens.Count){$k.SetValue('SuppressClassList',($tokens -join ','),[Microsoft.Win32.RegistryValueKind]::String)}
                else{$k.DeleteValue('SuppressClassList',$false)}
            }
            for($j=2;$j -lt $names.Count;$j++){
                if($checks[$j].Checked -eq $script:original[$j]){continue}
                if($checks[$j].Checked){$k.SetValue($names[$j],1,[Microsoft.Win32.RegistryValueKind]::DWord)}
                else{$k.DeleteValue($names[$j],$false)}
            }
        }finally{$k.Close()}
        LoadValues
        $backupInfo=if($backup){"备份：$backup"}else{'未备份注册表'}
        $message=if($script:lang -eq 'zh'){"修改成功。请手动重启电脑。`n$backupInfo"}else{"Changes applied successfully. Restart the computer manually.`n$(UiText $backupInfo)"}
        [void][Windows.Forms.MessageBox]::Show($message,(UiText '完成'))
    }catch{
        $message=if($script:lang -eq 'zh'){($_.Exception.Message+"`n如已开始写入，可能存在部分修改。`n备份路径：$backup")}else{((UiText $_.Exception.Message)+"`nIf writing has started, some changes may have been applied.`nBackup path: $backup")}
        [void][Windows.Forms.MessageBox]::Show($message,(UiText '操作失败'))
        LoadValues
    }
})
function UpdateLanguage {
    $f.Text=if($script:lang -eq 'zh'){'锁驱1080显卡注册表解锁工具 -- Ver 0.61 -- 20261218'}else{'GTX 1080 Driver Unlock -- Ver 0.61 -- 20261218'}
    $searchLabel.Text=UiText '搜索显卡型号'
    $search.Text=UiText '重新搜索'
    $gpuLabel.Text=UiText '选择显卡实例'
    $autoBackup.Text=UiText '备份注册表'
    $force.Text=UiText '强制修改'
    $apply.Text=UiText '应用修改'
    $refresh.Text=UiText '重新读取'
    for($i=0;$i -lt $names.Count;$i++){
        $noteLabels[$i].Text=if($script:lang -eq 'zh'){$notes[$i]}else{$notesEn[$i]}
    }
    $info.Text=UiText $script:infoText
    Validate
}
$langBox.Add_SelectedIndexChanged({
    $script:lang=if($langBox.SelectedIndex -eq 1){'zh'}else{'en'}
    UpdateLanguage
})
UpdateLanguage
$f.Add_Shown({Scan})
[void]$f.ShowDialog()
