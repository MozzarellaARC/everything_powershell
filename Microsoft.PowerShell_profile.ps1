set-alias -name godot -value gd
set-alias -name godot-cli -value gdcli
set-alias -name imgto -value imageto
set-alias -name ff -value firefox
set-alias -name rapid -value rapidee
Set-Alias -Name flatten -Value Move-NestedFiles

# Load opener functions
. "$PSScriptRoot\scripts\OPwsh.ps1"

# Load Everything SDK wrapper
. "$PSScriptRoot\scripts\EPwsh.ps1"

# Load ImageTools functions
. "$PSScriptRoot\scripts\ImgPwsh.ps1"

# Auto cd to the foreground Windows Explorer folder
. "$PSScriptRoot\scripts\CdxPwsh.ps1"

# Load Environment Variable functions
. "$PSScriptRoot\scripts\EnvPwsh.ps1"

# Load Context Menu Override function
. "$PSScriptRoot\scripts\WinapiOverride.ps1"

# Initialize Headless Blender
. "$PSScriptRoot\scripts\InitPwsh.ps1"

# Batch Organization
. "$PSScriptRoot\scripts\Repwsh.ps1"

# Play Music
. "$PSScriptRoot\scripts\PlayPwsh.ps1"

# Recursively unpack archives
. "$PSScriptRoot\Scripts\RecurseUnpack.ps1"

# Load Flatten Nested Files function
. "$PSScriptRoot\Scripts\FlattenPwsh.ps1"
