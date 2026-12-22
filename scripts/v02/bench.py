"""Run from the controller, never from a participant checkout."""
import argparse
from pathlib import Path
from controller import ROOT, SUITE, load, require, run, write
from fixture import configuration
from review import make_kit, project, summarize, validate


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="cmd", required=True)
    for cmd in ("demo", "run", "kit", "report"):
        p = commands.add_parser(cmd)
        p.add_argument("directory", type=Path)
        if cmd in ("run", "demo"):
            p.add_argument("--task", choices=list(load(SUITE)["tasks"]), default="R1")
            p.add_argument("--pair", type=int, default=1)
        if cmd == "run":
            p.add_argument("--config", type=Path, required=True)
        if cmd == "report":
            p.add_argument("--export", type=Path)
    commands.add_parser("validate")
    commands.add_parser("summary").add_argument("reports", type=Path, nargs="+")
    args = parser.parse_args()
    if args.cmd == "validate":
        base = ROOT / "results/v0.2"
        reports = []
        for path in base.rglob("*.json"):
            require(path.name == "pair.json", "only reviewed pair.json records belong here")
            report = load(path)
            validate(report)
            reports.append(report)
        print(summarize(reports))
        return
    if args.cmd == "summary":
        print(summarize([load(p) for p in args.reports]))
        return
    state = args.directory.resolve()
    if args.cmd == "demo":
        cfg = configuration(state / "fixtures")
        state = state / "controller"
        run(cfg, args.task, args.pair, state, simulated=True)
        make_kit(state)
        print(summarize([project(state)]))
    elif args.cmd == "run":
        require(not args.config.resolve().is_relative_to(ROOT), "keep config outside the repository")
        run(load(args.config), args.task, args.pair, state)
        make_kit(state)
    elif args.cmd == "kit":
        make_kit(state)
    else:
        report = project(state)
        print(summarize([report]))
        if args.export:
            validate(report)
            write(args.export, report)


if __name__ == "__main__":
    main()
