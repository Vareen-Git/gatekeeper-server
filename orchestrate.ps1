param(
    [string]$action,
    [string]$env = "development"
)

function Error-Exit {
    param([string]$msg)
    Write-Error $msg
    exit 1
}

# Check Docker Compose command
$dockerComposeCmd = ""
if (Get-Command "docker" -ErrorAction SilentlyContinue) {
    $dockerComposeCmd = "docker compose"
} elseif (Get-Command "docker-compose" -ErrorAction SilentlyContinue) {
    $dockerComposeCmd = "docker-compose"
} else {
    Error-Exit "Error: Docker Compose not found. Please install Docker and Docker Compose."
}

# Validate action
$validActions = @("start", "stop", "restart", "remove")
if (-not $validActions.Contains($action)) {
    Error-Exit "Error: Invalid action specified. Use --action=start, stop, restart, or remove."
}

# Validate environment
if ($env -ne "development" -and $env -ne "production") {
    Error-Exit "Error: Invalid environment specified. Use --env=development or --env=production."
}

# Check .env file
$envFile = ".\.env"
if (-not (Test-Path $envFile)) {
    Error-Exit "Error: $envFile does not exist. Please create the required .env file."
}

# Perform the specified action
$env:DOCKER_TARGET = $env
switch ($action) {
    "start" {
        Write-Host "Starting Docker services in $env mode..."
        Invoke-Expression "$dockerComposeCmd up -d --build"
    }
    "stop" {
        Write-Host "Stopping Docker services..."
        Invoke-Expression "$dockerComposeCmd down"
    }
    "restart" {
        Write-Host "Restarting Docker services..."
        Invoke-Expression "$dockerComposeCmd down"
        Invoke-Expression "$dockerComposeCmd up -d --build"
    }
    "remove" {
        Write-Host "Removing Docker services, containers, and volumes..."
        Invoke-Expression "$dockerComposeCmd down --volumes --remove-orphans"
    }
    default {
        Error-Exit "Error: Invalid action specified."
    }
}