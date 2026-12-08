# Parent–Teacher Communication & Child Learning Progress Tracker

## Run (Windows)
    cd path\to\ptcs
    pip install -r requirements.txt
    python app.py
Open http://127.0.0.1:5000 . Tables and demo data are created automatically.

## Demo logins
admin@school.com / admin123 · teacher@school.com / teacher123 · parent@school.com / parent123

## Login not working?
Run `python seed.py` to reset the demo passwords, or delete `ptcs.db` and start again.

## Use MySQL instead of SQLite
Create the database (`CREATE DATABASE ptcs CHARACTER SET utf8mb4;`), then set before running:
    set DATABASE_URL=mysql+pymysql://root:PASSWORD@localhost/ptcs

## Change the look
Edit `static/style.css` (colours at the top). Page layouts are in `templates/`.

## Roles and rules
- **Teacher**: attendance, assessments / skill evaluation, assign activities, create exams, enter and publish results, announcements, replies to parent feedback.
- **Parent**: view only (their linked children), send activity feedback, message the teacher.
- **Admin**: manages accounts, classes, students and parent links. Can edit user and student info. Admin sees teacher data view-only.
  To do a teacher action, admin sends a request (class page -> "Request"). The class teacher approves/denies under **Approvals**.
  An approval works **once**; after use, admin must ask again.
- **Everyone** can change their own password (Profile) after entering the current password.

## UI theme (EduNest)
Colours, fonts and card style live in `static/style.css` (variables at the top). Sidebar and top bar are in `templates/base.html`,
the role dashboards in `templates/dashboard.html` (data built in `dash_data()` in `app.py`). Icons: Lucide. Fonts: Poppins + Inter. Charts: Chart.js.

## Database (MySQL) – SQL files in `database/`
| File | What it does |
|---|---|
| `01_schema.sql` | Creates database `ptcs` and all 15 tables |
| `02_sample_data.sql` | Adds demo users, a class, students, assessments, attendance, an activity |
| `03_reset.sql` | DANGER: deletes the whole `ptcs` database (then run 01 and 02 again) |
| `05_extra_sample_data.sql` | OPTIONAL: more make-believe data (3 classes, 11 children, 10 parents, exams, messages ...). Run once, after 01 and 02 |

Run them in order (MySQL command line, or MySQL Workbench: File -> Run SQL Script):

    mysql -u root -p < database/01_schema.sql
    mysql -u root -p ptcs < database/02_sample_data.sql
    mysql -u root -p ptcs < database/05_extra_sample_data.sql   (optional extra data)

Extra logins from file 05 (same demo passwords): `teacher2@school.com` / teacher123 (Mr. Hasan, Nursery B) and parents
`akter@`, `chowdhury@`, `sultana@`, `islam@`, `begum@`, `das@`, `hossain@`, `roy@`, `khan@` + `school.com` / parent123.
Ms. Rahman (teacher@school.com) also gets the new KG-1 class.

Then tell the app to use MySQL (Windows PowerShell), and start it:

    $env:DATABASE_URL = "mysql+pymysql://root:YOUR_PASSWORD@localhost/ptcs"
    python app.py

Open the `.sql` files in VS Code and run them with the "SQLTools" + "SQLTools MySQL/MariaDB" extensions, or the "MySQL" extension by Weijian Chen.
If you skip the SQL files, the app still creates the tables by itself.

## Weekends and the progress report
- Attendance cannot be taken on weekends. Default weekend = **Friday and Saturday** (Bangladesh). For Saturday + Sunday set `WEEKEND_DAYS=5,6`
  (PowerShell: `$env:WEEKEND_DAYS = "5,6"`). In `database/02_sample_data.sql` change `NOT IN (4, 5)` and the final `UPDATE` the same way.
- Progress report: open a child, then "Open full report" (`/child/<id>/report`). Filter by period and skill, print or save as PDF from the browser.

## Skills & learning tips (editable from the website)
- **Admin -> Skills & Tips**: add, rename, delete skills and edit tips. A skill used in assessments cannot be deleted (rename it instead).
- **Teacher -> Skill Tips**: edit tips only. A tip is shown when a child's latest score in that skill is below 60. Empty tip = generic tip.
- Tips live in the `skill.tip` column. Old databases are upgraded automatically on start; `database/04_upgrade_existing_db.sql` is an optional manual alternative.
