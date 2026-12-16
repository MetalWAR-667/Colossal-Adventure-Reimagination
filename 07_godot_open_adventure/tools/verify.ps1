<#
.SYNOPSIS
    Verifies the Godot reconstruction of chapter 01.

.DESCRIPTION
    Runs, in order:
      1. the deterministic export check (dataset vs. source YAML);
      2. the Godot import, which registers the global script classes;
      3. the headless test suite of the engine;
      4. the contact sheet of the vector illustrations.
      5. runtime illustration/layout integration regressions.
      6. deterministic vector-art compilation and CH_01 batch regressions;
      7. deterministic GRATE variants and state-aware presentation regressions.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\verify.ps1
    powershell -ExecutionPolicy Bypass -File tools\verify.ps1 -Godot "C:\ruta\Godot_v4.7.2-stable_win64_console.exe"
#>
param(
    [string]$Godot = "",
    [string]$Python = "python"
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$cut = Split-Path -Parent $here
$project = Join-Path $cut "godot"

function Fail([string]$message) {
    Write-Host "FAIL: $message" -ForegroundColor Red
    exit 1
}

if ([string]::IsNullOrWhiteSpace($Godot)) {
    $commandNames = @(
        "godot",
        "godot4",
        "Godot_v4.7.2-stable_win64_console.exe"
    )
    $Godot = $commandNames |
        ForEach-Object { Get-Command $_ -ErrorAction SilentlyContinue } |
        Select-Object -First 1 -ExpandProperty Source
    if ([string]::IsNullOrWhiteSpace($Godot)) {
        $repoCandidate = Join-Path (Split-Path -Parent $cut) "tools\Godot_v4.7.2-stable_win64_console.exe"
        if (Test-Path $repoCandidate) {
            $Godot = $repoCandidate
        } else {
            Fail "No Godot executable found in PATH; pass -Godot <path>."
        }
    }
}

Write-Host "== 1/7 export determinism & canonical inventory ==" -ForegroundColor Cyan
& $Python (Join-Path $here "oa_export_godot.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the committed dataset does not match the regenerated one" }
& $Python (Join-Path $here "test_simulation_graph.py")
if ($LASTEXITCODE -ne 0) { Fail "the global simulation data contract failed" }
& $Python (Join-Path $here "oa_canonical_inventory.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the canonical inventory does not match the regenerated dataset" }
& $Python (Join-Path $here "test_canonical_inventory.py")
if ($LASTEXITCODE -ne 0) { Fail "the canonical inventory tests failed" }
& $Python (Join-Path $here "test_structural_projection.py")
if ($LASTEXITCODE -ne 0) { Fail "the structural projection tests failed" }

Write-Host "== 2/7 godot import ==" -ForegroundColor Cyan
& $Godot --headless --path $project --editor --quit | Out-Null
if ($LASTEXITCODE -ne 0) { Fail "the Godot import reported errors" }

Write-Host "== 3/7 engine tests ==" -ForegroundColor Cyan
& $Godot --headless --path $project --script res://tests/run_tests.gd
if ($LASTEXITCODE -ne 0) { Fail "the engine tests failed" }
& $Godot --headless --path $project --script res://tests/test_simulation_graph_isolation.gd
if ($LASTEXITCODE -ne 0) { Fail "the simulation graph changed the playable boundary" }
& $Godot --headless --path $project --script res://tests/test_structural_projection_isolation.gd
if ($LASTEXITCODE -ne 0) { Fail "the structural projection changed the playable boundary" }
& $Godot --headless --path $project --script res://tests/test_structural_loader.gd
if ($LASTEXITCODE -ne 0) { Fail "the structural loader and enabled view tests failed" }
& $Godot --headless --path $project --script res://tests/test_structural_contract_freeze.gd
if ($LASTEXITCODE -ne 0) { Fail "the structural contract freeze tests failed" }
& $Godot --headless --path $project --script res://tests/test_cave_mouth_pilot.gd
if ($LASTEXITCODE -ne 0) { Fail "the cave mouth pilot tests failed" }
& $Godot --headless --path $project --script res://tests/test_hall_of_mists_vestibule.gd
if ($LASTEXITCODE -ne 0) { Fail "the hall of mists vestibule tests failed" }
& $Godot --headless --path $project --script res://tests/test_magic_transit_foof1.gd
if ($LASTEXITCODE -ne 0) { Fail 'the magic transit tests failed' }
& $Godot --headless --path $project --script res://tests/test_map_view_ch_entry.gd
if ($LASTEXITCODE -ne 0) { Fail 'the map view ch entry tests failed' }
& $Godot --headless --path $project --script res://tests/test_full_ch02_reconstruction.gd
if ($LASTEXITCODE -ne 0) { Fail 'the full ch02 reconstruction tests failed' }
& $Godot --headless --path $project --script res://tests/test_travel_cycle.gd
if ($LASTEXITCODE -ne 0) { Fail "the historical travel cycle tests failed" }
& $Godot --headless --path $project --script res://tests/test_darkness_lamp.gd
if ($LASTEXITCODE -ne 0) { Fail "the historical darkness/lamp tests failed" }
& $Godot --headless --path $project --script res://tests/test_death_reincarnation.gd
if ($LASTEXITCODE -ne 0) { Fail "the historical death/reincarnation tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_death_jump.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream death-jump oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_troll_bear.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream troll/bear oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_zzword.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream Z'ZZZ oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_vending.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream vending/battery oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_dwarf.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream dwarf oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_pirate.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream pirate-spotted oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_axeorama.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream axeorama oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_knife.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream knife oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_snake_food.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream snake-food oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_barehands.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream barehands dragon oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_footslip.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream footslip rabbit-foot oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_wittsend.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream wittsend magazine oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_plant_door.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream plant/door oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_fissure.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream fissure crystal-bridge oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_bird_cage.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream bird/cage oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_upstream_endgame_blast.gd
if ($LASTEXITCODE -ne 0) { Fail "the upstream endgame blast oracle tests failed" }
& $Godot --headless --path $project --script res://tests/test_save_resume.gd
if ($LASTEXITCODE -ne 0) { Fail "the save/resume state round-trip tests failed" }
& $Godot --headless --path $project --script res://tests/test_action_dispatch.gd
if ($LASTEXITCODE -ne 0) { Fail "the action dispatch tests failed" }
& $Godot --headless --path $project --script res://tests/test_preprocess_command.gd
if ($LASTEXITCODE -ne 0) { Fail "the preprocess_command tests failed" }
& $Godot --headless --path $project --script res://tests/test_oa_rng_bitexact.gd
if ($LASTEXITCODE -ne 0) { Fail "the OaRng bit-exact tests failed" }
& $Godot --headless --path $project --script res://tests/test_global_objects_and_verbs.gd
if ($LASTEXITCODE -ne 0) { Fail "the global objects and basic verbs tests failed" }
& $Godot --headless --path $project --script res://tests/test_treasure_puzzles.gd
if ($LASTEXITCODE -ne 0) { Fail "the treasure puzzles and actions tests failed" }
& $Godot --headless --path $project --script res://tests/test_hints_and_full_endgame428.gd
if ($LASTEXITCODE -ne 0) { Fail "the hints and full endgame428 replay tests failed" }
& $Godot --headless --path $project --script res://tests/test_l10n_infrastructure.gd
if ($LASTEXITCODE -ne 0) { Fail "the l10n infrastructure tests failed" }
& $Godot --headless --path $project --script res://tests/test_frustration_responses.gd
if ($LASTEXITCODE -ne 0) { Fail "the frustration-responsive parser tests failed" }
& $Godot --headless --path $project --script res://tests/test_playtest_ch01.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_01 Spanish playtest tests failed" }
& $Godot --headless --path $project --script res://tests/test_playtest_ch02.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_02 Spanish playtest tests failed" }
& $Godot --headless --path $project --script res://tests/test_playtest_ch03.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_03 Spanish playtest tests failed" }
& $Godot --headless --path $project --script res://tests/test_playtest_ch04.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_04 Spanish playtest tests failed" }
& $Godot --headless --path $project --script res://tests/test_playtest_ch05.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_05 Spanish playtest tests failed" }
& $Godot --headless --path $project --script res://tests/test_playtest_ch06.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_06 Spanish playtest tests failed" }
& $Godot --headless --path $project --script res://tests/test_playtest_ch07_10.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_07 + CH_10 Spanish playtest tests failed" }
& $Godot --headless --path $project --script res://tests/test_playtest_ch09.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_09 Spanish playtest tests failed" }
& $Godot --headless --path $project --script res://tests/test_playtest_ch08_11.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_08 + CH_11 Spanish playtest tests failed" }

Write-Host "== 4/7 illustration sheet ==" -ForegroundColor Cyan
& $Godot --headless --path $project --script res://tools/capture_scenes.gd
if ($LASTEXITCODE -ne 0) { Fail "the illustration sheet could not be rendered" }

Write-Host "== 5/7 runtime illustration integration ==" -ForegroundColor Cyan
& $Godot --headless --path $project --script res://tests/test_runtime_illustration.gd
if ($LASTEXITCODE -ne 0) { Fail "the runtime illustration integration tests failed" }
& $Godot --headless --path $project --script res://tests/test_ui_ux.gd
if ($LASTEXITCODE -ne 0) { Fail "the UI/UX regression tests failed" }
& $Godot --headless --path $project --script res://tests/test_audio.gd
if ($LASTEXITCODE -ne 0) { Fail "the procedural audio tests failed" }
& $Python (Join-Path $here "build_metal_splash.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the Metal splash artwork differs from its authored geometry" }
& $Godot --headless --path $project --script res://tests/test_boot_title_credits.gd
if ($LASTEXITCODE -ne 0) { Fail "the boot, title, and credits tests failed" }

Write-Host "== 6/7 CH_01 vector art ==" -ForegroundColor Cyan
& $Python (Join-Path $here "build_ch01_vector_art.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the vector artwork differs from its authored geometry" }
& $Godot --headless --path $project --script res://tests/test_ch01_vector_art.gd
if ($LASTEXITCODE -ne 0) { Fail "the CH_01 vector-art batch tests failed" }

Write-Host "== 7/7 GRATE state art ==" -ForegroundColor Cyan
& $Python (Join-Path $here "build_grate_variants.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the GRATE artwork differs from its authored geometry" }
& $Godot --headless --path $project --script res://tests/test_grate_state_art.gd
if ($LASTEXITCODE -ne 0) { Fail "the GRATE state-art tests failed" }
& $Godot --headless --path $project --script res://tests/test_vector_manifest.gd
if ($LASTEXITCODE -ne 0) { Fail "the vector manifest tests failed" }
& $Python (Join-Path $here "build_art_batch1.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the Batch 1 vector artwork differs from its authored geometry" }
& $Godot --headless --path $project --script res://tests/test_art_batch1.gd
if ($LASTEXITCODE -ne 0) { Fail "the Batch 1 vector-art tests failed" }
& $Python (Join-Path $here "build_art_batch2.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the Batch 2 vector artwork differs from its authored geometry" }
& $Godot --headless --path $project --script res://tests/test_art_batch2.gd
if ($LASTEXITCODE -ne 0) { Fail "the Batch 2 vector-art tests failed" }
& $Python (Join-Path $here "build_art_batch3.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the Batch 3 vector artwork differs from its authored geometry" }
& $Godot --headless --path $project --script res://tests/test_art_batch3.gd
if ($LASTEXITCODE -ne 0) { Fail "the Batch 3 vector-art tests failed" }
& $Python (Join-Path $here "build_art_batch4.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the Batch 4 vector artwork differs from its authored geometry" }
& $Godot --headless --path $project --script res://tests/test_art_batch4.gd
if ($LASTEXITCODE -ne 0) { Fail "the Batch 4 vector-art tests failed" }
& $Python (Join-Path $here "build_art_variants.py") --check
if ($LASTEXITCODE -ne 0) { Fail "the state-variant vector artwork differs from its authored geometry" }
& $Godot --headless --path $project --script res://tests/test_art_variants.gd
if ($LASTEXITCODE -ne 0) { Fail "the state-variant vector-art tests failed" }

Write-Host "ALL CHECKS PASSED" -ForegroundColor Green
