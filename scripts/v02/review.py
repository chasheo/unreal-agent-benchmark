"""Blind review, evidence binding, public projection and denominator checks."""
import re
import secrets
import shutil
from controller import (ARMS, SUITE, amount, finance, identifier, inventory, load,
                        require, sha, stamp, task_input, write)

STATES = ("pass", "fail", "unknown", "not_run")
STATUS = ("completed", "interrupted", "unverified", "error", "not_run")
CHOICES = ("left", "right", "tie", "unknown")


def checks(suite, task, n):
    result = dict(list(suite["gates"].items())[:3 if n == 1 else 6])
    for step in suite["tasks"][task][:n]:
        result.update(step["checks"])
    return result


def template(items):
    return {k: {"status": "not_run", "file": None, "observation": ""} for k in items}


def rows(state, plan):
    suite = load(SUITE)
    require(plan["suite_sha256"] == stamp(suite), "suite changed since dispatch")
    for arm in ARMS:
        for n in (1, 2):
            path = state / arm / str(n)
            row = load(path / "turn.json")
            if row["snapshot"]:
                manifest = load(path / "manifest.json")
                require(row["snapshot"] == stamp(manifest) and inventory(path / "snapshot") == manifest,
                        "submitted files changed")
            yield arm, n, path, row


def make_kit(state):
    plan = load(state / "plan.json")
    suite = load(SUITE)
    kit = state / "kit"
    submissions = list(rows(state, plan))
    kit.mkdir()
    order = list(ARMS)
    secrets.SystemRandom().shuffle(order)
    key = dict(zip(order, ("left", "right")))
    bindings = {}
    for arm, n, path, row in submissions:
        code = f"{key[arm]}-{n}"
        items = checks(suite, plan["task"], n)
        bindings[code] = row["snapshot"]
        if row["snapshot"]:
            shutil.copytree(path / "snapshot", kit / code / "submission", symlinks=True)
            require(stamp(inventory(kit / code / "submission")) == row["snapshot"], "copy mismatch")
        write(kit / code / "card.json", dict(snapshot=row["snapshot"], requirements=items,
                                             attempts_per_path=2))
        for role in ("one", "two", "tie_break"):
            write(kit / code / (role + ".json"), dict(reviewer=None, snapshot=row["snapshot"],
                                                      checks=template(items)))
    write(state / "key.json", dict(side=key, bindings=bindings, plan=stamp(plan)))
    for n in (1, 2):
        for i in range(3):
            write(kit / f"visual-{n}-{i+1}.json", dict(
                reviewer=None, left=bindings[f"left-{n}"], right=bindings[f"right-{n}"],
                frames=None, votes=dict.fromkeys(suite["visual"], "unknown")))


def evidence(folder, ref):
    require(isinstance(ref, str) and ref, "evidence required")
    path = (folder / ref).resolve()
    require(path.is_relative_to(folder.resolve()) and path.is_file() and path.stat().st_size > 0,
            "evidence must be a non-empty local file under the evidence directory")
    return sha(path)


def inspect_card(kit, code, items, snapshot):
    votes = []
    seen = set()
    for role in ("one", "two", "tie_break"):
        form = load(kit / code / (role + ".json"))
        require(form["snapshot"] == snapshot and set(form["checks"]) == set(items), "wrong review form")
        voter = form["reviewer"]
        if voter:
            require(identifier(voter) not in seen, "duplicate reviewer")
            seen.add(voter)
        result = {}
        for k, line in form["checks"].items():
            value = line["status"]
            require(value in STATES, "invalid check state")
            proof = None
            if value in ("pass", "fail"):
                require(snapshot and voter and line["observation"].strip(), "unbound verdict")
                proof = evidence(kit / code / "evidence", line["file"])
            result[k] = [value, proof]
        votes.append(result)
    return {k: [v[k] for v in votes] for k in items}


def verdict(ballots):
    labels = [vote[0] for vote in ballots]
    for label in ("pass", "fail"):
        if labels.count(label) >= 2 and "not_run" not in labels[:2]:
            return label
    return "not_run" if all(t == "not_run" for t in labels) else "unknown"


def visuals(kit, n, key, suite):
    result = []
    seen = set()
    for i in range(1, 4):
        form = load(kit / f"visual-{n}-{i}.json")
        require(all(form[s] == key["bindings"][f"{s}-{n}"] for s in ("left", "right")),
                "wrong comparison pair")
        require(set(form["votes"]) == set(suite["visual"]) and
                all(v in CHOICES for v in form["votes"].values()), "invalid visual ballot")
        proof = None
        if set(form["votes"].values()) != {"unknown"}:
            require(form["left"] and form["right"] and identifier(form["reviewer"]) not in seen,
                    "visuals require two submissions and independent reviewers")
            seen.add(form["reviewer"])
            proof = evidence(kit / "frames", form["frames"])
        result.append(dict(votes=form["votes"], frames_sha256=proof))
    return result


def public_extensions(value):
    if value is None:
        return None
    require(isinstance(value, list), "extensions must be observed records or null")
    result = []
    for ext in value:
        require(ext["status"] in ("failed", "installed", "used"), "invalid extension status")
        result.append({k: identifier(ext[k]) for k in ("name", "version", "status")})
    return result


def project(state):
    plan, key = load(state / "plan.json"), load(state / "key.json")
    suite, kit = load(SUITE), state / "kit"
    require(key["plan"] == stamp(plan), "plan changed")
    report = {k: plan[k] for k in ("version", "task", "pair", "campaign", "simulated",
                                   "suite_sha256", "config_sha256", "registered", "order")}
    report.update(engine=plan["environments"]["codex"]["engine"], left=next(
        a for a in ARMS if key["side"][a] == "left"), arms={})
    for arm in ARMS:
        env = plan["environments"][arm]
        report["arms"][arm] = dict(start_sha256=env["start_sha256"], turns=[], **{
            k: env["proof"][k] for k in ("machine", "image", "policy", "product", "model", "effort",
                                         "baseline", "inventory_sha256", "evidence_sha256")})
    for arm, n, path, row in rows(state, plan):
        code = f"{key['side'][arm]}-{n}"
        require(row["snapshot"] == key["bindings"][code], "changed anonymous submission")
        review = inspect_card(kit, code, checks(suite, plan["task"], n), row["snapshot"])
        result = {k: row[k] for k in ("status", "duration_s", "snapshot",
                                      "prompt_sha256", "tokens", "estimated_model_usd", "billed_usd", "koin")}
        result["extensions"] = public_extensions(row["extensions"])
        result["reviews"] = review
        result["bill_sha256"] = (load(path / "freeze.json").get("bill_sha256")
                                 if row["billed_usd"] is not None else None)
        report["arms"][arm]["turns"].append(result)
    report["visual"] = [visuals(kit, n, key, suite) for n in (1, 2)]
    validate(report, allow_demo=True)
    return report


def passed(row):
    return (row["status"] == "completed" and bool(row["snapshot"]) and
            all(verdict(v) == "pass" for v in row["reviews"].values()))


def digest(value):
    require(isinstance(value, str) and re.fullmatch("[0-9a-f]{64}", value), "missing SHA-256")


def fields(obj, keys):
    require(isinstance(obj, dict) and set(obj) == set(keys.split()), "wrong public fields")


def validate(report, allow_demo=False):
    import datetime
    import hashlib
    suite = load(SUITE)
    fields(report, "version task pair campaign simulated suite_sha256 config_sha256 registered "
                   "order engine left arms visual")
    require(report["version"] == "0.2" and report["suite_sha256"] == stamp(suite), "wrong version")
    require(type(report["simulated"]) is bool and (allow_demo or not report["simulated"]), "simulation")
    require(type(report["pair"]) is int and report["pair"] > 0, "invalid pair")
    require(report["order"] == list(ARMS if report["pair"] % 2 else ARMS[::-1]), "wrong order")
    require(report["left"] in ARMS and report["task"] in suite["tasks"], "unknown assignment")
    require(report["engine"][:2] == [5, 9] and len(report["engine"]) == 4 and
            all(type(x) is int and x >= 0 for x in report["engine"]), "invalid engine")
    digest(report["config_sha256"])
    identifier(report["campaign"])
    datetime.datetime.fromisoformat(report["registered"])
    fields(report["arms"], "codex seele")
    for k in ("machine", "image", "policy"):
        require(report["arms"]["codex"][k] == report["arms"]["seele"][k], "unmatched conditions")
    for arm in report["arms"].values():
        fields(arm, "start_sha256 turns machine image policy product model effort baseline "
                    "inventory_sha256 evidence_sha256")
        for k in ("machine", "image", "policy", "product", "model", "effort", "baseline"):
            identifier(arm[k])
        for k in ("start_sha256", "inventory_sha256", "evidence_sha256"):
            digest(arm[k])
        require(len(arm["turns"]) == 2, "incomplete pair")
        for n, row in enumerate(arm["turns"], 1):
            fields(row, "status duration_s snapshot prompt_sha256 tokens estimated_model_usd "
                        "billed_usd koin extensions reviews bill_sha256")
            prompt = task_input(suite, report["task"], n)
            require(row["prompt_sha256"] == hashlib.sha256(prompt.encode()).hexdigest(), "prompt drift")
            require(row["status"] in STATUS, "invalid state")
            if row["snapshot"] is not None:
                digest(row["snapshot"])
            if row["status"] == "not_run":
                require(row["duration_s"] is None and row["snapshot"] is None, "invalid skipped turn")
            else:
                require(amount(row["duration_s"]), "missing clock")
            if row["status"] == "completed":
                require(row["snapshot"], "unsealed submission")
            for k in ("billed_usd", "estimated_model_usd", "koin"):
                require(row[k] is None or amount(row[k]), "invalid cost")
            if row["billed_usd"] is not None:
                digest(row["bill_sha256"])
            else:
                require(row["bill_sha256"] is None, "orphan bill")
            require(finance({"usage": row["tokens"]}, {}, None)["tokens"] == row["tokens"], "usage")
            require(row["extensions"] == public_extensions(row["extensions"]), "extension disclosure")
            require(set(row["reviews"]) == set(checks(suite, report["task"], n)), "missing checks")
            for ballots in row["reviews"].values():
                require(len(ballots) == 3, "two judges and an optional tie break required")
                for label, proof in ballots:
                    require(label in STATES, "invalid vote")
                    if label in ("pass", "fail"):
                        require(row["snapshot"], "unbound check")
                        digest(proof)
                    else:
                        require(proof is None, "orphan evidence")
    require(len(report["visual"]) == 2, "missing visual reviews")
    for n, group in enumerate(report["visual"]):
        require(len(group) == 3, "need three visual slots")
        for ballot in group:
            fields(ballot, "votes frames_sha256")
            require(set(ballot["votes"]) == set(suite["visual"]) and
                    all(v in CHOICES for v in ballot["votes"].values()), "visual vote")
            if set(ballot["votes"].values()) != {"unknown"}:
                digest(ballot["frames_sha256"])
                require(all(a["turns"][n]["snapshot"] for a in report["arms"].values()), "no pair")
            else:
                require(ballot["frames_sha256"] is None, "orphan frames")


def summarize(reports):
    """Never pool tasks, model snapshots, hardware classes or simulated and real results."""
    groups, seen = {}, set()
    for r in reports:
        validate(r, allow_demo=True)
        identity = (r["campaign"], r["task"], r["pair"])
        require(identity not in seen, "duplicate pair")
        seen.add(identity)
        for name, arm in r["arms"].items():
            conditions = [{k: a[k] for k in ("model", "effort", "product", "baseline", "image",
                                               "machine", "policy", "start_sha256")}
                          for a in (r["arms"][s] for s in ARMS)]
            key = (r["simulated"], r["campaign"], r["task"], stamp([r["engine"], conditions]), name)
            bucket = groups.setdefault(key, [])
            left = name == r["left"]
            votes = [b["votes"]["overall"] for b in r["visual"][1]]
            preference = None
            if "unknown" not in votes:
                preference = votes.count("left" if left else "right") > 1
            bucket.append((arm, preference))
    lines = ["|Mode|Campaign|Task|Config|Arm|Model|N|First|Final|Both|Retained|Seconds (recorded turns)|USD billed (known pairs)|Visual majority|",
             "|---|---|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|"]
    for (demo, campaign, task, lock, name), samples in sorted(groups.items()):
        pairs = [a["turns"] for a, _ in samples]
        first = sum(passed(a) for a, _ in pairs)
        final = sum(passed(b) for _, b in pairs)
        both = sum(passed(a) and passed(b) for a, b in pairs)
        known = [sum(t["billed_usd"] for t in pair) for pair in pairs
                 if all(t["billed_usd"] is not None for t in pair)]
        measured = [t["duration_s"] for pair in pairs for t in pair if t["duration_s"] is not None]
        seconds = f"{sum(measured):.3f} ({len(measured)}/{2 * len(pairs)})" if measured else "unknown"
        votes = [v for _, v in samples if v is not None]
        billed = f"{sum(known):.4f} ({len(known)}/{len(samples)})" if known else "unknown"
        retention = f"{both}/{first}" if first else "n/a"
        mode = "SIMULATION" if demo else "trial"
        lines.append(f"|{mode}|{campaign}|{task}|{lock[:10]}|{name}|{samples[0][0]['model']}|"
                     f"{len(pairs)}|{first}|{final}|{both}|{retention}|{seconds}|{billed}|"
                     f"{sum(votes)}/{len(votes)}|")
    lines += ["", "|Campaign|Task|Pair|Arm|Turn|Status|Seconds|Billed USD|Est. model USD|Koin|Checks passed|Failures|Unresolved|",
              "|---|---|---:|---|---:|---|---:|---:|---:|---:|---:|---|---|"]
    for report in reports:
        for name in ARMS:
            for n, row in enumerate(report["arms"][name]["turns"], 1):
                states = {k: verdict(v) for k, v in row["reviews"].items()}
                counts = sum(s == "pass" for s in states.values())
                failed = ", ".join(k for k, s in states.items() if s == "fail")
                pending = ", ".join(k for k, s in states.items() if s in ("unknown", "not_run"))
                cells = [report["campaign"], report["task"], report["pair"], name, n,
                         row["status"], row["duration_s"], row["billed_usd"], row["estimated_model_usd"],
                         row["koin"], f"{counts}/{len(states)}", failed, pending]
                lines.append("|" + "|".join(str(x) if x is not None else "unknown" for x in cells) + "|")
    return "\n".join(lines)
