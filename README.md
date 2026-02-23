# WinOS tools

Various tools required to fix Windows OS problems.

## WSL Networking

In some instances, running `chrome.exe http://localhost` on
WinOS does not work. This is likely because the `chrome.exe`
residing in WinOS does not have access to the server running in
WSL.

We can solve this problem by using `netsh` utility to perform
port mapping. We map the ports on WinOS's ip-interface to WSL's
ip-interface.

Step-by-step guide:

1. In user's powershell: `cd id01.wsl-ports-mapping`
1. `wsl`
1. `bash step1.sh` (take note that your interface might not be `eth0`.
   find out what interface your computer is using `eth0`/`eth1`/`eth2`/etc.
   using `ifconfig` command)
1. `exit` # Exit WSL, go back to powershell.
1. Switch to admin's powershell: `cd #backtothisdirectory`
1. Change the `ip-address` variable inside the step2 script: `remote_ipadd='10.32.80.50'`
1. Run the script: `./step2.netsh.ports-mapping.ps1`
