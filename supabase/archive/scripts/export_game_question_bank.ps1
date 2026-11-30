$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'supabase/migrations/20261120000100_create_game_question_bank.sql'
$destination = Join-Path $root 'assets/data/game_question_bank.json'
$rowPattern = "^\s*\('(?<id>(?:[^']|'')*)',\s*'(?<game>(?:[^']|'')*)',\s*'(?<emotion>(?:[^']|'')*)',\s*'(?<stage>(?:[^']|'')*)',\s*'(?<prompt>(?:[^']|'')*)',\s*'(?<answer>(?:[^']|'')*)',\s*array\[(?<incorrect>.*)\]\)[,;]?$"
$uAcute = [char]0x00FA
$oAcute = [char]0x00F3
$explanations = [ordered]@{
  'Mas vale pajaro en mano' = 'Es mejor valorar algo seguro que arriesgarlo por algo incierto.'
  'A quien madruga' = 'Empezar pronto y con ganas puede ayudarnos.'
  'Mas vale tarde' = 'Es mejor hacer algo tarde que no hacerlo.'
  'El que tiene boca' = 'Todos podemos equivocarnos al hablar.'
  'Quien tiene un amigo' = 'La amistad es algo muy valioso.'
  'No dejes para manana' = 'Evita aplazar las tareas que puedes resolver ahora.'
  'A caballo regalado' = 'Agradece un regalo sin buscarle defectos.'
  'Cuando el rio suena' = "Los rumores pueden nacer de alg${uAcute}n indicio real."
  'No es oro' = 'Las apariencias pueden engañarnos.'
  'El habito no hace' = "La apariencia no define c${oAcute}mo es una persona."
}
$catalog = [System.Collections.Generic.List[object]]::new()
$orders = @{}
foreach ($line in [System.IO.File]::ReadAllLines($source, [System.Text.Encoding]::UTF8)) {
  $match = [regex]::Match($line, $rowPattern)
  if (-not $match.Success) { continue }
  $values = @{}
  foreach ($key in @('id', 'game', 'emotion', 'stage', 'prompt', 'answer')) {
    $values[$key] = $match.Groups[$key].Value -replace "''", "'"
  }
  $incorrect = [System.Collections.Generic.List[string]]::new()
  foreach ($item in [regex]::Matches($match.Groups['incorrect'].Value, "'((?:[^']|'')*)'")) {
    $incorrect.Add(($item.Groups[1].Value -replace "''", "'"))
  }
  $game = $values.game
  if ($game -eq 'proverbs') { continue }
  if (-not $orders.ContainsKey($game)) { $orders[$game] = 0 }
  $record = [ordered]@{
    id = $values.id
    gameId = $game
    emotion = $values.emotion
    schoolStage = $values.stage
    prompt = $values.prompt
    correctAnswer = $values.answer
    incorrectAnswers = @($incorrect)
    displayOrder = $orders[$game]
    enabled = $true
  }
  if ($game -eq 'proverbs') {
    $normalizedPrompt = $values.prompt.Normalize([System.Text.NormalizationForm]::FormD)
    $plainPrompt = [regex]::Replace($normalizedPrompt, '\p{Mn}', '')
    $fragment = @($explanations.Keys | Where-Object { $plainPrompt.Contains($_) } | Select-Object -First 1)
    if ($fragment.Count -eq 0) { throw "No explanation for proverb: $($values.prompt)" }
    $record.explanation = $explanations[$fragment[0]]
  }
  $orders[$game]++
  $catalog.Add($record)
}
if ($catalog.Count -ne 264) { throw "Expected 264 general questions, found $($catalog.Count)" }
$json = ConvertTo-Json -InputObject @($catalog) -Depth 6
[System.IO.Directory]::CreateDirectory((Split-Path -Parent $destination)) | Out-Null
[System.IO.File]::WriteAllText($destination, "$json`n", [System.Text.UTF8Encoding]::new($false))
$counts = $catalog | Group-Object { $_['gameId'] } | ForEach-Object { "$($_.Name)=$($_.Count)" }
Write-Output "Exported $($catalog.Count) questions: $($counts -join ', ')"
