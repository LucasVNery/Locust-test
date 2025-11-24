$baseUrl = "http://localhost:4444/pokemon"

for ($i = 1; $i -le 10000; $i++) {
    $tipo = "Type_" + ($i % 18)
    $nome = "Pokemon_" + $i

    $body = @{
        name = $nome
        type = $tipo
    } | ConvertTo-Json

    try {
        Invoke-RestMethod -Uri $baseUrl -Method Post -Body $body -ContentType "application/json"
        if ($i % 100 -eq 0) {
            Write-Host "Inseridos $i Pokémons..."
        }
    } catch {
        Write-Host "Erro ao inserir Pokémon $i"
    }
}

Write-Host "Concluído! 10.000 Pokémons inseridos."