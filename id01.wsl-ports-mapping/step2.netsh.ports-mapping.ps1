#################### SECTION A ####################
# Run this using local user
# This script will extract your WSL ip-address
###################################################
$remote_ipadd = bash.exe -c "ifconfig eth0 | grep 'inet '"
$found = $remote_ipadd -match '\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}';
if( $found ){
$remote_ipadd = $matches[0];
} else{
Write-Output "The Script Exited, the ip address of WSL 2 cannot be found";
exit;
}
 
#################### SECTION B ####################
# Run this part using admin user
# This part will forward windows port to WSL port
# MAKE SURE YOU UPDATE THE remote_ipadd
###################################################
remote_ipadd='1.1.1.1'
#[Ports]
#All the ports you want to forward separated by coma
$ports=@(80,443,23501,27008);
# :23501 for PostgresDB port
# :27008 for MongoDB port
#[Static ip]
#You can change the addr to your ip config to listen to a specific address
$addr='0.0.0.0';
$ports_a = $ports -join ",";
#Remove Firewall Exception Rules
Invoke-Expression "Remove-NetFireWallRule -DisplayName 'WSL2-webhost-inbound' ";
Invoke-Expression "Remove-NetFireWallRule -DisplayName 'WSL2-webhost-outbound' ";
#adding Exception Rules for inbound and outbound Rules
Invoke-Expression "New-NetFireWallRule -DisplayName 'WSL2-webhost-outbound' -Direction Outbound -LocalPort $ports_a -Action Allow -Protocol TCP -Profile Private,Domain" ;
Invoke-Expression "New-NetFireWallRule -DisplayName 'WSL2-webhost-inbound' -Direction Inbound -LocalPort $ports_a -Action Allow -Protocol TCP -Profile Private,Domain";
for( $i = 0; $i -lt $ports.length; $i++ ){
$port = $ports[$i];
Invoke-Expression "netsh interface portproxy delete v4tov4 listenport=$port listenaddress=$addr";
Invoke-Expression "netsh interface portproxy add v4tov4 listenport=$port listenaddress=$addr connectport=$port connectaddress=$remote_ipadd";
}