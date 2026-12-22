"""Synthetic participant and host for the offline pipeline test. No UE, API or login."""
import json
from pathlib import Path
import sys
from controller import ARMS, PROBES, write

def configuration(root):
    root = root.resolve()
    root.mkdir(parents=True, exist_ok=False)
    cli = [sys.executable, str(Path(__file__).resolve())]
    cfg = {"campaign": "offline"}
    for arm in ARMS:
        folder = root / arm
        cfg[arm] = dict(agent=cli, host=cli, model="demo", effort="demo", engine=str(folder / "UE"),
                        workspace=str(folder / "project"), home=str(folder / "profile"))
        write(folder / "UE/Engine/Build/Build.version",
              dict(MajorVersion=5, MinorVersion=9, PatchVersion=0, Changelist=1))
    return cfg


def main(req):
    if req.get("op") == "prepare":
        path = Path(req["workspace"])
        arm = req["arm"]
        write(path / ("SimpleGame.uproject" if arm == "seele" else "ThirdPerson.uproject"), {})
        (path / "Content").mkdir()
        if arm == "codex":
            write(path / "Content/ThirdPerson/Lvl_ThirdPerson.umap", {})
            for pack in ("Characters", "Input", "LevelPrototyping"):
                write(path / "Content" / pack / "mock.uasset", {})
        else:
            write(path / "Plugins/Mock/Mock.uplugin", {})
        home = path.parent / "profile"
        home.mkdir()
        (home / "config.toml").write_text('[mcp_servers.ue]\nurl="http://127.0.0.1:1/mcp"\n')
        return dict.fromkeys(PROBES, True) | dict(simulated=True, no_extra_preinstalls=True,
            fab=True, production_skills=True, production_scripts=True, product_mcp=True, multi_source=True,
            project=req["requirements"]["project"], machine="demo", image="demo", policy="demo",
            model="demo", product="demo", effort="demo", baseline="demo", inventory_sha256="a"*64,
            evidence_sha256="b"*64)
    if req.get("op") == "freeze":
        return dict(stopped=True, extensions=[])
    path = Path.cwd() / "Content/first.txt"
    if req["session"] is None:
        assert not path.exists()
        path.write_text(req["prompt"], encoding="utf-8")
    else:
        assert req["session"] == "offline-session" and path.exists()
        (path.parent / "revision.txt").write_text(req["prompt"], encoding="utf-8")
    return dict(session="offline-session", finished=True)


if __name__ == "__main__":
    print(json.dumps(main(json.load(sys.stdin))))
