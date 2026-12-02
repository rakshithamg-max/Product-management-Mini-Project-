# Deploy on Render (step by step)

Render cannot host MySQL, so you need a free cloud MySQL database first.

## 1. Create a cloud MySQL database
Use any one of: Aiven (free MySQL), TiDB Cloud (free serverless), Railway (MySQL).
Note down: HOST, PORT, DATABASE NAME, USERNAME, PASSWORD.
(Optional) Open it in MySQL Workbench and run only the INSERT lines of
database/productdb.sql. The app creates the Products table by itself.

## 2. Push this project to GitHub
The repo root must contain: Dockerfile, pom.xml, src/ (all in the same folder).
If you put the project inside a sub-folder, set "Root Directory" on Render to that folder.

## 3. Create the Render service
New -> Web Service -> select your repo
- Language: Docker
- Branch: main
- Instance type: Free
- Health Check Path (Advanced): /

## 4. Environment variables (add EXACTLY these; no quotes, no spaces)
| Key         | Value                                  |
|-------------|----------------------------------------|
| DB_HOST     | host from your cloud DB                |
| DB_PORT     | port from your cloud DB (often 3306)   |
| DB_NAME     | database name (e.g. productdb)         |
| DB_USER     | username                               |
| DB_PASSWORD | password                               |

Optional: DB_USE_SSL = false  (only if your provider does not use SSL)
Optional: DB_URL = full jdbc:mysql://... URL (then DB_HOST/PORT/NAME are ignored)

IMPORTANT: DELETE any old variables named SPRING_DATASOURCE_URL,
SPRING_DATASOURCE_USERNAME, SPRING_DATASOURCE_PASSWORD, PORT or
JAVA_TOOL_OPTIONS. A wrong SPRING_DATASOURCE_URL overrides everything and
causes the "claims to not accept jdbcUrl" error.

## 5. Deploy
Click "Deploy web service" (or Manual Deploy -> Deploy latest commit).
Success looks like this in the logs:
  HikariPool-1 - Start completed
  Started ProductManagementApplication
Then open https://<your-service>.onrender.com/

## Troubleshooting
- Access denied for user          -> wrong DB_USER / DB_PASSWORD
- Communications link failure     -> wrong DB_HOST / DB_PORT, or try DB_USE_SSL=false
- Unknown database                -> DB_NAME does not exist in your cloud DB
- Free instance sleeps after ~15 min idle; first request may take about a minute.

## Running locally in Eclipse
Nothing changed: it uses src/main/resources/application.properties
(localhost MySQL). Do not commit your real password to a public repo.
