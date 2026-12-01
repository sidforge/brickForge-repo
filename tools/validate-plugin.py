"""Validate the brickforge plugin layout. Usage: python validate-plugin.py <plugin-root>. Exit 1 on any FAIL."""
import json, re, sys, pathlib

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else '.').resolve()
fails, passes = [], 0


def ok(c=True, m=''):
    global passes
    if c: passes += 1
    else: fails.append(m)


def jload(p):
    try: return json.loads(p.read_text(encoding='utf-8'))
    except Exception as e:
        ok(False, f'{p.name}: {e}'); return None


pj = jload(root / '.claude-plugin/plugin.json')
if pj:
    ok(bool(re.fullmatch(r'[a-z0-9\-]+', pj.get('name', ''))), 'plugin name must be kebab-case')
    ok(bool(re.fullmatch(r'\d+\.\d+\.\d+', pj.get('version', ''))), 'version must be x.y.z')
    ok(bool(pj.get('description')), 'plugin description missing')
mj = jload(root / '.claude-plugin/marketplace.json')
if mj and pj:
    ok(any(p.get('name') == pj['name'] for p in mj.get('plugins', [])), 'marketplace does not list the plugin')

names = set()
for d in sorted((root / 'skills').iterdir()):
    sm = d / 'SKILL.md'
    if not sm.exists(): continue
    names.add(d.name)
    t = sm.read_text(encoding='utf-8')
    m = re.match(r'^---\r?\n(.*?)\r?\n---\r?\n', t, re.S)
    ok(bool(m), f'{d.name}: no frontmatter')
    if m:
        fm = dict(l.split(':', 1) for l in m.group(1).splitlines() if ':' in l and not l.startswith(' '))
        ok(fm.get('name', '').strip() == d.name, f'{d.name}: frontmatter name mismatch')
        desc = fm.get('description', '').strip()
        ok(0 < len(desc) <= 1024, f'{d.name}: description empty or > 1024 chars')
for n in ('brick', 'brickforge-build', 'brick-spec-ingest', 'code-documentation', 'code-review', 'security-review'):
    ok(n in names, f'missing skill {n}')

for a in sorted((root / 'agents').glob('*.md')):
    t = a.read_text(encoding='utf-8')
    ok(t.startswith('---') and 'name:' in t and 'description:' in t, f'agent {a.name}: bad frontmatter')
    tools = re.search(r'^tools:(.*)$', t, re.M)
    ok(not (tools and re.search(r'\b(Edit|Write)\b', tools.group(1))), f'agent {a.name}: reviewer has write tools')

hj = jload(root / 'hooks/hooks.json')
if hj:
    for ev, groups in hj['hooks'].items():
        for g in groups:
            for h in g['hooks']:
                c = h['command']
                ok('${CLAUDE_PLUGIN_ROOT}' in c, f'{ev}: hook path not plugin-relative')
                ok('ExecutionPolicy Bypass' in c, f'{ev}: missing -ExecutionPolicy Bypass')
                f = re.search(r'hooks/([\w\-\.]+\.ps1)', c)
                ok(bool(f) and (root / 'hooks' / f.group(1)).exists(), f'{ev}: hook script missing: {c}')
for f in ('CLAUDE.md', 'guardrails-core.md', 'guardrails.md', 'context-brief.md', '.claude/rules/token-optimizer.md', '.gitignore.brickforge'):
    ok((root / 'project-template' / f).exists(), f'project-template missing {f}')
for bad in list(root.rglob('.env*')) + list(root.rglob('loaded.log')) + list(root.rglob('active-brick.txt')) + list(root.rglob('settings.local.json')):
    ok(False, f'should not ship: {bad.relative_to(root)}')
leftover = [p for p in root.rglob('*') if p.is_file() and p.suffix in ('.md', '.json', '.ps1', '.py') and re.search(r'proposed/|proposed\\|\.proposed|settings\.proposed', p.read_text(encoding='utf-8', errors='ignore')) and p.name != 'validate-plugin.py']
ok(not leftover, f'stale "proposed" references: {[str(p.relative_to(root)) for p in leftover]}')
print(f'passed={passes} fail={len(fails)}')
for f in fails: print('FAIL', f)
sys.exit(1 if fails else 0)
