"""Offline protocol tests. No UE installation, billing or agent login."""
import copy
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts/v02"))
import controller as c
import fixture
import review
import station


def replace(path, value):
    path.write_text(json.dumps(value), encoding="utf-8")


class Pair(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.state = self.root / "control"
        self.cfg = fixture.configuration(self.root / "machines")

    def attempt(self, task="R1", pair=1):
        c.run(self.cfg, task, pair, self.state, simulated=True)
        review.make_kit(self.state)
        return review.project(self.state)

    def test_same_prompts_no_future_leak_no_judge_feedback(self):
        for i, task in enumerate(("R1", "R2"), 1):
            with self.subTest(task=task):
                self.state = self.root / f"control{i}"
                self.cfg = fixture.configuration(self.root / f"fixtures{i}")
                report = self.attempt(task, i)
                self.assertEqual(report["order"][0], "codex" if i == 1 else "seele")
                for n in (1, 2):
                    def snapshot(arm):
                        return self.state / arm / str(n) / "snapshot/Content"
                    for name in ("first.txt", "revision.txt")[:n]:
                        self.assertEqual((snapshot("codex") / name).read_bytes(),
                                         (snapshot("seele") / name).read_bytes())
                    self.assertEqual((snapshot("seele") / "revision.txt").exists(), n == 2)
                    first = (snapshot("codex") / "first.txt").read_text(encoding="utf-8")
                    self.assertNotIn(c.load(c.SUITE)["tasks"][task][1]["prompt"], first)
                with self.assertRaises(FileExistsError):
                    c.run(self.cfg, task, i, self.state, simulated=True)
                with self.assertRaises(ValueError):
                    review.validate(report)
                self.assertNotIn(str(self.root), json.dumps(report))
                self.assertIn("SIMULATION", review.summarize([report]))

    def test_reject_mismatched_engine_and_preinstalled_policy(self):
        version = Path(self.cfg["seele"]["engine"]) / "Engine/Build/Build.version"
        value = c.load(version)
        value["Changelist"] += 1
        replace(version, value)
        with self.assertRaisesRegex(ValueError, "unmatched UE"):
            c.run(self.cfg, "R1", 1, self.state, simulated=True)
        self.assertFalse(any(self.state.rglob("dispatch.json")))
        cfg = fixture.configuration(self.root / "dirty")
        path = Path(cfg["codex"]["workspace"])
        path.mkdir()
        (path / "AGENTS.md").touch()
        with self.assertRaisesRegex(ValueError, "inherited project policy"):
            c.run(cfg, "R1", 1, self.root / "bad", simulated=True)

    def test_blind_review_requires_two_observers_and_evidence(self):
        self.attempt()
        key = c.load(self.state / "key.json")
        folder = self.state / "kit" / (key["side"]["codex"] + "-1")
        def result():
            return review.project(self.state)["arms"]["codex"]["turns"][0]
        for name in ("one", "two"):
            path = folder / (name + ".json")
            card = c.load(path)
            card["reviewer"] = name
            for k in card["checks"]:
                card["checks"][k] = dict(status="pass", observation=f"Observed {k}", file="capture")
            replace(path, card)
            if name == "one":
                with self.assertRaises(ValueError):
                    result()
                (folder / "evidence").mkdir()
                (folder / "evidence/capture").write_bytes(b"offline fixture")
                self.assertFalse(review.passed(result()))
        self.assertTrue(review.passed(result()))
        card["checks"]["G1"]["status"] = "fail"
        replace(path, card)
        self.assertFalse(review.passed(result()))
        card["snapshot"] = "0"*64
        replace(path, card)
        with self.assertRaisesRegex(ValueError, "wrong review"):
            result()

    def test_changed_submission_or_public_data_rejected(self):
        r = self.attempt()
        for k, value in (("billed_usd", -1), ("prompt_sha256", "1"*64), ("duration_s", -1),
                         ("raw_log", "private"), ("tokens", {"input_tokens": 3})):
            invalid = copy.deepcopy(r)
            invalid["arms"]["codex"]["turns"][0][k] = value
            with self.assertRaises(ValueError):
                review.validate(invalid, allow_demo=True)
        with self.assertRaisesRegex(ValueError, "duplicate"):
            review.summarize([r, r])
        (self.state / "codex/1/snapshot/Content/first.txt").write_bytes(b"replacement")
        with self.assertRaisesRegex(ValueError, "changed"):
            review.project(self.state)

    def test_failed_start_and_missing_session_keep_the_denominator(self):
        original = c.execute
        def fail(argv, cwd, payload, log, env=None):
            if log.name == "events.jsonl" and "codex" in log.parts:
                return "error"
            return original(argv, cwd, payload, log, env)
        with patch.object(c, "execute", fail):
            report = self.attempt()
        turns = report["arms"]["codex"]["turns"]
        self.assertEqual([t["status"] for t in turns], ["error", "not_run"])
        self.assertEqual(len(report["arms"]["seele"]["turns"]), 2)
        self.assertIsNone(turns[0]["billed_usd"])
        self.assertIsNone(turns[1]["duration_s"])
        self.assertIn("(1/2)", review.summarize([report]))
        self.assertFalse(review.passed(turns[0]))

    def test_long_turns_complete_with_unmodified_prompts_and_actual_elapsed_seconds(self):
        suite = c.load(c.SUITE)
        with patch.object(c, "time") as clock:
            clock.monotonic.side_effect = [0, 86401.25, 90000, 100000] * 2
            report = self.attempt()
        for arm in c.ARMS:
            turns = report["arms"][arm]["turns"]
            self.assertEqual([r["status"] for r in turns], ["completed", "completed"])
            self.assertEqual([r["duration_s"] for r in turns], [86401.25, 10000])
            folder = self.state / arm / "2/snapshot/Content"
            expected = suite["instructions"] + "\n\n" + suite["tasks"]["R1"][0]["prompt"]
            self.assertEqual((folder / "first.txt").read_text(encoding="utf-8"), expected)
            self.assertEqual((folder / "revision.txt").read_text(encoding="utf-8"),
                             suite["tasks"]["R1"][1]["prompt"])
        self.assertIn("96401.250", review.summarize([report]))

    def test_failure_to_stop_writers_blocks_sealing(self):
        original = c.hook
        def active_writer(*args, **kwargs):
            result = original(*args, **kwargs)
            if args[1] == "freeze":
                result["stopped"] = False
            return result
        with patch.object(c, "hook", active_writer):
            report = self.attempt()
        for arm in c.ARMS:
            first, second = report["arms"][arm]["turns"]
            self.assertEqual(first["status"], "unverified")
            self.assertIsNone(first["snapshot"])
            self.assertEqual(second["status"], "not_run")

    def test_operator_interruption_retains_duration_and_does_not_dispatch_edit(self):
        original = c.execute
        def interrupt(argv, cwd, payload, log, env=None):
            if log.name == "events.jsonl":
                raise KeyboardInterrupt
            return original(argv, cwd, payload, log, env)
        with patch.object(c, "execute", interrupt), self.assertRaises(KeyboardInterrupt):
            c.run(self.cfg, "R1", 1, self.state, simulated=True)
        row = c.load(self.state / "codex/1/turn.json")
        self.assertEqual(row["status"], "interrupted")
        self.assertTrue(c.amount(row["duration_s"]))
        self.assertTrue(row["started"] and row["ended"])
        self.assertFalse((self.state / "codex/2/dispatch.json").exists())

    def test_codex_session_and_cost_units(self):
        log = self.root / "trace"
        tokens = dict(input_tokens=120, cached_input_tokens=100, output_tokens=10)
        events = [dict(type="thread.started", thread_id="abc"), dict(type="turn.completed", usage=tokens)]
        log.write_text("\n".join(map(json.dumps, events)), encoding="utf-8")
        response = c.codex_response(log)
        config = dict(executable="codex", model="test", effort="high")
        self.assertEqual(c.codex_command(config, response["session"])[-2:], ["abc", "-"])
        self.assertIn("resume", c.codex_command(config, "abc"))
        cost = c.finance(response, {"koin": 3}, [5, 1, 20])
        self.assertAlmostEqual(cost["estimated_model_usd"], .0004)
        self.assertIsNone(cost["billed_usd"])
        self.assertEqual(cost["koin"], 3)
        self.assertIsNone(c.finance({}, {}, [5, 1, 20])["estimated_model_usd"])
        with self.assertRaises(ValueError):
            c.finance(response, {"total_usd": 2, "bill_sha256": "missing"}, None)

    def test_staging_offline(self):
        template = self.root / "template"
        template.mkdir()
        (template / "file").write_bytes(b"test")
        spec = dict(template=str(template), template_sha256=c.stamp(c.inventory(template)),
                    supervisor=[sys.executable, "-c", "print('{}')"])
        request = dict(workspace=str(self.root / "copy"), op="prepare")
        self.assertEqual(station.stage(spec, request), {})
        with self.assertRaises(ValueError):
            station.stage(spec, request)
        (template / "file").write_bytes(b"drift")
        request["workspace"] += "-new"
        with self.assertRaisesRegex(ValueError, "unexpected starting"):
            station.stage(spec, request)

    def test_stock_launch_and_autonomous_extension_are_distinct(self):
        path = self.root / "config.toml"
        base = '[mcp_servers.ue]\nurl="http://127.0.0.1:7000/mcp"\n'
        path.write_text(base)
        c.codex_profile(self.root)
        path.write_text('developer_instructions="use a kit"\n' + base)
        with self.assertRaises(ValueError):
            c.codex_profile(self.root)
        extension = {"status": "used", "name": "chosen-by-participant", "version": "1"}
        self.assertEqual(review.public_extensions([extension]), [extension])
        self.assertEqual(review.public_extensions([]), [])
        self.assertIsNone(review.public_extensions(None))


if __name__ == "__main__":
    unittest.main()
