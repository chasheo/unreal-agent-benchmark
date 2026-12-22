"""UE 5.9 whole-product trial controller. Raw state stays on the controller."""
import datetime
import hashlib
import json
import math
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import time
import tomllib
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[2]
SUITE = ROOT / "benchmark/v0.2/suite.json"
ARMS = ("codex", "seele")
PROBES = ("gpu", "official_mcp", "python", "asset_import_reopen", "build_launch",
          "clean_session", "stock_start", "isolated", "extension_access")
TOKEN_KEYS = ("input_tokens", "cached_input_tokens", "output_tokens")


def require(value, message):
    if not value:
        raise ValueError(message)


def load(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("x", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, indent=2, ensure_ascii=False, allow_nan=False)
        f.write("\n")


def sha(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def stamp(data):
    return hashlib.sha256(json.dumps(data, sort_keys=True, separators=(",", ":")).encode()).hexdigest()


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def task_input(suite, task, n):
    req = suite["tasks"][task][n-1]
    return (suite["instructions"] + "\n\n" if n == 1 else "") + req["prompt"]


def identifier(s):
    require(isinstance(s, str) and re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9._+-]{0,79}", s),
            "use short, public, non-sensitive version identifiers")
    return s


def amount(n):
    return type(n) in (int, float) and math.isfinite(n) and n >= 0


def inventory(folder):
    """Hash the entire submitted tree including builds under Saved. No linked external data."""
    rows = {}
    require(folder.is_dir(), "missing submission directory")
    for base, dirs, files in os.walk(folder, onerror=raise_io):
        for name in sorted(dirs + files):
            p = Path(base) / name
            require(not p.is_symlink() and not p.is_junction(), "linked submission")
            if name in files:
                require(p.is_file(), "non-regular submission")
                rows[p.relative_to(folder).as_posix()] = sha(p)
    return rows


def raise_io(error):
    raise error


def isolated(paths):
    for i, p in enumerate(paths):
        for other in paths[:i]:
            require(not p.is_relative_to(other) and not other.is_relative_to(p),
                    "controller, checkout and participant roots must be disjoint")


def execute(argv, cwd, payload, log, env=None):
    require(isinstance(argv, list) and argv and all(isinstance(x, str) for x in argv),
            "command must be an argv array")
    with log.open("xb") as out, log.with_suffix(".err").open("xb") as err:
        with subprocess.Popen(argv, cwd=cwd, env=env, stdin=subprocess.PIPE, stdout=out,
                              stderr=err, start_new_session=os.name != "nt") as proc:
            try:
                proc.communicate(payload.encode())
            except BaseException:
                if os.name == "nt":
                    subprocess.run(["taskkill", "/T", "/F", "/PID", str(proc.pid)],
                                   capture_output=True, check=False)
                else:
                    try:
                        os.killpg(proc.pid, signal.SIGKILL)
                    except ProcessLookupError:
                        pass
                proc.kill()
                proc.wait()
                raise
    return "completed" if proc.returncode == 0 else "error"


def hook(spec, op, state, **fields):
    # Trusted host hook. The participant never receives the judge directory or next prompt.
    path = state / (op + ".json")
    request = dict(op=op, workspace=str(Path(spec["workspace"]).resolve()), **fields)
    status = execute(spec["host"], state, json.dumps(request), path)
    require(status == "completed", f"host {op} failed")
    return load(path)


def check_proof(proof, arm):
    checks = PROBES + (("no_extra_preinstalls", "fab") if arm == "codex"
                       else ("production_skills", "production_scripts", "product_mcp", "multi_source"))
    require(all(proof.get(k) is True for k in checks), f"{arm} qualification incomplete")
    for k in ("inventory_sha256", "evidence_sha256"):
        require(re.fullmatch("[0-9a-f]{64}", proof[k]), "missing host evidence digest")
    for k in ("machine", "image", "policy", "product", "model", "effort", "baseline"):
        identifier(proof[k])
    require(proof["project"] == ("SimpleGame" if arm == "seele" else "Epic Third Person Blueprint"),
            "wrong template")


def codex_profile(home):
    # Dedicated local station profile. Authentication is configured outside the project.
    with (home / "config.toml").open("rb") as f:
        config = tomllib.load(f)
    allowed = {"mcp_servers", "sandbox_mode", "sandbox_workspace_write", "approval_policy",
               "windows", "model", "model_reasoning_effort"}
    require(config.keys() <= allowed, "unexpected Codex instructions, profiles or integrations")
    servers = config.get("mcp_servers", {})
    require(len(servers) == 1, "need one official MCP server at launch")
    server, = servers.values()
    url = urlsplit(server.get("url", ""))
    require(url.scheme == "http" and url.hostname in ("localhost", "127.0.0.1", "::1")
            and url.port and url.path == "/mcp" and server.get("enabled", True) is True
            and "command" not in server, "expected the local UE MCP server")


def starter(arm, cwd):
    projects = list(cwd.glob("*.uproject"))
    require(len(projects) == 1 and (cwd / "Content").is_dir(), "need one staged project")
    project = projects[0]
    if arm == "codex":
        require(not any(cwd.glob("Plugins/**/*.uplugin")), "extra project plugins")
        require((cwd / "Content/ThirdPerson/Lvl_ThirdPerson.umap").is_file(),
                "missing stock Third Person map")
        for pack in ("Characters", "Input", "LevelPrototyping"):
            require(any((cwd / "Content" / pack).rglob("*.uasset")),
                    f"create the project in the UE wizard, missing shared pack {pack}")
        require(not any((cwd / "Content").glob("Variant_*")), "use the standard no-variant template")
    else:
        require(project.stem == "SimpleGame", "production project required")
        require(any(cwd.glob("Plugins/**/*.uplugin")), "production plugins missing")
    return project


def prepare(cfg, state, suite, simulated):
    state.mkdir(parents=True, exist_ok=False)
    workspaces = [Path(cfg[a]["workspace"]).resolve() for a in ARMS]
    isolated([ROOT, state, *workspaces])
    record = {}
    for arm, cwd in zip(ARMS, workspaces):
        spec = cfg[arm]
        if not simulated:
            require(Path(spec["workspace"]).is_absolute(), "use absolute workspace paths")
        (state / arm).mkdir()
        proof = hook(spec, "prepare", state / arm, arm=arm, requirements=suite["arms"][arm],
                     model=identifier(spec["model"]), effort=identifier(spec["effort"]))
        check_proof(proof, arm)
        require(proof["model"] == spec["model"] and proof["effort"] == spec["effort"], "model drift")
        require(bool(proof.get("simulated")) == simulated, "wrong execution mode")
        version = load(Path(spec["engine"]) / "Engine/Build/Build.version")
        engine = [version[k] for k in ("MajorVersion", "MinorVersion", "PatchVersion", "Changelist")]
        require(engine[:2] == [5, 9] and all(type(n) is int and n >= 0 for n in engine), "need UE 5.9")
        starter(arm, cwd)
        if arm == "codex":
            for parent in ([cwd] if simulated else [cwd, *cwd.parents]):
                for item in ("AGENTS.md", "AGENTS.override.md", ".agents", ".claude", ".codex"):
                    require(not (parent / item).exists(), "inherited project policy")
            home = Path(spec["home"]).resolve()
            isolated([ROOT, state, *workspaces, home])
            require((home / "config.toml").is_file(), "use an isolated home with official MCP configured")
            codex_profile(home)
            for item in ("AGENTS.md", "AGENTS.override.md", "sessions", "memories", "skills", "plugins"):
                require(not (home / item).exists(), "dirty Codex home")
        record[arm] = dict(proof=proof, engine=engine, start_sha256=stamp(inventory(cwd)))
    for field in ("image", "machine", "policy"):
        require(record["codex"]["proof"][field] == record["seele"]["proof"][field],
                f"unmatched {field} class")
    require(record["codex"]["engine"] == record["seele"]["engine"], "unmatched UE builds")
    return record


def codex_command(spec, session):
    cmd = [spec["executable"], "exec"]
    if session:
        cmd.append("resume")
    cmd += ["--json", "--skip-git-repo-check", "-m", spec["model"], "-c",
            "model_reasoning_effort=" + json.dumps(spec["effort"])]
    return cmd + ([session] if session else []) + ["-"]


def codex_response(log):
    result, usage = {}, []
    for line in log.read_text(encoding="utf-8-sig").splitlines():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        if event.get("type") == "thread.started":
            result["session"] = event["thread_id"]
        if event.get("type") == "turn.completed":
            usage.append(event.get("usage"))
    if len(usage) == 1:
        result["usage"] = usage[0]
    result["finished"] = len(usage) == 1
    return result


def finance(reply, receipt, rates):
    tokens = reply.get("usage")
    if not isinstance(tokens, dict) or not all(type(tokens.get(k)) is int and tokens[k] >= 0
                                               for k in TOKEN_KEYS):
        tokens = None
    if tokens:
        tokens = {k: tokens[k] for k in TOKEN_KEYS}
        require(tokens["cached_input_tokens"] <= tokens["input_tokens"], "invalid cached tokens")
    estimate = None
    if rates is not None and tokens:
        require(len(rates) == 3 and all(amount(n) for n in rates), "invalid rates")
        inp, cached, out = (tokens[k] for k in TOKEN_KEYS)
        estimate = ((inp - cached) * rates[0] + cached * rates[1] + out * rates[2]) / 1_000_000
    # Only an independently reconciled, all-in bill is included in paid totals.
    bill = receipt.get("total_usd")
    if bill is not None:
        require(amount(bill) and re.fullmatch("[0-9a-f]{64}", receipt["bill_sha256"]), "invalid bill")
    units = receipt.get("koin")
    require(units is None or amount(units), "invalid Koin")
    return dict(tokens=tokens, estimated_model_usd=estimate, billed_usd=bill, koin=units)


def seal(workspace, state):
    before = inventory(workspace)
    dest = state / "snapshot"
    shutil.copytree(workspace, dest, symlinks=True)
    require(before == inventory(dest) == inventory(workspace), "mutable snapshot")
    write(state / "manifest.json", before)
    return stamp(before)


def turn(arm, spec, state, prompt, session, simulated):
    cwd = Path(spec["workspace"]).resolve()
    state.mkdir()
    log = state / "events.jsonl"
    row = dict(started=None, ended=None, prompt_sha256=hashlib.sha256(prompt.encode()).hexdigest(),
               status="not_run", duration_s=None, snapshot=None, extensions=None,
               **finance({}, {}, None))
    if session is False:
        write(state / "turn.json", row)
        return row, False
    is_codex = arm == "codex" and not simulated
    # Participant processes do not inherit controller credentials.
    public_env = ("PATH", "PATHEXT", "SystemRoot", "COMSPEC", "USERPROFILE", "HOME", "TEMP",
                  "TMP", "LOCALAPPDATA", "APPDATA", "PROGRAMDATA", "ProgramFiles",
                  "ProgramFiles(x86)", "USERDOMAIN", "USERNAME", "SYSTEMDRIVE")
    env = {k: os.environ[k] for k in (*public_env, *spec.get("pass_env", [])) if k in os.environ}
    env["PYTHONUTF8"] = "1"
    if is_codex:
        env["CODEX_HOME"] = str(Path(spec["home"]).resolve())
        argv, payload = codex_command(spec, session), prompt
    else:
        argv = spec["agent"]
        payload = json.dumps(dict(prompt=prompt, session=session,
                                  model=spec["model"], effort=spec["effort"]), ensure_ascii=False)
    row["started"] = now()
    write(state / "dispatch.json", row)  # immutable dispatch marker, never automatically redispatch
    start = time.monotonic()
    try:
        row["status"] = execute(argv, cwd, payload, log, env)
    except OSError:
        row["status"] = "error"
    except KeyboardInterrupt:
        row["status"] = "interrupted"
    row["duration_s"] = round(time.monotonic() - start, 3)
    row["ended"] = now()
    try:
        receipt = hook(spec, "freeze", state, started=row["started"], ended=row["ended"],
                       status=row["status"], session=session)
        require(receipt.get("stopped") is True, "writer still running")
        row["snapshot"] = seal(cwd, state)
        reply = {}
        if log.exists() and log.stat().st_size:
            try:
                reply = codex_response(log) if is_codex else load(log)
            except (UnicodeError, ValueError):
                reply = {}
        if not reply.get("finished") and row["status"] == "completed":
            row["status"] = "error"
        if receipt.get("usage") is not None:
            reply["usage"] = receipt["usage"]
        row.update(finance(reply, receipt, spec.get("rates")))
        row["extensions"] = receipt.get("extensions")
        new_id = reply.get("session") or receipt.get("session")
        require(isinstance(new_id, str) and new_id and not new_id.startswith("-") and
                (session is None or session == new_id), "missing or changed session")
        session = new_id
    except (ValueError, OSError, KeyError, TypeError):
        if row["status"] == "completed":
            row["status"] = "unverified"
        session = False
    write(state / "turn.json", row)
    if row["status"] == "interrupted":
        raise KeyboardInterrupt
    return row, session


def run(cfg, task, pair, state, simulated=False):
    require(type(pair) is int and pair > 0, "pair must be a positive integer")
    suite = load(SUITE)
    require(task in suite["tasks"], "unknown task")
    state = state.resolve()
    order = ARMS if pair % 2 else ARMS[::-1]
    # Preparation has no access to the assignment text.
    envs = prepare(cfg, state, suite, simulated)
    plan = dict(version="0.2", task=task, pair=pair, order=order, simulated=simulated,
                suite_sha256=stamp(suite), environments=envs, registered=now(),
                config_sha256=stamp(cfg), campaign=identifier(cfg["campaign"]))
    write(state / "plan.json", plan)
    for arm in order:
        require(stamp(inventory(Path(cfg[arm]["workspace"]))) == envs[arm]["start_sha256"],
                "workspace changed after qualification")
        session = None
        for n in range(1, len(suite["tasks"][task]) + 1):
            prompt = task_input(suite, task, n)
            row, session = turn(arm, cfg[arm], state / arm / str(n), prompt, session, simulated)
            print(arm, n, row["status"], row["duration_s"], flush=True)
    return plan
