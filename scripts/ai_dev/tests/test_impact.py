import tempfile
import unittest
from pathlib import Path

from scripts.ai_dev.impact import analyze_impact


class ImpactAnalysisTests(unittest.TestCase):
    def test_maps_backend_frontend_and_controller_paths(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            for doc in (
                "AGENTS.md",
                "backend/AGENTS.md",
                "backend/app/topics/AGENTS.md",
                "lib/AGENTS.md",
                "lib/features/chat/AGENTS.md",
                "docs/ai-workflow-guide.md",
            ):
                p = root / doc
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_text("# doc\n")

            (root / "backend/tests").mkdir(parents=True)
            (root / "backend/tests/test_room_service.py").write_text("# test\n")
            (root / "test/chat").mkdir(parents=True)
            (root / "test/chat/chat_provider_streaming_test.dart").write_text("// test\n")
            (root / "scripts/ai_dev/tests").mkdir(parents=True)
            (root / "scripts/ai_dev/tests/test_beads.py").write_text("# test\n")

            result = analyze_impact(
                root,
                [
                    "backend/app/core/config.py",
                    "backend/app/services/room_service.py",
                    "backend/app/topics/topic_service.py",
                    "backend/migrations/055_example.sql",
                    "lib/features/chat/providers/chat_provider.dart",
                    "scripts/ai_dev/beads.py",
                ],
            )

            self.assertEqual(result["changed_count"], 6)
            self.assertIn("backend/app/topics/AGENTS.md", result["scoped_docs"])
            self.assertIn("lib/features/chat/AGENTS.md", result["scoped_docs"])
            self.assertIn("docs/environment.md", result["doc_sync_candidates"])
            self.assertIn("docs/database.md", result["doc_sync_candidates"])
            self.assertIn("just be-test tests/test_room_service.py", result["focused_tests"])
            self.assertIn(
                "just fe-test test/chat/chat_provider_streaming_test.dart",
                result["focused_tests"],
            )
            self.assertIn(
                "python3 -m unittest scripts.ai_dev.tests.test_beads",
                result["focused_tests"],
            )
            self.assertIn("just ai-migration-smoke", result["required_gates"])
            self.assertIn("just be-lint-arch", result["required_gates"])
            self.assertIn("just fe-lint-arch", result["required_gates"])


if __name__ == "__main__":
    unittest.main()
