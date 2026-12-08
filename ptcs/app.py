import os
from datetime import date, datetime, timedelta
from functools import wraps
from flask import Flask, render_template, request, redirect, url_for, flash, abort
from sqlalchemy import or_, func, inspect, text
from flask_sqlalchemy import SQLAlchemy
from flask_login import (LoginManager, UserMixin, login_user, logout_user,
                         login_required, current_user)
from werkzeug.security import generate_password_hash, check_password_hash

app = Flask(__name__)
app.config["SECRET_KEY"] = os.getenv("SECRET_KEY", "dev-change-me")
# MySQL: mysql+pymysql://user:password@localhost/ptcs   (default: local SQLite for quick tests)
BASE_DIR = os.path.abspath(os.path.dirname(__file__))
app.config["SQLALCHEMY_DATABASE_URI"] = os.getenv(
    "DATABASE_URL", "sqlite:///" + os.path.join(BASE_DIR, "ptcs.db"))
db = SQLAlchemy(app)
lm = LoginManager(app)
lm.login_view = "login"

# ---------------------------------------------------------------- models
class User(UserMixin, db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(120), unique=True, nullable=False)
    password_hash = db.Column(db.String(255), nullable=False)
    role = db.Column(db.String(10), nullable=False, default="parent")  # admin|teacher|parent

class Classroom(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(50), nullable=False)
    section = db.Column(db.String(20), default="A")
    teacher_id = db.Column(db.Integer, db.ForeignKey("user.id"))
    teacher = db.relationship("User")

class Student(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    class_id = db.Column(db.Integer, db.ForeignKey("classroom.id"))
    classroom = db.relationship("Classroom", backref="students")

class Link(db.Model):  # parent <-> student
    id = db.Column(db.Integer, primary_key=True)
    parent_id = db.Column(db.Integer, db.ForeignKey("user.id"), nullable=False)
    student_id = db.Column(db.Integer, db.ForeignKey("student.id"), nullable=False)
    parent = db.relationship("User")
    student = db.relationship("Student")

class Attendance(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    student_id = db.Column(db.Integer, db.ForeignKey("student.id"), nullable=False)
    day = db.Column(db.Date, nullable=False)
    status = db.Column(db.String(10), nullable=False)  # Present|Absent|Late
    __table_args__ = (db.UniqueConstraint("student_id", "day"),)

class Skill(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(60), unique=True, nullable=False)
    tip = db.Column(db.Text)  # learning suggestion shown when the latest score is below PASS_MARK

class Assessment(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    student_id = db.Column(db.Integer, db.ForeignKey("student.id"), nullable=False)
    skill_id = db.Column(db.Integer, db.ForeignKey("skill.id"), nullable=False)
    score = db.Column(db.Integer, nullable=False)  # 0-100
    note = db.Column(db.String(255))
    day = db.Column(db.Date, default=date.today)
    skill = db.relationship("Skill")

class Activity(db.Model):  # homework / learning activity
    id = db.Column(db.Integer, primary_key=True)
    class_id = db.Column(db.Integer, db.ForeignKey("classroom.id"), nullable=False)
    student_id = db.Column(db.Integer, db.ForeignKey("student.id"))  # NULL = whole class
    title = db.Column(db.String(150), nullable=False)
    description = db.Column(db.Text)
    due = db.Column(db.Date)

class Feedback(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    activity_id = db.Column(db.Integer, db.ForeignKey("activity.id"), nullable=False)
    student_id = db.Column(db.Integer, db.ForeignKey("student.id"), nullable=False)
    done = db.Column(db.Boolean, default=False)
    comment = db.Column(db.Text)
    teacher_reply = db.Column(db.Text)
    created = db.Column(db.DateTime, default=datetime.now)
    activity = db.relationship("Activity")
    student = db.relationship("Student")

class Exam(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    class_id = db.Column(db.Integer, db.ForeignKey("classroom.id"), nullable=False)
    title = db.Column(db.String(150), nullable=False)
    day = db.Column(db.Date)
    published = db.Column(db.Boolean, default=False)

class Result(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    exam_id = db.Column(db.Integer, db.ForeignKey("exam.id"), nullable=False)
    student_id = db.Column(db.Integer, db.ForeignKey("student.id"), nullable=False)
    marks = db.Column(db.Float)
    exam = db.relationship("Exam")

class Message(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    sender_id = db.Column(db.Integer, db.ForeignKey("user.id"), nullable=False)
    receiver_id = db.Column(db.Integer, db.ForeignKey("user.id"), nullable=False)
    body = db.Column(db.Text, nullable=False)
    sent = db.Column(db.DateTime, default=datetime.now)

class Announcement(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    class_id = db.Column(db.Integer, db.ForeignKey("classroom.id"), nullable=False)
    title = db.Column(db.String(150), nullable=False)
    body = db.Column(db.Text)
    created = db.Column(db.DateTime, default=datetime.now)

class Notification(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("user.id"), nullable=False)
    text = db.Column(db.String(255), nullable=False)
    seen = db.Column(db.Boolean, default=False)
    created = db.Column(db.DateTime, default=datetime.now)

class ApprovalRequest(db.Model):
    """Admin asks the class teacher for ONE-TIME permission to do a teacher-only action."""
    id = db.Column(db.Integer, primary_key=True)
    admin_id = db.Column(db.Integer, db.ForeignKey("user.id"), nullable=False)
    class_id = db.Column(db.Integer, db.ForeignKey("classroom.id"), nullable=False)
    student_id = db.Column(db.Integer, db.ForeignKey("student.id"))  # NULL = any student / whole class
    action = db.Column(db.String(20), nullable=False)
    note = db.Column(db.String(255))
    status = db.Column(db.String(10), default="pending")  # pending|approved|denied|used
    created = db.Column(db.DateTime, default=datetime.now)
    decided = db.Column(db.DateTime)
    used_at = db.Column(db.DateTime)
    admin = db.relationship("User")
    classroom = db.relationship("Classroom")
    student = db.relationship("Student")

# ---------------------------------------------------------------- helpers
@lm.user_loader
def load_user(uid):
    return db.session.get(User, int(uid))

def role_required(*roles):
    def deco(f):
        @wraps(f)
        @login_required
        def wrapper(*a, **k):
            if current_user.role not in roles:
                abort(403)
            return f(*a, **k)
        return wrapper
    return deco

def notify(user_id, text):
    db.session.add(Notification(user_id=user_id, text=text))

def parents_of_class(class_id):
    return [l.parent_id for l in Link.query.join(Student).filter(Student.class_id == class_id)]

def my_class(cid):
    c = db.get_or_404(Classroom, cid)
    if current_user.role != "admin" and c.teacher_id != current_user.id:
        abort(403)
    return c

def check_access(s):
    """Privacy rule: parents see only linked children; teachers only their classes."""
    r = current_user.role
    if r == "admin":
        return
    if r == "teacher" and s.classroom and s.classroom.teacher_id == current_user.id:
        return
    if r == "parent" and Link.query.filter_by(parent_id=current_user.id, student_id=s.id).first():
        return
    abort(403)

ACTIONS = {"attendance": "Record attendance",
           "assess": "Assessment / skill evaluation",
           "activity": "Assign homework / activity",
           "exam": "Create exam",
           "results": "Enter / publish exam results"}
ALL_PERMS = list(ACTIONS) + ["announce", "reply"]

def class_permissions(cid):
    """Teachers may do everything in their class. Admin may do an action only with an
    approved, unused request (one use). Announcements and feedback replies are teacher-only."""
    if current_user.role == "teacher":
        return {k: True for k in ALL_PERMS}, {}
    grants = {}
    for g in ApprovalRequest.query.filter_by(admin_id=current_user.id, class_id=cid, status="approved"):
        grants.setdefault(g.action, g)
    return {k: k in grants for k in ALL_PERMS}, grants

# Weekend days (Python weekday: Mon=0 ... Sun=6). Default Fri+Sat for Bangladesh.
# For Sat+Sun set the environment variable WEEKEND_DAYS=5,6
WEEKEND = {int(x) for x in os.getenv("WEEKEND_DAYS", "4,5").split(",")}

def is_weekend(d):
    return d.weekday() in WEEKEND

def school_day(d):  # d itself, or the latest school day before it
    while is_weekend(d): d -= timedelta(days=1)
    return d

def prev_school_day(d):
    return school_day(d - timedelta(days=1))

PASS_MARK = 60  # rule: latest score below this = skill gap
GENERIC_TIP = "Practise this skill with short daily activities."
# Starting tips used when skills are first created. After that, tips are edited on the Skills page.
SUGGESTIONS = {
    "Literacy": "Read a picture book together for 15 minutes daily and ask the child to retell it.",
    "Numeracy": "Count everyday objects (steps, fruits) and practise simple sorting games.",
    "Motor Skills": "Try drawing, colouring, bead threading and playdough for 10 minutes a day.",
    "Social Skills": "Arrange short group play and practise taking turns and saying please/thank you.",
}

def skill_gaps(sid):
    gaps = []
    for sk in Skill.query.all():
        last = (Assessment.query.filter_by(student_id=sid, skill_id=sk.id)
                .order_by(Assessment.day.desc(), Assessment.id.desc()).first())
        if last and last.score < PASS_MARK:
            gaps.append({"skill": sk.name, "score": last.score,
                         "tip": (sk.tip or "").strip() or GENERIC_TIP})
    return gaps

def contacts():
    if current_user.role == "parent":
        cids = {l.student.class_id for l in Link.query.filter_by(parent_id=current_user.id)}
        return User.query.join(Classroom, Classroom.teacher_id == User.id).filter(Classroom.id.in_(cids)).distinct().all() if cids else []
    if current_user.role == "teacher":
        ids = set()
        for c in Classroom.query.filter_by(teacher_id=current_user.id):
            ids.update(parents_of_class(c.id))
        return User.query.filter(User.id.in_(ids)).all() if ids else []
    return []

@app.context_processor
def inject():
    n = 0
    if current_user.is_authenticated:
        n = Notification.query.filter_by(user_id=current_user.id, seen=False).count()
    p = 0
    if current_user.is_authenticated and current_user.role == "teacher":
        p = (ApprovalRequest.query.join(Classroom, ApprovalRequest.class_id == Classroom.id)
             .filter(Classroom.teacher_id == current_user.id, ApprovalRequest.status == "pending").count())
    nav_class = nav_child = None
    if current_user.is_authenticated:
        if current_user.role == "teacher":
            c = Classroom.query.filter_by(teacher_id=current_user.id).first()
            nav_class = c.id if c else None
        elif current_user.role == "parent":
            l = Link.query.filter_by(parent_id=current_user.id).first()
            nav_child = l.student_id if l else None
    return {"unread": n, "pending": p, "nav_class": nav_class, "nav_child": nav_child}

# ---------------------------------------------------------------- auth
@app.route("/")
def index():
    return redirect(url_for("dashboard") if current_user.is_authenticated else url_for("login"))

@app.route("/register")
def register():  # public sign-up is disabled: the admin creates all accounts
    flash("Don't have an account? Contact with admin.", "info")
    return redirect(url_for("login"))

@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        u = User.query.filter_by(email=request.form["email"].strip().lower()).first()
        if u and check_password_hash(u.password_hash, request.form["password"]):
            login_user(u)
            return redirect(url_for("dashboard"))
        flash("Wrong password." if u else "No account found for that email.", "danger")
    return render_template("login.html")

@app.route("/logout")
@login_required
def logout():
    logout_user()
    return redirect(url_for("login"))

def pct(a, b):
    return round(100 * a / b) if b else 0

def dash_data():
    """Everything the role dashboard shows (same layout for admin, teacher, parent)."""
    role, today = current_user.role, date.today()
    if role == "admin":
        cls, kids = Classroom.query.all(), Student.query.all()
    elif role == "teacher":
        cls = Classroom.query.filter_by(teacher_id=current_user.id).all()
        kids = [k for c in cls for k in c.students]
    else:
        kids = [l.student for l in Link.query.filter_by(parent_id=current_user.id)]
        cls = list({k.class_id: k.classroom for k in kids if k.classroom}.values())
    cids, sids, cmap = [c.id for c in cls], [k.id for k in kids], {c.id: c for c in cls}

    recs = Attendance.query.filter(Attendance.student_id.in_(sids), Attendance.day >= today - timedelta(days=30)).all() if sids else []
    att = [sum(r.status == x for r in recs) for x in ("Present", "Absent", "Late")]
    att_rate = pct(att[0], sum(att))
    prog = []
    for i in range(4):  # average assessment score per week, oldest first
        end = today - timedelta(days=7 * (3 - i))
        v = (db.session.query(func.avg(Assessment.score)).filter(Assessment.student_id.in_(sids),
             Assessment.day.between(end - timedelta(days=6), end)).scalar() if sids else None)
        prog.append(round(v) if v is not None else None)

    anns = (Announcement.query.filter(Announcement.class_id.in_(cids)).order_by(Announcement.created.desc()).limit(3).all() if cids else [])
    allq = Activity.query.filter(Activity.class_id.in_(cids)) if cids else None
    if role == "parent" and allq is not None:
        allq = allq.filter(or_(Activity.student_id.is_(None), Activity.student_id.in_(sids)))
    all_acts = allq.all() if allq is not None else []
    done_ids = {f.activity_id for f in Feedback.query.filter(Feedback.student_id.in_(sids), Feedback.done.is_(True))} if sids else set()
    upcoming = sorted([a for a in all_acts if not a.due or a.due >= today], key=lambda a: (a.due is None, a.due or today))[:4]

    def due_txt(a):
        if not a.due: return "No due date"
        n = (a.due - today).days
        return "Due today" if n == 0 else f"Due in {n} day" + ("" if n == 1 else "s")
    acts = []
    for a in upcoming:
        c = cmap.get(a.class_id)
        st, tone = (("Done", "ok") if a.id in done_ids else ("Pending", "warn")) if role == "parent" else (due_txt(a), "info")
        acts.append(dict(title=a.title, sub=f"{c.name} {c.section}" if c else "", status=st, tone=tone,
                         due=a.due.strftime("%d %b") if a.due else ""))

    first = current_user.name.split()[0]
    d = dict(role=role, att=att, att_rate=att_rate, prog=prog, anns=anns, acts=acts, items=[], list_title="",
             greet=f"Welcome back, {first}!")
    if role == "admin":
        linked = len({l.student_id for l in Link.query.all()})
        with_t = sum(1 for c in cls if c.teacher_id)
        d.update(sub="Here's what's happening at your school today.",
            stats=[("users", "Total Students", len(kids), "enrolled"),
                   ("user-round", "Total Teachers", User.query.filter_by(role="teacher").count(), "on staff"),
                   ("users-round", "Total Parents", User.query.filter_by(role="parent").count(), "registered"),
                   ("graduation-cap", "Total Classes", len(cls), "running")],
            actions=[("users", "Manage Users", "/admin#users"), ("graduation-cap", "Manage Students", "/admin#students"),
                     ("school", "Class Records", "/teacher"), ("shield-check", "My Requests", "/approvals")],
            overview=[("Classes with a teacher", f"{with_t}/{len(cls)}", pct(with_t, len(cls))),
                      ("Students linked to a parent", f"{linked}/{len(kids)}", pct(linked, len(kids))),
                      ("Attendance rate (30 days)", f"{att_rate}%", att_rate)],
            tip="Changes to teacher records need the class teacher's approval.")
    elif role == "teacher":
        pend = (ApprovalRequest.query.join(Classroom, ApprovalRequest.class_id == Classroom.id)
                .filter(Classroom.teacher_id == current_user.id, ApprovalRequest.status == "pending").count())
        fbq = Feedback.query.join(Activity).filter(Activity.class_id.in_(cids)) if cids else None
        fb_all = fbq.count() if fbq is not None else 0
        fb_open = fbq.filter(Feedback.teacher_reply.is_(None)).count() if fbq is not None else 0
        clear = sum(1 for sid in sids if not skill_gaps(sid))
        base = f"/teacher/class/{cids[0]}" if cids else "/teacher"
        d.update(sub="Here's what's happening in your classes today.",
            stats=[("school", "My Classes", len(cls), "assigned"), ("users", "My Students", len(kids), "in your classes"),
                   ("shield-check", "Pending Approvals", pend, "admin requests"), ("message-circle", "Feedback to Review", fb_open, "from parents")],
            actions=[("calendar-check", "Take Attendance", base + "#t1"), ("clipboard-check", "Assess Skills", base + "#t3"),
                     ("book-open", "Assign Activity", base + "#t4"), ("message-circle", "Send Message", "/messages")],
            overview=[("Attendance rate (30 days)", f"{att_rate}%", att_rate),
                      ("Parent feedback replied", f"{fb_all - fb_open}/{fb_all}", pct(fb_all - fb_open, fb_all)),
                      ("Students with no skill gaps", f"{clear}/{len(kids)}", pct(clear, len(kids)))],
            tip=f"{pend} approval request(s) waiting for you." if pend else "Great job! Keep up the good work!",
            list_title="My classes", items=[dict(name=f"{c.name} {c.section}", sub=f"{len(c.students)} students", url=f"/teacher/class/{c.id}") for c in cls])
    else:
        gaps = sum(len(skill_gaps(sid)) for sid in sids)
        assessed = sum(1 for sid in sids for sk in Skill.query.all()
                       if Assessment.query.filter_by(student_id=sid, skill_id=sk.id).first())
        done_n = sum(1 for a in all_acts if a.id in done_ids)
        d.update(sub="Here's how your child is doing today.",
            stats=[("users", "Children", len(kids), "linked"), ("calendar-check", "Attendance", f"{att_rate}%", "last 30 days"),
                   ("book-open", "Activities Pending", len(all_acts) - done_n, "to complete"), ("trending-up", "Skills to Practise", gaps, "need practice")],
            actions=[("trending-up", "View Progress", f"/child/{kids[0].id}" if kids else "/parent"), ("message-circle", "Message Teacher", "/messages"),
                     ("bell", "Notifications", "/notifications"), ("user-round", "My Profile", "/profile")],
            overview=[("Attendance rate (30 days)", f"{att_rate}%", att_rate),
                      ("Activities completed", f"{done_n}/{len(all_acts)}", pct(done_n, len(all_acts))),
                      ("Skills on track", f"{assessed - gaps}/{assessed}", pct(assessed - gaps, assessed))],
            tip=f"{gaps} skill(s) need extra practice. Open your child's progress for tips." if gaps else "Great job! Keep up the good work!",
            list_title="My children", items=[dict(name=k.name, sub=k.classroom.name if k.classroom else "", url=f"/child/{k.id}") for k in kids])
    return d

@app.route("/dashboard")
@login_required
def dashboard():
    return render_template("dashboard.html", d=dash_data())

@app.route("/profile", methods=["GET", "POST"])
@login_required
def profile():
    if request.method == "POST":
        current_user.name = request.form["name"].strip()
        db.session.commit()
        flash("Profile saved.", "success")
    return render_template("profile.html")

@app.route("/profile/password", methods=["POST"])
@login_required
def change_password():  # every role must enter the current password first
    f = request.form
    if not check_password_hash(current_user.password_hash, f["current"]):
        flash("Current password is wrong.", "danger")
    elif len(f["new"]) < 6:
        flash("New password must be at least 6 characters.", "danger")
    elif f["new"] != f["confirm"]:
        flash("New passwords do not match.", "danger")
    elif f["new"] == f["current"]:
        flash("New password must be different from the current one.", "danger")
    else:
        current_user.password_hash = generate_password_hash(f["new"])
        db.session.commit()
        flash("Password changed.", "success")
    return redirect(url_for("profile"))

# ---------------------------------------------------------------- admin
@app.route("/admin")
@role_required("admin")
def admin():
    return render_template("admin.html", users=User.query.all(),
                           teachers=User.query.filter_by(role="teacher").all(),
                           parents=User.query.filter_by(role="parent").all(),
                           classes=Classroom.query.all(), students=Student.query.all(),
                           links=Link.query.all())

@app.route("/admin/<action>", methods=["POST"])
@role_required("admin")
def admin_action(action):
    f = request.form
    try:
        if action == "user":
            db.session.add(User(name=f["name"], email=f["email"].strip().lower(),
                                password_hash=generate_password_hash(f["password"]), role=f["role"]))
        elif action == "role":
            u = db.get_or_404(User, int(f["user_id"]))
            u.role = f["role"]
            notify(u.id, f"Your role is now: {u.role}")
        elif action == "class":
            db.session.add(Classroom(name=f["name"], section=f["section"], teacher_id=int(f["teacher_id"]) or None))
        elif action == "student":
            db.session.add(Student(name=f["name"], class_id=int(f["class_id"])))
        elif action == "link":
            if not Link.query.filter_by(parent_id=f["parent_id"], student_id=f["student_id"]).first():
                db.session.add(Link(parent_id=int(f["parent_id"]), student_id=int(f["student_id"])))
                notify(int(f["parent_id"]), "A student was linked to your account.")
        db.session.commit()
        flash("Saved.", "success")
    except Exception as e:
        db.session.rollback()
        flash(f"Could not save: {e}", "danger")
    return redirect(url_for("admin"))

EDITABLE = {"user": User, "student": Student, "class": Classroom}

@app.route("/admin/edit/<kind>/<int:oid>", methods=["GET", "POST"])
@role_required("admin")
def admin_edit(kind, oid):
    Model = EDITABLE.get(kind) or abort(404)
    obj = db.get_or_404(Model, oid)
    if request.method == "POST":
        f = request.form
        try:
            if kind == "user":
                email = f["email"].strip().lower()
                other = User.query.filter_by(email=email).first()
                if other and other.id != obj.id: raise ValueError("That email is already used.")
                if f["role"] not in ("admin", "teacher", "parent"): raise ValueError("Invalid role.")
                if obj.id == current_user.id and f["role"] != "admin":
                    raise ValueError("You cannot remove your own admin role.")
                obj.name, obj.email, obj.role = f["name"].strip(), email, f["role"]
            elif kind == "student":
                obj.name, obj.class_id = f["name"].strip(), int(f["class_id"])
            else:
                obj.name, obj.section = f["name"].strip(), f["section"].strip()
                obj.teacher_id = int(f["teacher_id"]) or None
            db.session.commit()
            flash("Changes saved.", "success")
            return redirect(url_for("admin"))
        except (ValueError, KeyError) as e:
            db.session.rollback()
            flash(str(e), "danger")
    return render_template("edit.html", kind=kind, obj=obj, classes=Classroom.query.all(),
                           teachers=User.query.filter_by(role="teacher").all())

# ---------------------------------------------------------------- teacher
@app.route("/teacher")
@role_required("teacher", "admin")
def teacher_home():
    q = Classroom.query if current_user.role == "admin" else Classroom.query.filter_by(teacher_id=current_user.id)
    return render_template("teacher_home.html", classes=q.all())

@app.route("/teacher/class/<int:cid>")
@role_required("teacher", "admin")
def teacher_class(cid):
    c = my_class(cid)
    day = request.args.get("day", date.today().isoformat())
    att = {a.student_id: a.status for a in Attendance.query.filter_by(day=date.fromisoformat(day))}
    exams = Exam.query.filter_by(class_id=cid).all()
    res = {(r.exam_id, r.student_id): r.marks for r in Result.query.join(Exam).filter(Exam.class_id == cid)}
    fb = Feedback.query.join(Activity).filter(Activity.class_id == cid).order_by(Feedback.created.desc()).all()
    can, grants = class_permissions(cid)
    reqs = (ApprovalRequest.query.filter_by(admin_id=current_user.id, class_id=cid)
            .order_by(ApprovalRequest.created.desc()).limit(8).all() if current_user.role == "admin" else [])
    return render_template("teacher_class.html", c=c, can=can, grants=grants, reqs=reqs, labels=ACTIONS,
                           day=day, att=att, exams=exams, res=res,
                           is_weekend=is_weekend(date.fromisoformat(day)), day_name=date.fromisoformat(day).strftime("%A"),
                           last_school_day=prev_school_day(date.fromisoformat(day)).isoformat(),
                           skills=Skill.query.all(), feedback=fb,
                           activities=Activity.query.filter_by(class_id=cid).all(),
                           announcements=Announcement.query.filter_by(class_id=cid).order_by(Announcement.created.desc()).all())

@app.route("/teacher/class/<int:cid>/<action>", methods=["POST"])
@role_required("teacher", "admin")
def teacher_action(cid, action):
    c = my_class(cid)
    f = request.form
    try:
        grant = None
        if current_user.role == "admin":  # admin needs a one-time approval from the class teacher
            if action not in ACTIONS: abort(403)
            raw = f.get("student_id") if action in ("assess", "activity") else None
            sid = int(raw) if raw and raw != "0" else None
            grant = (ApprovalRequest.query.filter_by(admin_id=current_user.id, class_id=cid, action=action, status="approved")
                     .filter(or_(ApprovalRequest.student_id.is_(None), ApprovalRequest.student_id == sid)).first())
            if not grant:
                flash("Teacher approval is required. Send a request first (each approval works once).", "warning")
                return redirect(url_for("teacher_class", cid=cid))
        if action == "attendance":
            day = date.fromisoformat(f["day"])
            if is_weekend(day):
                raise ValueError(f"{day.strftime('%A')} is a weekend. Attendance is not taken on weekends.")
            for s in c.students:
                st = f.get(f"s{s.id}", "Present")
                a = Attendance.query.filter_by(student_id=s.id, day=day).first()
                if a: a.status = st
                else: db.session.add(Attendance(student_id=s.id, day=day, status=st))
                for p in Link.query.filter_by(student_id=s.id):
                    notify(p.parent_id, f"{s.name} was marked {st} on {day}.")
        elif action == "assess":
            s = db.get_or_404(Student, int(f["student_id"]))
            score = int(f["score"])
            if s.class_id != cid or not 0 <= score <= 100:
                raise ValueError("Invalid student or score (0-100).")
            db.session.add(Assessment(student_id=s.id, skill_id=int(f["skill_id"]), score=score, note=f["note"]))
            for p in Link.query.filter_by(student_id=s.id):
                notify(p.parent_id, f"New assessment recorded for {s.name}.")
        elif action == "activity":
            sid = int(f["student_id"]) or None
            a = Activity(class_id=cid, student_id=sid, title=f["title"], description=f["description"],
                         due=date.fromisoformat(f["due"]) if f["due"] else None)
            db.session.add(a)
            targets = [l.parent_id for l in Link.query.filter_by(student_id=sid)] if sid else parents_of_class(cid)
            for p in targets: notify(p, f"New activity: {a.title}")
        elif action == "exam":
            db.session.add(Exam(class_id=cid, title=f["title"], day=date.fromisoformat(f["day"]) if f["day"] else None))
            for p in parents_of_class(cid): notify(p, f"New exam scheduled: {f['title']}")
        elif action == "announce":
            if current_user.role != "teacher": abort(403)
            db.session.add(Announcement(class_id=cid, title=f["title"], body=f["body"]))
            for p in parents_of_class(cid): notify(p, f"Announcement: {f['title']}")
        elif action == "results":
            e = db.get_or_404(Exam, int(f["exam_id"]))
            if e.class_id != cid: abort(403)
            for s in c.students:
                v = f.get(f"m{s.id}")
                if v == "" or v is None: continue
                r = Result.query.filter_by(exam_id=e.id, student_id=s.id).first()
                if r: r.marks = float(v)
                else: db.session.add(Result(exam_id=e.id, student_id=s.id, marks=float(v)))
            if f.get("publish") and not e.published:
                e.published = True
                for p in parents_of_class(cid): notify(p, f"Results published: {e.title}")
        elif action == "reply":
            if current_user.role != "teacher": abort(403)
            fb = db.get_or_404(Feedback, int(f["feedback_id"]))
            if fb.activity.class_id != cid: abort(403)
            fb.teacher_reply = f["reply"]
            for p in Link.query.filter_by(student_id=fb.student_id):
                notify(p.parent_id, f"Teacher replied on '{fb.activity.title}'.")
        if grant:  # approval is consumed: next time admin must ask again
            grant.status, grant.used_at = "used", datetime.now()
            if c.teacher_id:
                notify(c.teacher_id, f"Admin {current_user.name} used the approval: {ACTIONS[action]} in {c.name} {c.section}.")
        db.session.commit()
        flash("Saved.", "success")
    except (ValueError, KeyError) as e:
        db.session.rollback()
        flash(f"Invalid input: {e}", "danger")
    return redirect(request.referrer or url_for("teacher_class", cid=cid))

# ---------------------------------------------------------------- skills + learning tips
def _skill_name(raw, exclude_id=None):
    name = (raw or "").strip()
    if not name or len(name) > 60: raise ValueError("Skill name is required (max 60 characters).")
    other = Skill.query.filter(func.lower(Skill.name) == name.lower()).first()
    if other and other.id != exclude_id: raise ValueError("A skill with that name already exists.")
    return name

def _skill_tip(raw):
    tip = (raw or "").strip()
    if len(tip) > 500: raise ValueError("The tip is too long (max 500 characters).")
    return tip or None

@app.route("/skills")
@role_required("admin", "teacher")
def skills_page():
    used = dict(db.session.query(Assessment.skill_id, func.count(Assessment.id)).group_by(Assessment.skill_id).all())
    return render_template("skills.html", skills=Skill.query.order_by(Skill.id).all(), used=used)

@app.route("/skills/add", methods=["POST"])
@role_required("admin")
def skill_add():
    try:
        db.session.add(Skill(name=_skill_name(request.form.get("name")), tip=_skill_tip(request.form.get("tip"))))
        db.session.commit()
        flash("Skill added. It is now available for assessments.", "success")
    except ValueError as e:
        db.session.rollback(); flash(str(e), "danger")
    return redirect(url_for("skills_page"))

@app.route("/skills/<int:kid>/save", methods=["POST"])
@role_required("admin", "teacher")
def skill_save(kid):
    sk = db.get_or_404(Skill, kid)
    try:
        if current_user.role == "admin":  # only admin may rename; teachers edit the tip only
            sk.name = _skill_name(request.form.get("name"), sk.id)
        sk.tip = _skill_tip(request.form.get("tip"))
        db.session.commit()
        flash(f"Saved: {sk.name}." + ("" if sk.tip else " No tip set, so the generic tip will be shown."), "success")
    except ValueError as e:
        db.session.rollback(); flash(str(e), "danger")
    return redirect(url_for("skills_page"))

@app.route("/skills/<int:kid>/delete", methods=["POST"])
@role_required("admin")
def skill_delete(kid):
    sk = db.get_or_404(Skill, kid)
    n = Assessment.query.filter_by(skill_id=kid).count()
    if n:
        flash(f"Cannot delete '{sk.name}': it is used in {n} assessment(s). Rename it instead.", "danger")
    else:
        db.session.delete(sk); db.session.commit()
        flash("Skill deleted.", "success")
    return redirect(url_for("skills_page"))

# ---------------------------------------------------------------- approvals
@app.route("/teacher/class/<int:cid>/request", methods=["POST"])
@role_required("admin")
def request_access(cid):
    c = db.get_or_404(Classroom, cid)
    f = request.form
    action = f.get("action")
    if action not in ACTIONS: abort(400)
    if not c.teacher_id:
        flash("This class has no teacher to approve. Assign a teacher first.", "danger")
        return redirect(url_for("teacher_class", cid=cid))
    raw = f.get("student_id") if action in ("assess", "activity") else None
    sid = int(raw) if raw and raw != "0" else None
    st = db.session.get(Student, sid) if sid else None
    if sid and (not st or st.class_id != cid): abort(400)
    if ApprovalRequest.query.filter(ApprovalRequest.admin_id == current_user.id, ApprovalRequest.class_id == cid,
            ApprovalRequest.action == action, ApprovalRequest.student_id == sid,
            ApprovalRequest.status.in_(["pending", "approved"])).first():
        flash("You already have a pending or unused approval for this.", "info")
    else:
        db.session.add(ApprovalRequest(admin_id=current_user.id, class_id=cid, student_id=sid, action=action,
                                       note=f.get("note", "")[:255]))
        notify(c.teacher_id, f"Admin {current_user.name} requests permission: {ACTIONS[action]} in {c.name} {c.section}"
                             + (f" for {st.name}" if st else "") + ". Open Approvals.")
        db.session.commit()
        flash("Request sent to the class teacher.", "success")
    return redirect(url_for("teacher_class", cid=cid))

@app.route("/approvals")
@role_required("teacher", "admin")
def approvals():
    q = ApprovalRequest.query
    if current_user.role == "teacher":
        q = q.join(Classroom, ApprovalRequest.class_id == Classroom.id).filter(Classroom.teacher_id == current_user.id)
    else:
        q = q.filter(ApprovalRequest.admin_id == current_user.id)
    return render_template("approvals.html", items=q.order_by(ApprovalRequest.created.desc()).limit(50).all(), labels=ACTIONS)

@app.route("/approvals/<int:rid>/<decision>", methods=["POST"])
@role_required("teacher")
def decide(rid, decision):
    r = db.get_or_404(ApprovalRequest, rid)
    if r.classroom.teacher_id != current_user.id or r.status != "pending" or decision not in ("approve", "deny"):
        abort(403)
    r.status = "approved" if decision == "approve" else "denied"
    r.decided = datetime.now()
    notify(r.admin_id, f"{current_user.name} {r.status} your request: {ACTIONS[r.action]} in {r.classroom.name} {r.classroom.section}."
                       + (" You can use it once." if r.status == "approved" else ""))
    db.session.commit()
    flash(f"Request {r.status}.", "success")
    return redirect(url_for("approvals"))

# ---------------------------------------------------------------- parent + shared child view
@app.route("/parent")
@role_required("parent")
def parent_home():
    kids = [l.student for l in Link.query.filter_by(parent_id=current_user.id)]
    anns = []
    for k in kids:
        anns += Announcement.query.filter_by(class_id=k.class_id).all()
    return render_template("parent_home.html", kids=kids, anns=sorted(anns, key=lambda a: a.created, reverse=True))

@app.route("/child/<int:sid>")
@login_required
def child(sid):
    s = db.get_or_404(Student, sid)
    check_access(s)
    q = Assessment.query.filter_by(student_id=sid)  # report filters: skill + period
    skill, start, end = request.args.get("skill", type=int), request.args.get("start"), request.args.get("end")
    if skill: q = q.filter_by(skill_id=skill)
    if start: q = q.filter(Assessment.day >= date.fromisoformat(start))
    if end: q = q.filter(Assessment.day <= date.fromisoformat(end))
    rows = q.order_by(Assessment.day).all()
    week = date.today() - timedelta(days=7)
    att = (Attendance.query.filter(Attendance.student_id == sid, Attendance.day >= date.today() - timedelta(days=30))
           .order_by(Attendance.day.desc()).all())  # last 30 DAYS (not 30 records)
    wk_att = [a for a in att if a.day >= week]
    acts = Activity.query.filter(Activity.class_id == s.class_id,
                                 (Activity.student_id.is_(None)) | (Activity.student_id == sid)).all()
    fbs = {f.activity_id: f for f in Feedback.query.filter_by(student_id=sid)}
    results = Result.query.join(Exam).filter(Result.student_id == sid, Exam.published.is_(True)).all()
    summary = {"present": sum(a.status == "Present" for a in wk_att), "days": len(wk_att),
               "assessments": sum(r.day >= week for r in rows),
               "done": sum(1 for f in fbs.values() if f.done and f.created.date() >= week)}
    att_stats = {k: sum(a.status == k for a in att) for k in ("Present", "Absent", "Late")}
    att_stats["rate"] = pct(att_stats["Present"], len(att))
    return render_template("child.html", s=s, rows=rows, att=att, att_stats=att_stats, acts=acts, fbs=fbs, results=results,
                           gaps=skill_gaps(sid), skills=Skill.query.all(), summary=summary,
                           sel=dict(skill=skill, start=start or "", end=end or ""))

def band(score):
    return "Excellent" if score >= 80 else "Good" if score >= PASS_MARK else "Needs practice"

@app.route("/child/<int:sid>/report")
@login_required
def report(sid):
    s = db.get_or_404(Student, sid)
    check_access(s)
    today = date.today()
    period = request.args.get("period", "30")
    period = period if period in ("7", "30", "90", "all") else "30"
    start = None if period == "all" else today - timedelta(days=int(period))
    skill_id = request.args.get("skill", type=int)
    skills = Skill.query.all()

    q = Assessment.query.filter_by(student_id=sid)
    if start: q = q.filter(Assessment.day >= start)
    if skill_id: q = q.filter_by(skill_id=skill_id)
    rows = q.order_by(Assessment.day, Assessment.id).all()

    table = []
    for sk in skills:
        if skill_id and sk.id != skill_id: continue
        r = [x for x in rows if x.skill_id == sk.id]
        if r:
            table.append(dict(skill=sk.name, n=len(r), first=r[0].score, last=r[-1].score, avg=round(sum(x.score for x in r) / len(r)),
                              change=r[-1].score - r[0].score, band=band(r[-1].score), gap=r[-1].score < PASS_MARK))
        else:
            table.append(dict(skill=sk.name, n=0))
    scored = [t for t in table if t["n"]]
    overall = round(sum(t["last"] for t in scored) / len(scored)) if scored else None
    improve = round(sum(t["change"] for t in scored) / len(scored)) if scored else None
    highlights = []
    if scored:
        best, low = max(scored, key=lambda t: t["last"]), min(scored, key=lambda t: t["last"])
        gain = max(scored, key=lambda t: t["change"])
        highlights = [("Strongest skill", f"{best['skill']} ({best['last']})", "ok"),
                      ("Most improved", f"{gain['skill']} ({gain['change']:+d})" if gain["change"] > 0 else "No improvement yet", "info"),
                      ("Needs focus", f"{low['skill']} ({low['last']})" if low["last"] < PASS_MARK else "All skills on track", "warn" if low["last"] < PASS_MARK else "ok")]

    labels = sorted({x.day for x in rows})
    sets = []
    for t in scored:
        pts = {x.day: x.score for x in rows if x.skill.name == t["skill"]}
        sets.append(dict(label=t["skill"], data=[pts.get(d) for d in labels]))
    chart = dict(labels=[d.strftime("%d %b") for d in labels], sets=sets,
                 radar_labels=[t["skill"] for t in scored], radar=[t["last"] for t in scored])

    aq = Attendance.query.filter_by(student_id=sid)
    if start: aq = aq.filter(Attendance.day >= start)
    recs = aq.all()
    att = {k: sum(a.status == k for a in recs) for k in ("Present", "Late", "Absent")}
    att["total"], att["rate"] = len(recs), pct(att["Present"], len(recs))

    results = Result.query.join(Exam).filter(Result.student_id == sid, Exam.published.is_(True)).all()
    fbs = {f.activity_id: f for f in Feedback.query.filter_by(student_id=sid)}
    acts = Activity.query.filter(Activity.class_id == s.class_id, (Activity.student_id.is_(None)) | (Activity.student_id == sid)).all()
    done = sum(1 for a in acts if a.id in fbs and fbs[a.id].done)
    return render_template("report.html", s=s, period=period, skill_id=skill_id, skills=skills, start=start, today=today,
                           table=table, overall=overall, improve=improve, highlights=highlights, chart=chart, att=att,
                           results=results, acts=acts, fbs=fbs, done=done, gaps=skill_gaps(sid),
                           notes=[x for x in reversed(rows) if x.note][:6], band=band)

@app.route("/child/<int:sid>/feedback/<int:aid>", methods=["POST"])
@role_required("parent")
def give_feedback(sid, aid):
    s = db.get_or_404(Student, sid)
    check_access(s)
    a = db.get_or_404(Activity, aid)
    if a.class_id != s.class_id: abort(403)
    fb = Feedback.query.filter_by(activity_id=aid, student_id=sid).first() or Feedback(activity_id=aid, student_id=sid)
    fb.done = bool(request.form.get("done"))
    fb.comment = request.form.get("comment", "")
    db.session.add(fb)
    if s.classroom.teacher_id:
        notify(s.classroom.teacher_id, f"Feedback on '{a.title}' for {s.name}.")
    db.session.commit()
    flash("Feedback sent.", "success")
    return redirect(url_for("child", sid=sid))

# ---------------------------------------------------------------- messages + notifications
@app.route("/messages")
@role_required("parent", "teacher")
def messages():
    return render_template("messages.html", people=contacts())

@app.route("/messages/<int:uid>", methods=["GET", "POST"])
@role_required("parent", "teacher")
def thread(uid):
    other = db.get_or_404(User, uid)
    if other.id not in [u.id for u in contacts()]: abort(403)
    if request.method == "POST" and request.form["body"].strip():
        db.session.add(Message(sender_id=current_user.id, receiver_id=uid, body=request.form["body"].strip()))
        notify(uid, f"New message from {current_user.name}")
        db.session.commit()
        return redirect(url_for("thread", uid=uid))
    msgs = Message.query.filter(((Message.sender_id == current_user.id) & (Message.receiver_id == uid)) |
                                ((Message.sender_id == uid) & (Message.receiver_id == current_user.id))).order_by(Message.sent).all()
    return render_template("thread.html", other=other, msgs=msgs)

@app.route("/notifications")
@login_required
def notifications():
    items = Notification.query.filter_by(user_id=current_user.id).order_by(Notification.created.desc()).limit(50).all()
    shown = [(n.text, n.created, n.seen) for n in items]
    for n in items: n.seen = True
    db.session.commit()
    return render_template("notifications.html", items=shown)

@app.errorhandler(403)
def forbidden(e):
    return render_template("base.html", forbidden=True), 403

DEMO = [("Admin", "admin@school.com", "admin123", "admin"),
        ("Ms. Rahman", "teacher@school.com", "teacher123", "teacher"),
        ("Mr. Karim", "parent@school.com", "parent123", "parent")]

def init_db(reset_demo=False):
    """Create tables; add skills and demo data if missing. reset_demo=True resets demo passwords."""
    db.create_all()
    if "tip" not in [c["name"] for c in inspect(db.engine).get_columns("skill")]:  # upgrade an older database
        db.session.execute(text("ALTER TABLE skill ADD COLUMN tip TEXT"))
        db.session.commit()
    if Skill.query.count() == 0:  # first run only: never re-create skills the admin renamed or deleted
        for n in SUGGESTIONS:
            db.session.add(Skill(name=n, tip=SUGGESTIONS[n]))
    for sk in Skill.query.filter(Skill.tip.is_(None)):  # fill only missing tips, never overwrite edits
        if sk.name in SUGGESTIONS: sk.tip = SUGGESTIONS[sk.name]
    first_run = User.query.count() == 0
    for name, email, pw, role in DEMO:
        u = User.query.filter_by(email=email).first()
        if u is None:
            u = User(email=email, name=name, role=role, password_hash=generate_password_hash(pw))
            db.session.add(u)
        elif reset_demo:
            u.name, u.role, u.password_hash = name, role, generate_password_hash(pw)
    db.session.commit()
    if first_run:  # sample class, child, assessments, activity
        t = User.query.filter_by(email="teacher@school.com").first()
        p = User.query.filter_by(email="parent@school.com").first()
        c = Classroom(name="Nursery", section="A", teacher_id=t.id)
        db.session.add(c); db.session.flush()
        s1, s2 = Student(name="Ayaan Karim", class_id=c.id), Student(name="Mira Das", class_id=c.id)
        db.session.add_all([s1, s2]); db.session.flush()
        db.session.add(Link(parent_id=p.id, student_id=s1.id))
        for i, (sk, sc) in enumerate([(1, 55), (2, 80), (3, 70), (4, 45)]):
            db.session.add(Assessment(student_id=s1.id, skill_id=sk, score=sc, day=school_day(date.today() - timedelta(days=i))))
        for i in range(30):  # 30 days of attendance (school days only)
            if is_weekend(date.today() - timedelta(days=i)): continue
            for stu, bad in ((s1, i % 11 == 3), (s2, i % 13 == 5)):
                st = "Absent" if bad else ("Late" if stu is s1 and i % 7 == 2 else "Present")
                db.session.add(Attendance(student_id=stu.id, day=date.today() - timedelta(days=i), status=st))
        for off, vals in ((7, (52, 70, 62, 42)), (14, (48, 60, 55, 40)), (21, (40, 50, 45, 35))):
            for k, sc in enumerate(vals):
                db.session.add(Assessment(student_id=s1.id, skill_id=k + 1, score=sc, day=school_day(date.today() - timedelta(days=off + k))))
        db.session.add(Activity(class_id=c.id, title="Count 10 objects at home",
                                description="Count toys or fruits.", due=date.today() + timedelta(days=3)))
        db.session.commit()

with app.app_context():
    init_db()

if __name__ == "__main__":
    print("Using database:", app.config["SQLALCHEMY_DATABASE_URI"])
    print("Demo logins: admin@school.com/admin123  teacher@school.com/teacher123  parent@school.com/parent123")
    app.run(debug=True)
