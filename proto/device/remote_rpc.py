"""File RPC to the execution worker on the remote GPU box (`proto/device/exec_worker.py`), through the
JupyterHub contents API: a request is a JSON file under `<rpc>/req/`, the worker answers in `<rpc>/res/`.

    r = Remote()                      # JHUB_BASE, JHUB_TOKEN or JHUB_TOKEN_FILE from the environment
    r.call("ping")
    r.call("run", q="6", ir=ir_text, reps=2, parallelism="12")
A local worker (tests) uses the same protocol on a directory: Remote(local_dir=Path(...)).
A worker on a machine reached by ssh: DBQ_RPC_SSH=<host> in the environment, and the
rpc directory is a path on that machine (relative to its home); files go through one shared ssh connection.
"""
from __future__ import annotations

import json
import os
import shlex
import subprocess
import time
import uuid
from pathlib import Path

RPC_DIR = "buckets/dbq/rpc"   # on the remote box, relative to the Jupyter root (~)


class Remote:
    def __init__(self, base: str | None = None, token: str | None = None, local_dir: Path | None = None, rpc_dir: str = RPC_DIR):
        self.local = local_dir
        self.rpc = rpc_dir
        self.ssh = None if local_dir is not None else (os.environ.get("DBQ_RPC_SSH") or None)
        if self.ssh:
            self._ssh = ["ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=20", "-o", "ControlMaster=auto",
                         "-o", f"ControlPath={Path.home()}/.ssh/cm-dbq-%r@%h-%p", "-o", "ControlPersist=600", self.ssh]
        elif local_dir is None:
            import requests
            self.requests = requests
            self.base = (base or os.environ["JHUB_BASE"]).rstrip("/")
            tok = token or os.environ.get("JHUB_TOKEN")
            if not tok and os.environ.get("JHUB_TOKEN_FILE"):
                tok = Path(os.environ["JHUB_TOKEN_FILE"]).read_text().strip()
            if not tok:
                raise RuntimeError("JHUB_TOKEN or JHUB_TOKEN_FILE not set")
            self.h = {"Authorization": f"token {tok}"}

    # ---- transport ----
    def _put(self, rel: str, text: str):
        if self.local is not None:
            p = self.local / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            tmp = p.with_suffix(".tmp")
            tmp.write_text(text)
            tmp.rename(p)
            return
        if self.ssh:
            f = shlex.quote(f"{self.rpc}/{rel}")
            d = shlex.quote(str(Path(f"{self.rpc}/{rel}").parent))
            for attempt in range(5):
                r = subprocess.run(self._ssh + [f"mkdir -p {d} && cat > {f}.tmp && mv {f}.tmp {f}"], input=text, text=True,
                                   capture_output=True, timeout=180)
                if r.returncode == 0:
                    return
                time.sleep(5)
            raise RuntimeError(f"put {rel} over ssh failed: {r.returncode} {r.stderr[:200]}")
        for attempt in range(5):
            r = self.requests.put(f"{self.base}/api/contents/{self.rpc}/{rel}", headers=self.h,
                                  json={"type": "file", "format": "text", "content": text}, timeout=120)
            if r.status_code in (200, 201):
                return
            time.sleep(5)
        raise RuntimeError(f"put {rel} failed: {r.status_code} {r.text[:200]}")

    def _get(self, rel: str) -> str | None:
        if self.local is not None:
            p = self.local / rel
            return p.read_text() if p.exists() else None
        if self.ssh:
            f = shlex.quote(f"{self.rpc}/{rel}")
            r = subprocess.run(self._ssh + [f"if [ -f {f} ]; then cat {f}; else exit 44; fi"], text=True, capture_output=True, timeout=180)
            if r.returncode == 44:
                return None
            if r.returncode != 0:
                raise RuntimeError(f"get {rel} over ssh failed: {r.returncode} {r.stderr[:200]}")
            return r.stdout
        r = self.requests.get(f"{self.base}/api/contents/{self.rpc}/{rel}?content=1", headers=self.h, timeout=120)
        if r.status_code == 404:
            return None
        r.raise_for_status()
        return r.json()["content"]

    def _delete(self, rel: str):
        if self.local is not None:
            (self.local / rel).unlink(missing_ok=True)
            return
        if self.ssh:
            subprocess.run(self._ssh + ["rm -f " + shlex.quote(f"{self.rpc}/{rel}")], capture_output=True, timeout=60)
            return
        self.requests.delete(f"{self.base}/api/contents/{self.rpc}/{rel}", headers=self.h, timeout=60)

    # ---- calls ----
    def call(self, op: str, timeout: float = 3 * 3600, poll: float = 1.0, **kw) -> dict:
        rid = f"{int(time.time())}_{uuid.uuid4().hex[:8]}"
        self._put(f"req/{rid}.json", json.dumps({"id": rid, "op": op, **kw}))
        t0 = time.time()
        while time.time() - t0 < timeout:
            time.sleep(poll)
            try:
                txt = self._get(f"res/{rid}.json")
            except Exception:  # noqa: BLE001 - transient API errors: keep polling
                continue
            if txt is None:
                continue
            try:
                out, _ = json.JSONDecoder().raw_decode(txt)   # tolerate trailing garbage from a double write
            except json.JSONDecodeError:
                continue   # partially written
            self._delete(f"res/{rid}.json")
            return out
        raise TimeoutError(f"remote call {op} ({rid}) timed out after {timeout:.0f} s")
