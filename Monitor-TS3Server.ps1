# Configuration
$logpath = "C:\Scripts\ts3server.txt"
$ts3dir = "C:\Program Files\teamspeak3-server_win64"
$ts3exe = Join-Path $ts3dir "ts3server.exe"
$port = 30033


function Write-Log {
    param([string]$message)
    $timestamp = Get-Date -Format "yy-MM-dd HH:mm"
    "$timestamp $message" | Out-File -FilePath $logPath -Append
}

function Start-TS3Server {
    Write-Log "Process is not running, starting.."
    Start-Process -FilePath $ts3exe -ArgumentList "license_accepted=1" -WorkingDirectory $ts3dir
}

# Check if ts3server is running
if (Get-Process ts3server -ErrorAction SilentlyContinue) { 
    Write-Log "Process ts3server is running"
    
    if ((Test-NetConnection -ComputerName localhost -Port $port -ErrorAction SilentlyContinue).TcpTestSucceeded -eq $false) {
        Write-Log "Unable to connect to localhost:$($port), Stopping ts3server process"
        while (Get-Process ts3server) {
            Stop-Process -Name "ts3server" -Force
        }
        Start-TS3Server
    }
} else {
    Start-TS3Server
}
