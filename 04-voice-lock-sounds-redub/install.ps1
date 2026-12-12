# Installs everything the 04 voice workflows need into an existing ComfyUI: 6 custom node packs (at the versions
# the tutorial was made with), the 2 node packs in this folder, 9 model files (~43.6 GB) and the input files.
# Run it with install.bat (double-click). Nothing is downloaded before you answer Y.
# Missing Python packages get their own Y/N question and go into a separate folder (h3_voice_python_packages,
# next to ComfyUI): nothing already installed in ComfyUI's Python is changed, upgraded or removed.
#
#   install.bat                         asks for your ComfyUI folder
#   install.bat "D:\ComfyUI"            uses that folder
#   install.bat "D:\ComfyUI" -Yes       no questions (for scripts)
param(
    [string]$ComfyPath = "",
    [string]$Python = "",
    [switch]$Yes
)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Log = Join-Path $Here "install.log"
"=== $(Get-Date -Format s) install started" | Out-File $Log -Encoding utf8

function Say($text, $color = "Gray") { Write-Host $text -ForegroundColor $color; $text | Out-File $Log -Append -Encoding utf8 }
function Ask($question) {
    Write-Host $question -NoNewline -ForegroundColor Yellow
    $a = [Console]::In.ReadLine()
    if ($null -eq $a) { $a = "" }
    $a.Trim().Trim('"')
}
function Fail($text) { Say "ERROR: $text" Red; Say "Nothing else was changed. The full log is in $Log" Red; exit 1 }

# ---------------------------------------------------------------- what gets installed
$Nodes = @(
    @{ Name = "ComfyUI-MiniMax-H3-Turbo";    Repo = "Larryvrh/ComfyUI-MiniMax-H3-Turbo";     Commit = "4274783a23afcfdbea3b4876cb79effd6c510785"; For = "Turbo v4 LoRA loader" },
    @{ Name = "comfyui-minimax-h3-audio-T8"; Repo = "T8mars/comfyui-minimax-h3-audio-T8";    Commit = "3a23f333537d9a715aad7ce79af8d9ec891d9ad8"; For = "Dual-Clock sampler, Timed Audio Bed Lock" },
    @{ Name = "ComfyUI-H3-FaceRefine";       Repo = "Carasibana/ComfyUI-H3-FaceRefine";      Commit = "d8521d14fe0d721d80cd9417fff5a559cbc21aba"; For = "Face Track Crop, Face Stitch (lessons 3, 4)" },
    @{ Name = "ComfyUI-MelBandRoFormer";     Repo = "kijai/ComfyUI-MelBandRoFormer";         Commit = "92c86854e6654f4aacc97484471af95c98ea16d4"; For = "voice / background split" },
    @{ Name = "ComfyUI-VideoHelperSuite";    Repo = "Kosinkadink/ComfyUI-VideoHelperSuite";  Commit = "4d907bee61e92c2e65af3bd6383a4e4d356126d1"; For = "Load Video (lessons 3, 4)" },
    @{ Name = "MaskVidExperiments";          Repo = "drozbay/MaskVidExperiments";            Commit = "c32ed8c17e6fe892a174ebf25fe98b1317de97fb"; For = "Mask Cleanup, Mask To Latent Space (lessons 3, 4)" }
)
$LocalNodes = @("ComfyUI-H3-Voice-Tools", "ComfyUI-H3-NativeAudioLock")
# Python packages the node packs need (their requirements.txt), and the module each one is imported as.
$ReqPacks = @("ComfyUI-H3-FaceRefine", "ComfyUI-MelBandRoFormer", "ComfyUI-VideoHelperSuite")
$ImportOf = @{ "ultralytics" = "ultralytics"; "scipy" = "scipy"; "insightface" = "insightface"; "scenedetect" = "scenedetect";
               "rotary_embedding_torch" = "rotary_embedding_torch"; "einops" = "einops"; "opencv-python" = "cv2"; "imageio-ffmpeg" = "imageio_ffmpeg" }
$PkgDirName = "h3_voice_python_packages"
$PthName = "h3_voice_python_packages.pth"
$HF = "https://huggingface.co"
$Models = @(
    @{ File = "Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors"; Dir = "diffusion_models"; Size = 20967647456; Url = "$HF/WarmBloodAban/Minimax-h3_Singularity/resolve/main/Minimax-h3_Singularity_ref2va_Pruned_v1.3_int8.safetensors" },
    @{ File = "qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors";             Dir = "text_encoders";    Size = 15687142551; Url = "$HF/Comfy-Org/MiniMax-H3/resolve/main/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors" },
    @{ File = "minimax_h3_video_vae_int8_convrot.safetensors";            Dir = "vae";              Size = 3171670912;  Url = "$HF/Kijai/MiniMax-H3-experimental/resolve/main/minimax_h3_video_vae_int8_convrot.safetensors" },
    @{ File = "sam3.1_multiplex_fp16.safetensors";                        Dir = "checkpoints";      Size = 1745546848;  Url = "$HF/Comfy-Org/sam3.1/resolve/main/checkpoints/sam3.1_multiplex_fp16.safetensors" },
    @{ File = "minimax_h3_turbo_v4_step600_ema.safetensors";              Dir = "loras";            Size = 779849816;   Url = "$HF/larryvrh/MiniMax-H3-Turbo-Lora/resolve/main/minimax_h3_turbo_v4_step600_ema.safetensors" },
    @{ File = "minimax_h3_audio_vae_fp32.safetensors";                    Dir = "vae";              Size = 605254808;   Url = "$HF/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_audio_vae_fp32.safetensors" },
    @{ File = "MelBandRoformer_fp16.safetensors";                         Dir = "diffusion_models"; Size = 456479072;   Url = "$HF/Kijai/MelBandRoFormer_comfy/resolve/main/MelBandRoformer_fp16.safetensors" },
    @{ File = "h3-realism-people-t2v-i2v-r2v.safetensors";                Dir = "loras";            Size = 131229656;   Url = "$HF/fal/MiniMax-H3-Realism-People-LoRA/resolve/main/h3-realism-people-t2v-i2v-r2v.safetensors" },
    @{ File = "face_yolov8m.pt";                                          Dir = "ultralytics\bbox"; Size = 52026019;    Url = "$HF/Bingsu/adetailer/resolve/main/face_yolov8m.pt" }
)

Write-Host ""
Say "Voice lock, sounds and redub (MiniMax H3) - installer" Cyan
Say "--------------------------------------------------------" Cyan
Write-Host ""
Say "THIS INSTALLS NEW CUSTOM NODES AND NEW PYTHON PACKAGES. SO NOTHING CAN BREAK IN THE COMFYUI YOU USE" Yellow
Say "EVERY DAY, USE A SEPARATE COMFYUI WITH ITS OWN VENV FOR THIS TUTORIAL: AFTER YOU PICK YOUR COMFYUI FOLDER," Yellow
Say "THIS INSTALLER OFFERS TO MAKE THAT COPY FOR YOU. Nothing is downloaded or changed before you answer Y." Yellow
Write-Host ""

# ---------------------------------------------------------------- find ComfyUI
function Resolve-Comfy($p) {
    if (-not $p -or -not (Test-Path -LiteralPath $p)) { return $null }
    $p = (Resolve-Path -LiteralPath $p).Path
    # The folder with custom_nodes + models: ComfyUI itself, or the ComfyUI folder inside the portable build,
    # or the base folder of the ComfyUI desktop app.
    foreach ($c in @($p, (Join-Path $p "ComfyUI"))) {
        if ((Test-Path (Join-Path $c "custom_nodes")) -and ((Test-Path (Join-Path $c "models")) -or (Test-Path (Join-Path $c "run_comfyui_h3voice.bat")))) { return $c }
    }
    return $null
}
$Comfy = Resolve-Comfy $ComfyPath
while (-not $Comfy) {
    if ($ComfyPath) { Say "Not a ComfyUI folder (no custom_nodes + models inside): $ComfyPath" Red }
    if ($Yes) { Fail "pass the ComfyUI folder as the first argument" }
    $ComfyPath = Ask "Drag your ComfyUI folder here (the one with custom_nodes and models) and press Enter: "
    if (-not $ComfyPath) { Fail "no folder given" }
    $Comfy = Resolve-Comfy $ComfyPath
}
Say "ComfyUI folder: $Comfy"

# ComfyUI version: the MiniMax H3 and SAM 3 nodes these workflows use are built into ComfyUI 0.45.
$verFile = Join-Path $Comfy "comfyui_version.py"
$ver = $null
if (Test-Path $verFile) { $m = Select-String -Path $verFile -Pattern '__version__\s*=\s*"([0-9.]+)"'; if ($m) { $ver = $m.Matches[0].Groups[1].Value } }
if ($ver) {
    Say "ComfyUI version: $ver"
    $v3 = ((@($ver.Split(".")) + @("0", "0", "0"))[0..2]) -join "."
    if ([version]$v3 -lt [version]"0.45.0") {
        Say "These workflows were made on ComfyUI 0.45.6 and need its built-in MiniMax H3 and SAM 3 nodes. Update ComfyUI first." Yellow
        if (-not $Yes -and (Ask "Continue anyway? [y/N] ") -notmatch '^(y|yes)$') { Fail "stopped: ComfyUI $ver is older than 0.45" }
    }
} else { Say "ComfyUI version: unknown (desktop app?). These workflows need ComfyUI 0.45 or newer." Yellow }

# ---------------------------------------------------------------- find ComfyUI's Python
$pyCandidates = @()
if ($Python) { $pyCandidates += $Python }
$pyCandidates += @((Join-Path (Split-Path $Comfy -Parent) "python_embeded\python.exe"),
                   (Join-Path $Comfy ".venv\Scripts\python.exe"), (Join-Path $Comfy "venv\Scripts\python.exe"),
                   (Join-Path (Split-Path $Comfy -Parent) ".venv\Scripts\python.exe"), (Join-Path (Split-Path $Comfy -Parent) "venv\Scripts\python.exe"))
$Py = $pyCandidates | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
while (-not $Py) {
    if ($Yes) { Fail "could not find ComfyUI's python.exe; pass it with -Python" }
    $p = Ask "Could not find the Python that runs ComfyUI. Drag its python.exe here (Enter = skip the Python packages): "
    if (-not $p) { $Py = "skip"; break }
    if (Test-Path -LiteralPath $p) { $Py = $p }
}
if ($Py -ne "skip") { Say "ComfyUI's Python: $Py" }

# ---------------------------------------------------------------- optional: a separate copy with its own venv
# The copy gets this ComfyUI's program files (not its models, custom nodes, inputs, outputs or user settings), a new venv
# with the same Python version, the same PyTorch build and ComfyUI's own requirements. It reads its models from this
# ComfyUI's models folder (--models-directory in its start file), so nothing large is copied. Everything below then
# installs into the copy, and the ComfyUI you have is not touched at all.
$ModelsDir = Join-Path $Comfy "models"
$Copied = $false
$CopyName = (Split-Path $Comfy -Leaf) + "-h3voice"
$CopyDir = Join-Path (Split-Path $Comfy -Parent) $CopyName
$StartBat = Join-Path $CopyDir "run_comfyui_h3voice.bat"
function Run-Show([string]$exe, [string[]]$argv) {
    # runs a native command, shows its last line live-ish and logs everything
    $ErrorActionPreference = "Continue"
    & $exe @argv 2>&1 | ForEach-Object { "$_" } | Tee-Object -FilePath $Log -Append | Where-Object { $_ -match '^Successfully|^ERROR|error:' } | ForEach-Object { Say "    $_" }
    $c = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    return $c
}
$given = Join-Path $Comfy "run_comfyui_h3voice.bat"
if (Test-Path -LiteralPath $given) {
    # Pointed straight at a copy made before: its models live where its start file says.
    $m = Select-String -LiteralPath $given -Pattern '--models-directory "([^"]+)"'
    if ($m) { $ModelsDir = $m.Matches[0].Groups[1].Value }
    $Py = Join-Path $Comfy "venv\Scripts\python.exe"; $Copied = $true; $StartBat = $given
    Say "This is the separate tutorial copy; models are shared from $ModelsDir" Cyan
} elseif (Test-Path -LiteralPath (Join-Path $CopyDir "venv\Scripts\python.exe")) {
    Write-Host ""
    Say "Found the separate tutorial copy made before: $CopyDir" Cyan
    $use = $true
    if (-not $Yes) { $use = (Ask "Install into that copy (recommended)? [Y/N] ") -match '^(y|yes)$' }
    if ($use) { $Comfy = $CopyDir; $Py = Join-Path $CopyDir "venv\Scripts\python.exe"; $Copied = $true }
} elseif ($Py -ne "skip" -and (Test-Path (Join-Path $Comfy "main.py"))) {
    $ErrorActionPreference = "Continue"
    $pyVer = (& $Py -s -c "import sys; print('%d.%d' % sys.version_info[:2])" 2>$null | Select-Object -Last 1)
    $tv = @(& $Py -s -c "import importlib.metadata as m`nfor p in ('torch', 'torchvision', 'torchaudio'):`n    try: print(p + '==' + m.version(p))`n    except Exception: pass" 2>$null)
    $ErrorActionPreference = "Stop"
    $torchLine = $tv | Where-Object { $_ -like "torch==*" } | Select-Object -First 1
    if ($pyVer -and $torchLine) {
        $local = if ($torchLine -match '\+(\w+)$') { $Matches[1] } else { "" }
        $index = if ($local -match '^(cu\d+|cpu|rocm[\d.]+|xpu)$') { "https://download.pytorch.org/whl/$local" } else { "" }
        $torchPkgs = @($tv | ForEach-Object { $_ -replace '\+\w+$', '' })
        Write-Host ""
        Say "RECOMMENDED: a separate copy of this ComfyUI with its own venv, so nothing can break in this one." Cyan
        Say "  New folder:   $CopyDir"
        Say "  It copies:    ComfyUI's program files only (no models, custom nodes, inputs, outputs or settings)"
        Say "  New venv:     Python $pyVer, $($torchPkgs -join ' ')$(if ($local) { " ($local build)" }), ComfyUI's requirements"
        Say "                (about 3 GB of downloads for PyTorch)"
        Say "  Models:       shared from $ModelsDir (not copied; the tutorial's models are downloaded there)"
        Say "  Start it with run_comfyui_h3voice.bat in the new folder (port 8189, so both can run)."
        $mk = $true
        if (-not $Yes) { $mk = (Ask "Make the separate copy and install the tutorial into it? [Y/N] ") -match '^(y|yes)$' }
        if ($mk) {
            "separate copy: yes" | Out-File $Log -Append -Encoding utf8
            # A Python to make the venv: the py launcher's Python $pyVer, else ComfyUI's own Python (works unless portable).
            $base = $null
            if (Get-Command py -ErrorAction SilentlyContinue) {
                $ErrorActionPreference = "Continue"; & py "-$pyVer" -c "pass" *> $null; $okPy = ($LASTEXITCODE -eq 0); $ErrorActionPreference = "Stop"
                if ($okPy) { $base = @("py", "-$pyVer") }
            }
            if (-not $base -and $Py -notmatch 'python_embeded') { $base = @($Py) }
            if (-not $base) { Fail "making a venv needs Python $pyVer from python.org (the portable build's Python cannot make one). Install it, then run the installer again." }
            Say "  Copying ComfyUI's program files to $CopyDir"
            $xd = @("models", "custom_nodes", "input", "output", "temp", "user", "venv", ".venv", ".git", "__pycache__") | ForEach-Object { Join-Path $Comfy $_ }
            $ErrorActionPreference = "Continue"
            & robocopy $Comfy $CopyDir /E /XD @xd /XF "*.pyc" /NFL /NDL /NJH /NJS /NP /R:1 /W:1 | Out-File $Log -Append -Encoding utf8
            $rc = $LASTEXITCODE
            $ErrorActionPreference = "Stop"
            if ($rc -ge 8) { Fail "copying ComfyUI failed (robocopy code $rc)" }
            New-Item -ItemType Directory -Force (Join-Path $CopyDir "custom_nodes"), (Join-Path $CopyDir "input") | Out-Null
            Say "  Making the venv (Python $pyVer)"
            $vexe = $base[0]; $vargs = @($base | Select-Object -Skip 1) + @("-m", "venv", (Join-Path $CopyDir "venv"))
            if ((Run-Show $vexe $vargs) -ne 0) { Fail "could not make the venv (see $Log)" }
            $NewPy = Join-Path $CopyDir "venv\Scripts\python.exe"
            Say "  Installing $($torchPkgs -join ' ') (this takes a while)"
            $targs = @("-m", "pip", "install", "--disable-pip-version-check") + $torchPkgs
            if ($index) { $targs += @("--index-url", $index) }
            if ((Run-Show $NewPy $targs) -ne 0) { Fail "could not install PyTorch into the copy's venv (see $Log)" }
            Say "  Installing ComfyUI's requirements"
            if ((Run-Show $NewPy @("-m", "pip", "install", "--disable-pip-version-check", "-r", (Join-Path $CopyDir "requirements.txt"))) -ne 0) { Fail "could not install ComfyUI's requirements into the copy's venv (see $Log)" }
            $bat = "@echo off`r`nrem The separate ComfyUI for the H3 voice tutorial: its own venv, models shared from the original ComfyUI.`r`n" +
                   "cd /d `"%~dp0`"`r`nvenv\Scripts\python.exe main.py --models-directory `"$ModelsDir`" --port 8189 " +
                   "--reserve-vram 0.9 --enable-dynamic-vram --async-offload 2 %*`r`npause`r`n"
            [IO.File]::WriteAllText($StartBat, $bat, (New-Object Text.ASCIIEncoding))
            Say "  The copy is ready: $CopyDir" Green
            $Comfy = $CopyDir; $Py = $NewPy; $Copied = $true
        }
    } else { Say "Could not read the Python or PyTorch version of this ComfyUI, so no separate copy is offered." Yellow }
} elseif (-not (Test-Path (Join-Path $Comfy "main.py"))) {
    Say "This ComfyUI cannot be copied (ComfyUI desktop app?). For a separate one, see README.md, 'A separate ComfyUI for this tutorial'." Yellow
}

# ---------------------------------------------------------------- the plan
$todoNodes = $Nodes | Where-Object { -not (Test-Path (Join-Path $Comfy "custom_nodes\$($_.Name)")) }
$haveNodes = $Nodes | Where-Object { Test-Path (Join-Path $Comfy "custom_nodes\$($_.Name)") }
$todoModels = @(); $haveModels = @()
foreach ($m in $Models) {
    $dest = Join-Path $ModelsDir "$($m.Dir)\$($m.File)"
    if ((Test-Path -LiteralPath $dest) -and (Get-Item -LiteralPath $dest).Length -eq $m.Size) { $haveModels += $m } else { $todoModels += $m }
}
[double]$needBytes = 0
foreach ($m in $todoModels) { $needBytes += $m.Size }
$drive = (Get-Item $Comfy).PSDrive
$freeBytes = if ($drive) { $drive.Free } else { $null }

Write-Host ""
Say "This will install:" Cyan
Say "  Custom node packs from GitHub (the exact versions the tutorial was made with):"
foreach ($n in $Nodes) {
    $state = if ($haveNodes -contains $n) { "already there, left as is" } else { "download" }
    Say ("    {0,-30} {1,-48} [{2}]" -f $n.Name, $n.For, $state)
}
Say "  Custom node packs from this folder (copied, replacing older copies):"
foreach ($n in $LocalNodes) { Say "    $n" }
Say "  Python packages: checked after the node packs. If any are missing you get a separate Y/N question first;"
Say "    they go into their own folder ($PkgDirName) and NOTHING ALREADY INSTALLED IS CHANGED"
Say "  Models from Hugging Face:"
foreach ($m in $Models) {
    $state = if ($haveModels -contains $m) { "already there" } else { "download" }
    Say ("    {0,-60} {1,7:N2} GB  models\{2,-17} [{3}]" -f $m.File, ($m.Size / 1e9), $m.Dir, $state)
}
if ($Copied) { Say "  (models go to $ModelsDir, which the copy shares)"
}
Say "  The input files (pictures, voices, clips) into ComfyUI\input, and the 5 workflows into your workflow list"
Write-Host ""
Say ("Download size: {0:N1} GB of models (+ ~50 MB of node packs)." -f ($needBytes / 1e9)) Cyan
if ($freeBytes -ne $null) {
    Say ("Free space on {0}: {1:N1} GB" -f $drive.Root, ($freeBytes / 1e9))
    if ($freeBytes -lt $needBytes + 2e9) { Say "Not enough free space for the models." Red; if (-not $Yes) { Fail "free up space and run the installer again" } }
}
Write-Host ""
if (-not $Yes) {
    $a = Ask "Download and install the node packs, models and inputs listed above? [Y/N] "
    if ($a -notmatch '^(y|yes)$') { Say "Nothing was downloaded or changed." Yellow; exit 0 }
}
"answer: yes" | Out-File $Log -Append -Encoding utf8

# ---------------------------------------------------------------- 1. node packs
$curl = Join-Path $env:SystemRoot "System32\curl.exe"
if (-not (Test-Path $curl)) { Fail "curl.exe not found (Windows 10 1803 or newer has it)" }
$tmp = Join-Path $env:TEMP ("h3_voice_install_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $tmp | Out-Null

Write-Host ""
Say "[1/4] Custom node packs" Cyan
foreach ($n in $todoNodes) {
    $zip = Join-Path $tmp "$($n.Name).zip"
    $url = "https://codeload.github.com/$($n.Repo)/zip/$($n.Commit)"
    Say "  $($n.Name) <- github.com/$($n.Repo) @ $($n.Commit.Substring(0, 7))"
    & $curl -L --fail --silent --show-error --retry 3 -o $zip $url
    if ($LASTEXITCODE -ne 0) { Fail "download failed: $url" }
    $ex = Join-Path $tmp $n.Name
    Expand-Archive -LiteralPath $zip -DestinationPath $ex -Force
    $inner = Get-ChildItem -LiteralPath $ex -Directory | Select-Object -First 1
    Move-Item -LiteralPath $inner.FullName -Destination (Join-Path $Comfy "custom_nodes\$($n.Name)")
}
foreach ($n in $haveNodes) { Say "  $($n.Name): already there, left as is" }
foreach ($n in $LocalNodes) {
    $dest = Join-Path $Comfy "custom_nodes\$n"
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force }
    Copy-Item -LiteralPath (Join-Path $Here $n) -Destination $dest -Recurse
    Get-ChildItem -LiteralPath $dest -Recurse -Directory -Filter "__pycache__" | Remove-Item -Recurse -Force
    Say "  $n <- this folder"
}

# ---------------------------------------------------------------- 2. Python packages
# ComfyUI can only import packages from the Python it runs with, so a separate venv would not be seen by it. Instead the
# missing packages go into their own folder next to ComfyUI, and one small .pth file in ComfyUI's site-packages adds that
# folder at the END of the search path: whatever is already installed is found first and is never replaced, upgraded or
# removed. The versions of everything already installed are pinned while resolving, so only missing packages are added.
# To undo it: delete the folder and the .pth file (both are printed below and written to install.log).
Write-Host ""
Say "[2/4] Python packages" Cyan
$ErrorActionPreference = "Continue"   # pip and uv write notices to stderr; PowerShell 5.1 would stop on them
function Run-Native([string]$exe, [string[]]$argv) {
    $script:NativeOut = @(& $exe @argv 2>&1 | ForEach-Object { "$_" })
    $script:NativeOut | ForEach-Object { "    $_" } | Out-File $Log -Append -Encoding utf8
    return $LASTEXITCODE
}
$tool = $null
if ($Py -ne "skip") {
    if ((Run-Native $Py @("-s", "-m", "pip", "--version")) -eq 0) { $tool = "pip" }
    elseif (Get-Command uv -ErrorAction SilentlyContinue) { $tool = "uv" }
}
if (-not $tool) {
    $ErrorActionPreference = "Stop"
    if ($Py -eq "skip") { Say "  Skipped: no Python given." Yellow }
    else { Say "  Skipped: ComfyUI's Python has no pip and uv is not installed (ComfyUI desktop app? Use its Manager)." Yellow }
    Say "  The packs FaceRefine, MelBandRoFormer and VideoHelperSuite need the packages in their requirements.txt." Yellow
} else {
    $PkgDir = Join-Path (Split-Path $Comfy -Parent) $PkgDirName
    $req = Join-Path $tmp "requirements.txt"; $con = Join-Path $tmp "constraints.txt"
    ($ReqPacks | ForEach-Object { $f = Join-Path $Comfy "custom_nodes\$_\requirements.txt"; if (Test-Path $f) { Get-Content $f } }) |
        Where-Object { $_.Trim() -and -not $_.Trim().StartsWith("#") } | Set-Content $req -Encoding ascii
    # Pin every package that is already installed to its current version.
    if ($tool -eq "pip") { $code = Run-Native $Py @("-s", "-m", "pip", "list", "--format=freeze", "--disable-pip-version-check") }
    else { $code = Run-Native "uv" @("pip", "freeze", "--python", $Py) }
    if ($code -ne 0) { $ErrorActionPreference = "Stop"; Fail "could not list ComfyUI's Python packages (see $Log)" }
    [IO.File]::WriteAllLines($con, [string[]]@($NativeOut | Where-Object { $_ -match '^[A-Za-z0-9_.\-]+==\S+$' }))
    # Work out what is missing, without installing anything.
    $missing = @()
    if ($tool -eq "pip") {
        $report = Join-Path $tmp "report.json"
        $code = Run-Native $Py @("-s", "-m", "pip", "install", "--dry-run", "--quiet", "--disable-pip-version-check", "--report", $report, "-c", $con, "-r", $req)
        if ($code -eq 0 -and (Test-Path $report)) {
            $missing = @((Get-Content $report -Raw | ConvertFrom-Json).install | ForEach-Object { "$($_.metadata.name)==$($_.metadata.version)" })
        }
    } else {
        $code = Run-Native "uv" @("pip", "install", "--python", $Py, "--dry-run", "-c", $con, "-r", $req)
        $missing = @($NativeOut | Where-Object { $_ -match '^\s*\+\s+(\S+==\S+)' } | ForEach-Object { $Matches[1] })
    }
    $ErrorActionPreference = "Stop"
    if ($code -ne 0) {
        Say "  Could not work out which packages are missing (often: a package these node packs need does not fit a" Red
        Say "  version already in ComfyUI's Python). Nothing was installed and nothing was changed. Details: $Log" Red
    } elseif ($missing.Count -eq 0) {
        Say "  Every package the node packs need is already installed. Nothing to do."
    } else {
        Write-Host ""
        Say "  These $($missing.Count) Python packages are missing:" Cyan
        Say ("    " + ($missing -join ", "))
        if ($Copied) {
            Say "  THEY GO INTO THE SEPARATE COPY'S OWN VENV ONLY: $(Split-Path (Split-Path $Py -Parent) -Parent)"
            Say "  Packages already in that venv keep their versions."
        } else {
            Say "  THEY GO INTO THEIR OWN FOLDER: $PkgDir"
            Say "  NOTHING ALREADY INSTALLED IN COMFYUI'S PYTHON IS CHANGED, UPGRADED OR REMOVED."
            Say "  ComfyUI finds the folder through one small file: $PthName in its site-packages."
            Say "  To undo it later, delete that folder and that file."
        }
        $ok = $true
        if (-not $Yes) { $ok = (Ask "  Download and install these Python packages? [Y/N] ") -match '^(y|yes)$' }
        if (-not $ok) {
            Say "  Python packages skipped. FaceRefine, MelBandRoFormer and VideoHelperSuite may not load until they are installed." Yellow
        } else {
            "python packages: yes" | Out-File $Log -Append -Encoding utf8
            $ErrorActionPreference = "Continue"
            if ($Copied) {
                $code = Run-Native $Py (@("-s", "-m", "pip", "install", "--no-deps", "--disable-pip-version-check", "--no-warn-script-location") + $missing)
                $ErrorActionPreference = "Stop"
                if ($code -ne 0) { Fail "could not install the Python packages into the copy's venv (see $Log)" }
                Say "  Installed into the copy's venv"
            } else {
            New-Item -ItemType Directory -Force $PkgDir | Out-Null
            if ($tool -eq "pip") { $code = Run-Native $Py (@("-s", "-m", "pip", "install", "--no-deps", "--upgrade", "--disable-pip-version-check", "--no-warn-script-location", "--target", $PkgDir) + $missing) }
            else { $code = Run-Native "uv" (@("pip", "install", "--python", $Py, "--no-deps", "--target", $PkgDir) + $missing) }
            $ErrorActionPreference = "Stop"
            if ($code -ne 0) { Fail "could not install the Python packages into $PkgDir (see $Log); ComfyUI's Python was not changed" }
            $ErrorActionPreference = "Continue"
            $null = Run-Native $Py @("-s", "-c", "import sysconfig; print(sysconfig.get_paths()['purelib'])")
            $ErrorActionPreference = "Stop"
            $site = ($NativeOut | Select-Object -Last 1).Trim()
            if (-not (Test-Path -LiteralPath $site)) { Fail "could not find ComfyUI's site-packages folder ($site)" }
            [IO.File]::WriteAllText((Join-Path $site $PthName), $PkgDir + "`r`n", (New-Object Text.UTF8Encoding($false)))
            Say "  Installed into $PkgDir"
            Say "  Added $(Join-Path $site $PthName)"
            }
        }
    }
    # Check that every module the node packs import loads in ComfyUI's Python.
    $mods = @(Get-Content $req | ForEach-Object { ($_ -split '[<>=!~\[; ]')[0].Trim() } | Where-Object { $ImportOf[$_] } | ForEach-Object { $ImportOf[$_] })
    if ($mods.Count) {
        $probe = "import importlib`nbad = []`nfor m in '$($mods -join " ")'.split():`n    try: importlib.import_module(m)`n    except Exception as e: bad.append(m + ' (' + type(e).__name__ + ': ' + str(e)[:80] + ')')`nprint('IMPORT-FAIL ' + '; '.join(bad) if bad else 'IMPORT-OK')"
        $ErrorActionPreference = "Continue"
        $null = Run-Native $Py @("-s", "-c", $probe)
        $ErrorActionPreference = "Stop"
        $res = ($NativeOut | Where-Object { $_ -match '^IMPORT-' } | Select-Object -Last 1)
        if ($res -eq "IMPORT-OK") { Say "  Import check: $($mods -join ', ') all load." Green }
        else { Say "  Import check: $res" Yellow }
    }
}

# ---------------------------------------------------------------- 3. models
Write-Host ""
Say "[3/4] Models (a stopped download resumes when you run the installer again)" Cyan
foreach ($m in $Models) {
    $dir = Join-Path $ModelsDir $m.Dir
    $dest = Join-Path $dir $m.File
    if ($haveModels -contains $m) { Say "  $($m.File): already there"; continue }
    New-Item -ItemType Directory -Force $dir | Out-Null
    $part = "$dest.part"
    Say ("  {0} ({1:N2} GB)" -f $m.File, ($m.Size / 1e9))
    & $curl -L --fail --retry 5 --retry-delay 5 -C - --progress-bar -o $part $m.Url
    if ($LASTEXITCODE -ne 0) { Fail "download failed: $($m.Url)" }
    $got = (Get-Item -LiteralPath $part).Length
    if ($got -ne $m.Size) { Fail "$($m.File) is $got bytes, expected $($m.Size). Run the installer again to resume." }
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Force }
    Move-Item -LiteralPath $part -Destination $dest
}

# ---------------------------------------------------------------- 4. inputs + workflows
Write-Host ""
Say "[4/4] Input files and workflows" Cyan
$inDir = Join-Path $Comfy "input"
New-Item -ItemType Directory -Force $inDir | Out-Null
Get-ChildItem -LiteralPath (Join-Path $Here "inputs") -File | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $inDir -Force; Say "  input\$($_.Name)" }
$wfDir = Join-Path $Comfy "user\default\workflows\voice-lock-sounds-redub"
New-Item -ItemType Directory -Force $wfDir | Out-Null
Get-ChildItem -LiteralPath (Join-Path $Here "workflows") -Filter *.json | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $wfDir -Force }
Say "  workflows -> user\default\workflows\voice-lock-sounds-redub (Workflows panel in ComfyUI)"

Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Host ""
if ($Copied) { Say "Done. Start the separate ComfyUI with $StartBat (http://127.0.0.1:8189), then open a workflow from the Workflows panel (folder voice-lock-sounds-redub)." Green }
else { Say "Done. Restart ComfyUI, then open a workflow from the Workflows panel (folder voice-lock-sounds-redub)." Green }
Say "Lessons 3 and 4: the face tracker downloads InsightFace's buffalo_l face pack (~290 MB) by itself on the first run." Green
Say "Log: $Log"
exit 0
