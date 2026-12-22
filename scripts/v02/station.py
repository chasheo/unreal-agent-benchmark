"""Local project staging for a managed, isolated station. The supervisor is site-specific."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
from controller import inventory, load, require, stamp


def stage(profile, request):
    workspace = Path(request["workspace"])
    if request["op"] == "prepare":
        source = Path(profile["template"]).resolve()
        require(source.is_dir() and not workspace.exists(), "supply clean template and unused workspace")
        require(not workspace.resolve().is_relative_to(source), "workspace inside template")
        baseline = inventory(source)
        require(stamp(baseline) == profile["template_sha256"], "unexpected starting tree")
        shutil.copytree(source, workspace, symlinks=True)
        require(inventory(workspace) == baseline, "staging changed files")
    # The supervisor must inspect the live station and verify that all writers have stopped.
    result = subprocess.run(profile["supervisor"], input=json.dumps(request).encode(),
                            check=True, capture_output=True)
    return json.loads(result.stdout)


if __name__ == "__main__":
    if sys.argv[1] == "hash":
        print(stamp(inventory(Path(sys.argv[2]))))
    else:
        print(json.dumps(stage(load(Path(sys.argv[1])), json.load(sys.stdin))))
