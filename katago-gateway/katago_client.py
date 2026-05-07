import json
import subprocess
import threading
import queue
import os
from typing import Optional, Dict, Any

class KataGoClient:
    def __init__(self, katago_path: str, config_path: str, model_path: str):
        self.katago_path = katago_path
        self.config_path = config_path
        self.model_path = model_path
        self.process: Optional[subprocess.Popen] = None
        self.lock = threading.Lock()
        self._start()

    def _start(self):
        cmd = [
            self.katago_path,
            "analysis",
            "-config", self.config_path,
            "-model", self.model_path,
        ]
        self.process = subprocess.Popen(
            cmd,
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            bufsize=1,
        )

    def analyze_multi(self, request: Dict[str, Any], timeout: float = 30.0) -> list:
        """Send an analysis request and wait for all matching responses."""
        req_id = request["id"]
        expected_count = len(request.get("analyzeTurns", [1]))
        line = json.dumps(request, ensure_ascii=False)

        with self.lock:
            self.process.stdin.write(line + "\n")
            self.process.stdin.flush()

        results = []
        result_queue = queue.Queue()

        def reader():
            for line in self.process.stdout:
                line = line.strip()
                if not line:
                    continue
                try:
                    resp = json.loads(line)
                    if resp.get("id") == req_id:
                        results.append(resp)
                        if len(results) >= expected_count:
                            result_queue.put(results)
                            return
                except json.JSONDecodeError:
                    continue

        t = threading.Thread(target=reader, daemon=True)
        t.start()
        t.join(timeout=timeout)

        if t.is_alive():
            raise TimeoutError(f"KataGo analysis timed out for id={req_id}")

        return result_queue.get_nowait()

    def analyze(self, request: Dict[str, Any], timeout: float = 30.0) -> Dict[str, Any]:
        """Send a single analysis request and return the first matching response."""
        return self.analyze_multi(request, timeout)[0]

    def genmove(self, moves: list, color: str, rules: str = "chinese", komi: float = 7.5) -> str:
        """Use analysis to pick the best move."""
        req = {
            "id": f"genmove-{threading.current_thread().ident}",
            "moves": moves,
            "rules": rules,
            "komi": komi,
            "boardXSize": 19,
            "boardYSize": 19,
            "analyzeTurns": [len(moves)],
            "maxVisits": 500,
        }
        resp = self.analyze(req)
        infos = resp.get("moveInfos", [])
        if not infos:
            return "pass"
        return infos[0].get("move", "pass")

    def health(self) -> bool:
        return self.process is not None and self.process.poll() is None

    def close(self):
        if self.process:
            self.process.stdin.close()
            self.process.wait(timeout=5)
