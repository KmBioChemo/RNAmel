"""Insert @return / @examples blocks into the roxygen comments under R/.

    python dev/add_examples.py check   # write each example to dev/examples/_tmp/<name>.R
    python dev/add_examples.py apply   # insert missing @return/@examples into R/*.R

Texts live in dev/examples/ex_*.py (dicts EX = {name: {"return": str|None, "code": str|None}}).
"""
import glob, os, re, sys, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXDIR = os.path.join(ROOT, "dev", "examples")

def load_examples():
    ex = {}
    for f in sorted(glob.glob(os.path.join(EXDIR, "ex_*.py"))):
        spec = importlib.util.spec_from_file_location(os.path.basename(f)[:-3], f)
        m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
        for k, v in m.EX.items():
            assert k not in ex, "duplicate " + k
            ex[k] = v
    return ex

def r_files():
    return sorted(glob.glob(os.path.join(ROOT, "R", "*.R")))

def locate(name):
    """Return (path, lines, start, end) of the roxygen block documenting `name`."""
    fn = re.compile(r"^" + re.escape(name) + r"\s*(<-|=)\s*function\b")
    nm = re.compile(r"^#'\s*@name\s+" + re.escape(name) + r"\s*$")
    for path in r_files():
        lines = open(path, encoding="utf-8", newline="").read().replace("\r\n", "\n").split("\n")
        for i, l in enumerate(lines):
            hit = None
            if fn.match(l):
                hit = i
            elif nm.match(l):
                hit = i
            if hit is None:
                continue
            s = hit
            if fn.match(l):               # walk up over the contiguous roxygen block
                while s > 0 and lines[s - 1].startswith("#'"):
                    s -= 1
                e = hit                    # block = lines[s:hit]
            else:                          # @name block: extend both ways
                while s > 0 and lines[s - 1].startswith("#'"):
                    s -= 1
                e = hit
                while e < len(lines) and lines[e].startswith("#'"):
                    e += 1
            return path, lines, s, e
    return None

def has_tag(block, tags):
    return any(re.match(r"^#'\s*@(" + "|".join(tags) + r")\b", l) for l in block)

def build_insert(block, spec):
    add = []
    if spec.get("return") and not has_tag(block, ["return", "returns"]):
        txt = spec["return"].strip().split("\n")
        add.append("#' @return " + txt[0])
        add += ["#'   " + t for t in txt[1:]]
    if spec.get("code") and not has_tag(block, ["examples", "example"]):
        add.append("#' @examples")
        add += [("#' " + l).rstrip() for l in spec["code"].strip("\n").split("\n")]
    return add

def apply():
    ex = load_examples(); missing = []; changed = 0
    for name, spec in ex.items():
        loc = locate(name)
        if not loc:
            missing.append(name); continue
        path, lines, s, e = loc
        block = lines[s:e]
        add = build_insert(block, spec)
        if not add:
            continue
        # insert before @export (or @rdname/@keywords) if present, else at the end of the block
        pos = e
        for k in range(s, e):
            if re.match(r"^#'\s*@export\b", lines[k]):
                pos = k; break
        lines[pos:pos] = add
        open(path, "w", encoding="utf-8", newline="").write("\n".join(lines))
        changed += 1
    print("blocks changed:", changed, "| not found:", missing)

def check():
    ex = load_examples(); out = os.path.join(EXDIR, "_tmp")
    os.makedirs(out, exist_ok=True)
    for f in glob.glob(os.path.join(out, "*.R")): os.remove(f)
    for name, spec in ex.items():
        if spec.get("code"):
            open(os.path.join(out, name + ".R"), "w", encoding="utf-8").write(spec["code"].strip("\n") + "\n")
    print("wrote", len(glob.glob(os.path.join(out, '*.R'))), "example files")

if __name__ == "__main__":
    {"apply": apply, "check": check}[sys.argv[1]]()
