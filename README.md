# Inlämningsuppgift 1 - FailSafe IT

Databas för konsultbolaget FailSafe IT med kunder, konsulter och uppdrag.

## Filer

- `FailSafeIT.sql` - det fullständfiga skriptet (skapar databasen, tabeller, testdata och frågorna A-E)
- `ER-diagram.png` - ER-diagrammet exporterat från Lucidchart

Skriptet är gjort för en SQL Server och har testats mot `(localdb)\MSSQLLocalDB`. Det tar bort databasen `FailSafeIT_Inl1` om den finns och skapar den på nytt, alltså går det att köra den flera gånger i rad.

## ER-diagram

![ER-diagram](ER-diagram.png)

Jag har tre tabeller: Customers, Consultants och Assignments. En kund kan ha flera konsulter och en konsult kan jobba åt flera kunder, så det blir en M:N-relation. Därför har jag gjort Assignments till en kopplingstabell med CustomerId och ConsultantId som främmande nycklar. Startdatum, slutdatum och rollbeskrivning ligger också där eftersom de hör till uppdraget.

## Normalisering

1NF: Varje cell har bara ett värde, t.ex. är förnamn och efternamn egna kolumner och varje uppdrag är en egen rad. Alla tabeller har en primärnyckel.

2NF: Primärnycklarna är bara en kolumn (Id), så inget kan bero på bara en del av nyckeln. Kunduppgifter och konsultuppgifter ligger i egna tabeller och upprepas inte på varje uppdrag.

3NF: Inga kolumner beror på något annat än primärnyckeln. T.ex. står inte företagsnamnet i Assignments, bara CustomerId, så om en kund byter e-post ändrar man det på ett ställe.

## DevSecOps

Sec: Mot SQL Injection ska man använda parametriserade frågor (eller Entity Framework) istället för att klistra in användarens text direkt i SQL-strängen. Databasanvändaren som appen använder ska inte hellr ha mer rättigheter än den behöver.

Ops: Man ska ha ett index på OrgNumber så att SQL Server kan göra en Index Seek istället för en Table Scan. I mitt skript finns det redan eftersom OrgNumber är UNIQUE, och då skapar SQL Server ett index automatiskt.