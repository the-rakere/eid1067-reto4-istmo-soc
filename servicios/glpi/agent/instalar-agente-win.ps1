Set-ItemProperty -Path "HKLM:\SOFTWARE\GLPI-Agent" -Name "server" -Value "http://10.10.10.20:8088/front/inventory.php"
Set-ItemProperty -Path "HKLM:\SOFTWARE\GLPI-Agent" -Name "tag" -Value "WIN-SRV22"
Restart-Service glpi-agent
& "C:\Program Files\GLPI-Agent\glpi-agent.bat" --force
