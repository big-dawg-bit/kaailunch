# Databank

PostgreSQL 16 in Docker. Alle commando's voer je uit in de hoofdmap van het project (waar `docker-compose.yml` staat).

## Starten

1. Kopieer `.env.example` naar `.env`:

   ```bash
   cp .env.example .env
   ```

   In PowerShell: `Copy-Item .env.example .env`

2. Start de databank:

   ```bash
   docker compose up -d
   ```

3. Kijk na dat ze draait:

   ```bash
   docker compose ps
   ```

   In de kolom `STATUS` moet `(healthy)` staan. Staat er nog `(health: starting)`, wacht dan enkele seconden en probeer opnieuw.

Bij de eerste start worden de tabellen en de testdata uit `db/init` automatisch geladen.

## Resetten

```bash
docker compose down -v
docker compose up -d
```

`-v` verwijdert het volume waarin de databank haar gegevens bewaart. Dat is nodig omdat de scripts in `db/init` enkel draaien als dat volume leeg is. Zonder `-v` blijft de oude databank staan en worden nieuwe of gewijzigde scripts niet uitgevoerd.

Let op: alles wat je zelf in de databank hebt gezet, is daarna weg. Je begint opnieuw met de testdata.

## Verbinden

Met `psql`, in de container zelf:

```bash
docker compose exec db sh -c 'psql -U $POSTGRES_USER -d $POSTGRES_DB'
```

Stoppen doe je met `\q`.

Met een tool zoals DBeaver gebruik je de waarden uit je `.env`. Met de standaardwaarden uit `.env.example` is dat:

| Instelling | Waarde      |
|------------|-------------|
| Host       | `localhost` |
| Poort      | `5432`      |
| Databank   | `kaailunch` |
| Gebruiker  | `kaailunch` |
| Wachtwoord | `kaailunch` |

## Queries uitvoeren

`db/queries.sql` bevat voorbeeldqueries voor het dagoverzicht van de keuken en de statistieken. Het bestand wordt niet automatisch uitgevoerd.

Git Bash, macOS of Linux:

```bash
docker compose exec -T db sh -c 'psql -U $POSTGRES_USER -d $POSTGRES_DB' < db/queries.sql
```

PowerShell:

```powershell
Get-Content db/queries.sql -Raw | docker compose exec -T db sh -c 'psql -U $POSTGRES_USER -d $POSTGRES_DB'
```

## Testlogin keuken

| E-mail                  | Wachtwoord    |
|-------------------------|---------------|
| `keuken@kaailunch.test` | `Keuken2026!` |

Dit is enkel testdata. Gebruik dit wachtwoord nooit in productie.
