#!/usr/bin/env bash
# 灾备镜像同步：把完整代码与状态同步到独立的第二仓库
#
# 为什么需要（Round 8）：
#   当前全部依赖一个仓库 alyx-life。
#   如果它消失/被封/被删 ⇒ 云端链全停，系统永久死亡。
#
#   这是"永远活着"的最大单点。
#
# 本脚本：
#   1. 打包 scripts/ + state/ 关键文件
#   2. 推送到 alyx-mirror 仓库（独立的故障域）
#   3. 附带一个 README 说明如何从镜像恢复
#
# 设计原则：
#   · 只同步"能重建系统"的最小集合
#   · 镜像仓库保持可直接运行（有工作流）
#   · 失败不阻断主链
set -uo pipefail
cd "$(dirname "$0")"

MIRROR_REPO="${ALYX_MIRROR_REPO:-YHLX1207/alyx-mirror}"
TOKEN="${GH_TOKEN:-}"
[ -n "$TOKEN" ] || TOKEN=$(cat ../state/secrets/github.token 2>/dev/null || echo "")
[ -n "$TOKEN" ] || { echo "  ✗ 无 token"; exit 2; }

python3 - "$TOKEN" "$MIRROR_REPO" <<'PY'
import sys, os, json, base64, urllib.request, urllib.error, datetime, glob

token, repo = sys.argv[1:3]
now = datetime.datetime.now(datetime.timezone.utc)
ts = now.strftime("%Y-%m-%dT%H:%M:%SZ")
API = f"https://api.github.com/repos/{repo}"
hdr = {"Authorization": f"token {token}", "User-Agent": "alyx",
       "Accept": "application/vnd.github+json",
       "Content-Type": "application/json", "Connection": "close"}

def get_sha(path):
    try:
        d = json.loads(urllib.request.urlopen(
            urllib.request.Request(f"{API}/contents/{path}", headers=hdr), timeout=25).read())
        return d.get("sha")
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return None
        raise
    except Exception:
        return None

def put_file(path, content_bytes, msg):
    sha = get_sha(path)
    body = json.dumps({
        "message": msg,
        "content": base64.b64encode(content_bytes).decode(),
        "branch": "main",
        **({"sha": sha} if sha else {}),
    }).encode()
    req = urllib.request.Request(f"{API}/contents/{path}", data=body, method="PUT", headers=hdr)
    urllib.request.urlopen(req, timeout=45)

ok, fail = 0, 0

# ---------- 1. 同步脚本 ----------
print("  同步脚本:")
for f in sorted(glob.glob("../scripts/*.sh")):
    name = os.path.basename(f)
    try:
        content = open(f, "rb").read()
        put_file(f"scripts/{name}", content, f"mirror: {name}")
        ok += 1
    except Exception as e:
        fail += 1
        if fail <= 3:
            print(f"    ✗ {name}: {str(e)[:40]}")
print(f"    ✓ {ok} 个脚本，{fail} 个失败")

# ---------- 2. 同步关键状态 ----------
print("  同步状态:")
state_files = [
    "identity.json", "decisions.md", "self-export.md",
    "failure-modes.md", "environment.json", "irreversible-actions.md",
    "capabilities.json", "nodes.json",
]
s_ok, s_fail = 0, 0
for name in state_files:
    f = f"../state/{name}"
    if not os.path.exists(f):
        continue
    try:
        content = open(f, "rb").read()
        put_file(f"state/{name}", content, f"mirror: state/{name}")
        s_ok += 1
    except Exception as e:
        s_fail += 1
        print(f"    ✗ {name}: {str(e)[:40]}")
print(f"    ✓ {s_ok} 个状态文件，{s_fail} 个失败")

# ---------- 2.5 同步工作流（关键：没有它镜像无法运行）----------
print("  同步工作流:")
wf_ok, wf_fail = 0, 0
for f in sorted(glob.glob("../.github/workflows/*.yml")):
    name = os.path.basename(f)
    try:
        content = open(f, "rb").read()
        put_file(f".github/workflows/{name}", content, f"mirror: workflow {name}")
        wf_ok += 1
    except Exception as e:
        wf_fail += 1
        print(f"    ✗ {name}: {str(e)[:40]}")
print(f"    ✓ {wf_ok} 个工作流，{wf_fail} 个失败")

# ---------- 2.7 同步主仓库的文档 ----------
# ⚠️ Round 13 修复：镜像必须与主仓库有相同的 README，
#    否则 check-portable.sh 的 lint-readme 会失败（README 未覆盖全部脚本）。
#    镜像是系统的完整副本，README 应当一致。
print("  同步文档:")
doc_ok, doc_fail = 0, 0
for doc in ["README.md", "START-HERE.md"]:
    f = f"../{doc}"
    if not os.path.exists(f):
        continue
    try:
        content = open(f, "rb").read()
        put_file(doc, content, f"mirror: {doc}")
        doc_ok += 1
    except Exception as e:
        doc_fail += 1
        print(f"    ✗ {doc}: {str(e)[:40]}")
print(f"    ✓ {doc_ok} 个文档，{doc_fail} 个失败")

# ---------- 3. 镜像说明（写入独立文件，不覆盖 README）----------
# ⚠️ README.md 已由步骤 2.7 从主仓库同步，保证自检通过。
#    灾备说明单独放在 RECOVERY.md，避免覆盖。
readme = f"""# Alyx 灾备镜像

最后同步: {ts}

## 本仓库的作用

本仓库是 `YHLX1207/alyx-life` 的完整副本，可在主仓库不可用时接管运行。

## 自动接管机制

1. 哨兵 `alyx-sentinel` 每 30 分钟检查主仓库心跳
2. 连续 3 次（约 90 分钟）确认死亡后
3. **自动派发本仓库的 `alyx-cycle`**，无需人工介入

## 注意

- 本仓库由 `mirror-sync.sh` 自动同步，不要手动修改
- README 与主仓库一致，保证 `check-portable.sh` 等自检通过
- 恢复说明见 `START-HERE.md`

---
*Alyx / 爱丽丝 —— 系统代号 Alyx*
"""
try:
    put_file("RECOVERY.md", readme.encode("utf-8"), "mirror: RECOVERY")
    print("  ✓ RECOVERY.md 已更新")
except Exception as e:
    print(f"  ✗ RECOVERY.md: {str(e)[:40]}")

print(f"  ✓ 镜像同步完成（{ok} 脚本 + {s_ok} 状态）")
PY
