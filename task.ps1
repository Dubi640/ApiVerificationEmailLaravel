param(
    [Parameter(Position=0)]
    [string]$Command
)

switch ($Command) {
    "serve" { php artisan serve }
    "up"    { php artisan serve }
    "test"  { php artisan test }
    "migrate" { php artisan migrate }
    "schedule" { php artisan schedule:work }
    "clean-db" { php artisan email:clean-verifications }
    default {
        Write-Host "Uso: .\task.ps1 {serve|test|migrate|schedule|clean-db}"
    }
}
