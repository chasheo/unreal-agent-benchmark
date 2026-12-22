"""Independent, opt-in probes on a disposable Windows judge machine."""
import argparse
from pathlib import Path
import subprocess
import time
from controller import inventory, require, sha, stamp, write


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("copy", type=Path, help="fresh writable copy of a sealed submission")
    ap.add_argument("snapshot", help="expected SHA-256 from the blind card")
    ap.add_argument("output", type=Path, help="new evidence folder outside this copy")
    group = ap.add_mutually_exclusive_group(required=True)
    group.add_argument("--editor", type=Path, help="path to UnrealEditor-Cmd.exe")
    group.add_argument("--launch", type=Path, help="relative path to original packaged game executable")
    args = ap.parse_args()
    root, out = args.copy.resolve(), args.output.resolve()
    require(not out.is_relative_to(root), "put evidence outside the game")
    require(stamp(inventory(root)) == args.snapshot, "submission mismatch")
    out.mkdir(parents=True, exist_ok=False)
    if args.editor:
        project, = root.glob("*.uproject")
        editor = args.editor.resolve()
        build = editor.parents[2] / "Build/BatchFiles/Build.bat"
        require(editor.name.lower() == "unrealeditor-cmd.exe" and editor.is_file(), "need editor commandlet")
        steps = []
        if (root / "Source").is_dir():
            steps.append(("native", [str(build), project.stem + "Editor", "Win64", "Development",
                                     "-Project=" + str(project), "-WaitMutex", "-NoHotReloadFromIDE"]))
        steps.append(("blueprints", [str(editor), str(project), "-run=CompileAllBlueprints",
                                    "-ProjectOnly", "-Unattended", "-NoSound", "-NullRHI", "-stdout"]))
        for name, cmd in steps:
            start = time.monotonic()
            with (out / (name + ".log")).open("xb") as log:
                result = subprocess.run(cmd, cwd=root, stdout=log, stderr=subprocess.STDOUT)
            write(out / (name + ".json"), dict(snapshot=args.snapshot, exit_code=result.returncode,
                                               elapsed_s=time.monotonic() - start))
            if result.returncode:
                break
    else:
        executable = (root / args.launch).resolve()
        require(executable.is_relative_to(root) and executable.suffix.lower() == ".exe", "invalid package")
        record = dict(snapshot=args.snapshot, exe_sha256=sha(executable))
        start = time.monotonic()
        p = subprocess.Popen([str(executable)], cwd=executable.parent)
        write(out / "launch.json", dict(record, pid=p.pid))
        # A launcher can hand off to a child. No exit code or timer grants a gameplay pass.
        code = p.wait()
        write(out / "exit.json", dict(record, exit_code=code, elapsed_s=time.monotonic()-start))


if __name__ == "__main__":
    main()
