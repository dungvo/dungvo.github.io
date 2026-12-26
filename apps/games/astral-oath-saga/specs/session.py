"""Spec Kit session adapter for the AOS subproject. Standard library only."""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent
STATE = ROOT / "state.json"


def validate(s):
    if s["version"] != 1 or not s["branch"] or not s["pr"]:
        raise ValueError("Missing branch/PR")
    ids = set()
    for task in s["tasks"]:
        key = task["id"]
        if not re.fullmatch(r"T[0-9]{3}", key) or key in ids:
            raise ValueError("Duplicate or invalid task")
        ids.add(key)
        if task["status"] not in ("ready", "doing", "blocked", "done"):
            raise ValueError("Unknown status")
        if task["status"] == "done" and not task.get("evidence"):
            raise ValueError("Missing evidence")
    current = next(t for t in s["tasks"] if t["id"] == s["current"])
    active = [t for t in s["tasks"] if t["status"] == "doing"]
    if active and active != [current]:
        raise ValueError("Resume active task first")
    if current["status"] == "done" or not s["next"].strip():
        raise ValueError("Choose an unfinished task and next action")
    if not re.fullmatch(r"[0-9]{3}-[a-z0-9-]+", s["feature"]):
        raise ValueError("Invalid feature")
    if not re.fullmatch("[0-9a-f]{40}", s["source"]):
        raise ValueError("Use a full gameplay SHA")
    return current


def render(s):
    t = validate(s)
    feature = s["feature"]
    folder = ROOT / feature
    for name in ("spec.md", "plan.md"):
        if not (folder / name).read_text().strip():
            raise ValueError(name)
    status = f"""# {s['map']} · {t['id']} · {t['status']}

[PR #{s['pr']}](https://github.com/dungvo/dungvo.github.io/pull/{s['pr']}) · `{s['branch']}`

**Làm tiếp** — {s['next']}

**Mã gameplay đã ghi nhận** — `{s['source']}`. Kiểm tra lại HEAD và CI trước khi sửa.

**Đã kiểm tra** — {s['verified']}

**Còn vướng** — {s['blockers']}

[Đặc tả]({feature}/spec.md) · [Kế hoạch]({feature}/plan.md) · [Việc cần làm]({feature}/tasks.md) · [Lịch sử](../HANDOFF.md)

## Nhật ký phiên
"""
    tasks = f"# {s['map']} · Công việc\n"
    for item in s["tasks"]:
        box = "x" if item["status"] == "done" else " "
        tasks += f"\n- [{box}] {item['id']} [{item['status']}] {item['title']}\n"
        if item.get("evidence"):
            tasks += "  - " + item["evidence"] + "\n"
    for entry in reversed(s["journal"]):
        status += "\n- " + entry + "\n"
    return {ROOT / "CURRENT.md": status, folder / "tasks.md": tasks}


def update(s, a):
    t = validate(s)
    if a.task != t["id"]:
        raise ValueError("Stale task")
    if a.command == "plan":
        if t["status"] == "blocked":
            raise ValueError("Resolve blocker and update state first")
        t["status"] = "doing"
        s["journal"].append(f"{a.task} · {a.idea} · {a.plan} · Đạt khi {a.accept}")
        s["next"] = a.plan
    else:
        if t["status"] != "doing":
            raise ValueError("Plan first")
        if a.status == "done" and (not a.source or not a.evidence.strip()):
            raise ValueError("Supply tested code SHA and evidence")
        if a.source:
            s["source"] = a.source
        t["status"] = a.status
        t["evidence"] = a.evidence
        s.update(current=a.next_task, next=a.action, blockers=a.blockers, verified=a.evidence)
        s["journal"].append(f"{a.task} · {a.status} · {a.evidence} · {a.blockers} · Tiếp {a.next_task} — {a.action}")
    validate(s)


def main():
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="command", required=True)
    for cmd in ("status", "check", "sync"):
        sub.add_parser(cmd)
    start = sub.add_parser("plan")
    stop = sub.add_parser("handoff")
    for parser, fields in [(start, "task idea plan accept"), (stop, "task evidence blockers next-task action")]:
        for field in fields.split():
            parser.add_argument("--" + field, required=True)
    stop.add_argument("--source")
    stop.add_argument("--status", choices=["done", "doing", "blocked"], required=True)
    args = p.parse_args()
    if not STATE.exists():
        p.error("Open ../SPEC-HANDOFF.md and check out the active PR first")
    raw = STATE.read_text()
    s = json.loads(raw)
    if any(isinstance(v, str) and not v.strip() for v in vars(args).values()):
        p.error("Blank field")
    if args.command in ("plan", "handoff"):
        update(s, args)
    files = render(s)
    if args.command in ("status", "check"):
        if args.command == "status":
            print(next(iter(files.values())))
        for path, value in files.items():
            if not path.exists() or path.read_text() != value:
                p.error("Stale file " + str(path))
        print("OK", s["current"])
        return
    if raw != STATE.read_text():
        p.error("State changed, reload first")
    STATE.write_text(json.dumps(s, ensure_ascii=False, indent=2) + "\n")
    for path, value in files.items():
        path.write_text(value)


if __name__ == "__main__":
    main()
