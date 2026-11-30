# Examination System Database (SQL Server)

A T-SQL database design for an online examination system, built as a team project during the ITI program. It covers the schema, stored procedures, a function, views and a trigger.

## Team

Mahmoud Mostafa, Ahmed Mostafa, Amr Mohamed, Ahmed Mohsen, Andrew Nasim.

## Schema

Sixteen tables:

| Area | Tables |
| --- | --- |
| Organization | `branch`, `department`, `track`, `intake`, `class` |
| People | `account` (email and role), `student`, `instructor` |
| Teaching | `course` (with min and max degree), `teachingassignment` (class, course, instructor, year) |
| Exams | `question`, `choice` (options for multiple-choice questions), `exam`, `examquestion` (question degree within an exam) |
| Results | `studentexam`, `studentanswer` |

An ERD diagram is in [`ERDMapping.jpg`](ERDMapping.jpg).

## Programmability

| Object | Type | Purpose |
| --- | --- | --- |
| `addstudent` | Stored procedure | Insert a new student. |
| `addquestion` | Stored procedure | Insert a new question for a course. |
| `calculatestudentresult` | Function | Calculate a student's total from their answers. |
| `view_studentresults` | View | Student results. |
| `view_instructorquestions` | View | Questions grouped by instructor. |
| `trg_checkexamdegree` | Trigger | Prevents an exam's total degree from exceeding the course maximum. |

## Repository contents

| File | Description |
| --- | --- |
| `FullDatabase.sql` | Full database script. |
| `Member1_Tables.sql` | Database and table definitions. |
| `Member2_Procedures.sql` | Stored procedures. |
| `Member3_FunctionsViewsTriggers.sql` | Function, views and trigger. |
| `SQLQuery1.sql`, `TestQueries.docx` | Test queries. |
| `Objects.txt` | List of database objects. |
| `Accounts.txt` | Sample demo accounts for the role set (admin, manager, instructor, student). |
| `ERDMapping.jpg` | ERD diagram. |
| `ExamSys_Primary.mdf`, `ExamSys_ExamData.ndf`, `ExamSys_StudentResults.ndf`, `ExamSys_Log.ldf` | SQL Server database files. |
| `SQL Server Project Requirements sheet.docx` | Project requirements. |

## Run it

1. Open SQL Server Management Studio (SSMS) or another SQL Server client.
2. Run `FullDatabase.sql`, or run the three `Member*` scripts in order (tables, procedures, then functions, views and triggers).
3. Query the views and call the procedures and function to explore the data.

## Notes

- The accounts in `Accounts.txt` are demo data for this training project only.
- The `.mdf`, `.ndf` and `.ldf` files are raw SQL Server files, kept for reference.
