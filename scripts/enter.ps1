# Open a shell in the image with the given folder (default: parent of eda-env) mounted at /work.
param([string]$Work = (Join-Path $PSScriptRoot "..\.."))
$Work = (Resolve-Path $Work).Path
docker run --rm -it -v "${Work}:/work" -w /work eda-env:latest bash
