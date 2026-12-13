# CampusGo - deployment

Campus Event Publishing and Registration System (JSP / Servlet / MySQL),
packaged for a Docker host.

## What is here

| File | What it is |
|---|---|
| `Dockerfile` | Tomcat 11 + Java 21, serves the WAR at `/` |
| `campusgo.war` | the built application, with its three jars inside |
| `db/01_campusgo_schema.sql` | creates the database and its 9 tables (local use) |
| `db/01_campusgo_schema_server.sql` | the same 9 tables, for a database that already exists |
| `db/02_campusgo_data.sql` | test data: 32 events, 309 students, ~1900 registrations |
| `DBUtil-for-server.java.txt` | the version of `util/DBUtil.java` that is already inside the WAR: it reads the connection details from environment variables. Only needed if the WAR is rebuilt from the Eclipse project, whose own `DBUtil` still points at `localhost`. |

## Database

The application reads its connection details from environment variables,
and falls back to a local MySQL when they are not set:

| Variable | Default |
|---|---|
| `DB_HOST` | `localhost` |
| `DB_PORT` | `3306` |
| `DB_NAME` | `campusgo` |
| `DB_USER` | `root` |
| `DB_PASSWORD` | `123456` |

On your own computer: load `db/01_campusgo_schema.sql`, then `db/02_campusgo_data.sql`.

On a server where the database is created for you: connect to it, then load
`db/01_campusgo_schema_server.sql`, then `db/02_campusgo_data.sql`.

The dates in the test data are counted from the day the file is loaded, so
the events are upcoming for about two weeks afterwards.

## Accounts

The password of every account is `password`.

| Role | Login |
|---|---|
| Student | `2024012345` |
| Organizer | `lina@school.edu.cn` |
| Administrator | `ADM001` |
