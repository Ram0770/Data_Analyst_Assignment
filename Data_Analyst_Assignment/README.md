# Data Analyst Assignment

This assignment has simple and beginner-friendly solutions for SQL, Excel, and Python tasks.

## SQL

### Hotel System
File: `SQL/02_Hotel_Queries.sql`

The queries use only basic `JOIN`, `GROUP BY`, `WHERE`, `ORDER BY`, `HAVING`, and small subqueries where needed.

### Clinic System
File: `SQL/04_Clinic_Queries.sql`

The queries are written in a simple student style and avoid advanced window functions.

## Excel

Workbook added: `Spreadsheets/Ticket_Analysis.xlsx`

Sheets in the file:
- `ticket`
- `feedbacks`
- `calculations`

### 1. Fill `ticket_created_at` in `feedbacks` sheet
Use a simple lookup formula to bring `created_at` from the `ticket` sheet.

Example:

```excel
=XLOOKUP(A2, ticket!E:E, ticket!B:B, "")
```

If `A2` has `cms_id`, this formula finds the same `cms_id` in the `ticket` sheet and returns `created_at`.

### 2. Find `same_day` in `calculations` sheet
If `created_at` is in `A2` and `closed_at` is in `B2`, use:

```excel
=IF(INT(A2)=INT(B2),1,0)
```

This checks if both date values are on the same day.

### 3. Find `same_hour` in `calculations` sheet
If `created_at` is in `A2` and `closed_at` is in `B2`, use:

```excel
=IF(AND(INT(A2)=INT(B2),HOUR(A2)=HOUR(B2)),1,0)
```

This checks if both values are on the same date and inside the same hour.

## Python

### 1. Convert minutes to hours and minutes
File: `Python/01_Time_Converter.py`

This uses `//` for hours and `%` for remaining minutes.

### 2. Remove duplicates from string without using set
File: `Python/02_Remove_Duplicates.py`

This uses a simple loop and adds a character only if it is not already present in the result.
