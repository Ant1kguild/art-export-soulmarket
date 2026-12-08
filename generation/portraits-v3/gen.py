#!/usr/bin/env python3
"""Генерация лиц-портретов героев v3 через Codex ImageGen.

Использование: gen.py <ids|all|file:path> [--jobs 8] [--force]
Каждый герой — отдельная работа в jobs/<id>/ с вложениями эталонов расы.
Готовые (out/<id>_face.png) пропускаются, если нет --force.
"""
import json, os, re, shutil, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor

P = os.path.dirname(os.path.abspath(__file__))
REFS = os.path.join(P, '..', 'refs', 'out', 'heroes')
BRIEFS = {b['id']: b for b in json.load(open(os.path.join(P, 'briefs.json')))}
FIXES = json.load(open(os.path.join(P, 'fixes.json'))) if os.path.exists(os.path.join(P, 'fixes.json')) else {}

RACE_EN = {'human': 'Human', 'half_elf': 'Half-elf', 'halfling': 'Halfling (small folk, about 1 m tall)',
           'high_elf': 'High Elf (long pointed ears)', 'dark_elf': 'Dark Elf (ash-violet skin, long pointed ears, silver-white or dark hair)',
           'dwarf': 'Dwarf (short, very stocky and broad-shouldered; short ROUND human-like ears, never pointed; men bearded with braided rings; women broad-faced and sturdy with thick braids and braided sideburns)',
           'gnome': 'Gnome (small tinker folk with big ears and large bright eyes)',
           'orc': 'Orc (clearly GREEN skin, big lower tusks rising over the upper lip, pointed ears, broad jaw — never a human with tan skin)',
           'minotaur': 'Minotaur (a REAL BULL HEAD on a humanoid body: long bovine muzzle, broad flat bull nose with large nostrils, bovine eyes set to the sides, bull ears, fur over the whole face; NO human facial features, never a human face with horns)', 'centaur': 'Centaur (human upper body on a horse body; the horse withers and back MUST be visible behind the human shoulders in the frame)',
           'dryad': 'Dryad or Treant (bark-patterned skin, roots and leaves instead of hair, growth rings on the skin)',
           'triton': 'Triton (fin-shaped ears, faint pearly scales, sea-coloured hair)', 'lizardfolk': 'Lizardfolk (reptilian head with a crest frill, scales, slit pupils)',
           'naga': 'Naga (serpent-folk with a cobra-like hood, scales, slit pupils)', 'ifrit': 'Ifrit (fire spirit in near-human form: clearly non-human fantasy skin colour as listed, covered with large BRIGHT glowing ember cracks over the face and neck, eyes glowing like coals)',
           'draconid': 'Draconid (dragon in human form: backswept horns, scales on the cheekbones, reptilian eyes)',
           'demigod': 'Demigod (larger than life, an elemental aura instead of armour, faint divine glow)',
           'astral': 'Astral (being from beyond the world: skin and hair filled with a starfield or nebula, luminous eyes, clearly not human)',
           'giant': 'Giant (huge being whose skin IS rough rock: visible stone texture, cracks and chipped edges, never human skin; craggy features, crystal or rune veins)'}
CLASS_CUE = {'tank': 'heavy plate armour and the rim of a large shield at the shoulder',
             'warrior': 'battle-worn armour and a melee weapon hilt or haft visible at the shoulder',
             'archer': 'light armour, a bow or crossbow and a quiver strap',
             'rogue': 'a hood or scarf, light dark leather, a dagger hilt',
             'mage': 'robes and a small spell glow in a raised hand',
             'summoner': 'a small spirit familiar or a glowing summoning sigil near the shoulder',
             'healer': 'clean robes with sacred symbols and a soft healing glow',
             'buffer': 'a musical instrument, war horn, banner pole or totem that inspires allies',
             'debuffer': 'curse sigils or a dark tome with a violet-green hex glow',
             'crafter': 'work tools, goggles or a leather apron over armour, soot or sparks',
             'treasure_hunter': 'a satchel with coins and keys, a rolled map, a small lantern'}
ELEM = {'fire': 'warm ember rim light and small sparks', 'ice': 'cold frost rim light and a few ice crystals', 'neutral': ''}
FEM = re.compile(r'(?:^|[\s,.;:—(])(она|её|ей|неё|ней)(?=[\s,.;:—)!?]|$)', re.I)
MASC = re.compile(r'(?:^|[\s,.;:—(])(он|его|ему|него|нём|ним)(?=[\s,.;:—)!?]|$)', re.I)


def gender(b):
    t = b['bio'] + ' ' + b['line_ru']
    f, m = len(FEM.findall(t)), len(MASC.findall(t))
    if f > m:
        return 'woman'
    if m > f:
        return 'man'
    return 'person (choose the gender that fits the name)'


def rank_cue(r):
    r = r or 0
    if r >= 35:
        return 'legendary, radiant ornate gear with strong glowing accents'
    if r >= 15:
        return 'ornate gear with gold filigree and glowing accents'
    if r >= 2:
        return 'refined gear with tasteful ornament'
    return 'simple, well-worn but characterful gear'


LOOKS = json.load(open(os.path.join(P, 'looks.json'))) if os.path.exists(os.path.join(P, 'looks.json')) else {}
STYLE_IDS = ['jessa', 'kordas', 'brenna', 'neris', 'sienna', 'tobb', 'ilvera', 'merek', 'sael', 'tarra']


def style_sheet(race, dest):
    """Лист стиля: 6 лиц эталонов ДРУГИХ рас (только манера рисунка), чтобы не копировалось одно лицо."""
    from PIL import Image
    own = {b['sample'] for b in BRIEFS.values() if b['race'] == race} | ({'brenna', 'rekk'} if race == 'orc' else set())
    ids = [i for i in STYLE_IDS if i not in own][:6]
    im = Image.new('RGB', (3 * 384, 2 * 384), (58, 58, 62))
    for k, i in enumerate(ids):
        im.paste(Image.open(os.path.join(REFS, f'{i}_face.png')).convert('RGB').resize((384, 384)), ((k % 3) * 384, (k // 3) * 384))
    im.save(dest)


def prompt(b):
    from traits import describe
    marks = []
    if 'Marked' in b['tags'] or b['id'] == 'marked':
        marks.append('the sign of the Marked: a softly glowing mark on the palm or back of one hand, the hand LOWERED at chest or belt level (resting on the chest, a belt or a weapon pommel), never raised')
    if 'Renegade' in b['tags']:
        marks.append('crossed-out red ritual cords around the neck (a Renegade who left the sorcerers); no hood unless listed in the appearance')
    extra = '; '.join(x for x in [ELEM.get(b['element'] or 'neutral', ''), rank_cue(b['rank'])] + marks if x)
    look = describe(LOOKS[b['id']]) if b['id'] in LOOKS else CLASS_CUE.get(b['cls'] or '', '')
    race = RACE_EN[b['race']].split(' (')[0]
    fix = f"Fix of a previous attempt: {FIXES[b['id']]}\n" if b['id'] in FIXES else ''
    if b['race'] == 'gnome':
        fix += ("For gnomes style.png is the approved gnome reference (Tobb): match its charming stylization and proportions exactly — "
                "large bright expressive eyes, small neat nose, smooth skin, lively friendly expression, head and ears in the same proportion — "
                "but draw a DIFFERENT individual (different face, hair, outfit). No grumpy wrinkled caricature, no oversized heavy face, no moustache.\n")
    return f"""Attached: style.png — six portraits of OTHER characters showing only the painting style, lighting, framing and background to match (do not copy any of their faces, races or outfits); race.png — a full-body turnaround showing the anatomy of the {race} race (copy only the race anatomy, not the person, face, hair or outfit).
Use your built-in image generation tool (do not draw with code) to create ONE new square portrait (about 1024x1024) and save it as out/{b['id']}_face.png.

Who: {b['name_en']} ("{b['nick_en']}"), a {gender(b)} of the {RACE_EN[b['race']]} race, class {b['cls'] or 'the Marked avatar'}. Character note: {b['line_en']}
Background story (Russian, for personality only; the race is ALWAYS {race}): {b['bio']}

APPEARANCE — mandatory, every item must be clearly visible (fur/skin/scale colour and horn shape exactly as listed); it makes this hero instantly distinguishable from all other heroes of the same race: {look}.
Also show: {extra}.
{'A woman: clearly feminine face and figure.' if gender(b) == 'woman' else 'A man: clearly masculine face.' if gender(b) == 'man' else ''}

Rules:
- Painted Korean MMO key-art rendering like style.png; a unique individual, not a generic handsome template face.
- Pose: calm portrait pose. Hands are never raised; if a hand is in the frame it is lowered at chest or belt level. Weapons and staffs stay BELOW the shoulder line (a hilt at the hip, a strap across the chest, a shield rim at the shoulder edge); nothing sticks up behind the head or shoulders, nothing floats in the air. The class may show only through clothing and armour.
- Head and shoulders, face almost frontal (slight 3/4), eyes open (unless blind), centre between the pupils at about 50% of the width and 42% of the height, the head about half of the frame height, with a clear margin of background above the highest point (horns, crest, hair, hat) and the shoulders inside the frame.
- Plain flat neutral dark-grey background (#3A3A3E), no scenery, no bokeh; soft rim light; face evenly lit and readable; nothing covers the face; race features readable at 64 px.
- No text, letters, logos, watermark or frame. Original character, not from any existing game.
{fix}After saving, write out/prompt.md with the exact prompt used."""


POSEFIX = set(json.load(open(os.path.join(P, 'posefix.json')))) if os.path.exists(os.path.join(P, 'posefix.json')) else set()
POSENOTE = json.load(open(os.path.join(P, 'posefix.json'))) if os.path.exists(os.path.join(P, 'posefix.json')) else {}


EDIT = json.load(open(os.path.join(P, 'edit.json'))) if os.path.exists(os.path.join(P, 'edit.json')) else {}


def edit_prompt(b):
    return f"""Attached: same.png — the approved portrait of this character.
Use your built-in image generation tool (do not draw with code) to redraw it as ONE new square portrait (about 1024x1024) and save it as out/{b['id']}_face.png.

Keep EXACTLY the same character: the same face shape, age, skin/fur/scales, eyes, hair and hairstyle, marks, headwear, outfit, colours, race features and pose; the same painted rendering style, framing and the plain flat dark-grey background.
Change ONLY the facial hair: {EDIT[b['id']]}
No long drooping moustache, no handlebar or pencil moustache, no thin or wispy goatee, no mutton chops, no stringy, forked or beaded beard.
Hands stay lowered, weapons below the shoulders, nothing floating. No text, letters, logos, watermark or frame.
After saving, write out/prompt.md with the exact prompt used."""


def posefix_prompt(b):
    marked = 'Keep the sign of the Marked: a softly glowing mark on the palm or back of one hand, but the hand LOWERED at chest or belt level. ' if ('Marked' in b['tags'] or b['id'] == 'marked') else ''
    return f"""Attached: same.png — the approved portrait of this character.
Use your built-in image generation tool (do not draw with code) to redraw it as ONE new square portrait (about 1024x1024) and save it as out/{b['id']}_face.png.

Keep EXACTLY the same character: the same face, age, skin/fur/scales, eyes, hair and hairstyle, beard, marks, headwear, outfit, colours and race features; the same painted rendering style, framing (head and shoulders, eyes at about 42% of the height), and the plain flat dark-grey background.
Change ONLY the pose and props. Problem in same.png: {POSENOTE.get(b['id'], 'raised hand or weapon above the shoulders')}.
- Hands are never raised; if a hand is visible it is lowered at chest or belt level. {marked}
- Weapons, staffs, spears, bows, banner poles and tools stay BELOW the shoulder line or are removed (a hilt at the hip, a strap across the chest, a shield rim at the shoulder edge are fine). Nothing sticks up behind the head or shoulders.
- Nothing floats in the air: no hovering orbs, runes, sparks, flames, books or spirits near the head.
- No text, letters, logos, watermark or frame.
After saving, write out/prompt.md with the exact prompt used."""


def run(hid, force=False):
    b = BRIEFS[hid]
    d = os.path.join(P, 'jobs', hid)
    out = os.path.join(d, 'out', f'{hid}_face.png')
    if os.path.exists(out) and not force:
        return hid, 'skip', 0
    os.makedirs(os.path.join(d, 'out'), exist_ok=True)
    if hid in EDIT or hid in POSEFIX:
        src = out if os.path.exists(out) else os.path.join(REFS, f'{hid}_face.png')
        shutil.copy(src, os.path.join(d, 'same.png'))
        open(os.path.join(d, 'prompt.txt'), 'w').write(edit_prompt(b) if hid in EDIT else posefix_prompt(b))
        t = time.time()
        with open(os.path.join(d, 'run.log'), 'w') as log, open(os.path.join(d, 'prompt.txt')) as inp:
            rc = subprocess.run(['codex', 'exec', '--skip-git-repo-check', '-s', 'workspace-write', '-C', d,
                                 '-i', 'same.png', '-'], stdin=inp, stdout=log, stderr=subprocess.STDOUT, timeout=900).returncode
        return hid, ('ok' if os.path.exists(out) and os.path.getmtime(out) > t else f'fail rc={rc}'), round(time.time() - t)
    s = 'brenna' if b['race'] == 'orc' else b['sample']
    if b['race'] == 'gnome':
        shutil.copy(os.path.join(REFS, 'tobb_face.png'), os.path.join(d, 'style.png'))
    else:
        style_sheet(b['race'], os.path.join(d, 'style.png'))
    shutil.copy(os.path.join(REFS, f'{s}_turn.png'), os.path.join(d, 'race.png'))
    open(os.path.join(d, 'prompt.txt'), 'w').write(prompt(b))
    t = time.time()
    with open(os.path.join(d, 'run.log'), 'w') as log, open(os.path.join(d, 'prompt.txt')) as inp:
        rc = subprocess.run(['codex', 'exec', '--skip-git-repo-check', '-s', 'workspace-write', '-C', d,
                             '-i', 'style.png', '-i', 'race.png', '-'], stdin=inp, stdout=log, stderr=subprocess.STDOUT, timeout=900).returncode
    ok = os.path.exists(out)
    return hid, ('ok' if ok else f'fail rc={rc}'), round(time.time() - t)


def main():
    a = sys.argv[1:]
    jobs = int(a[a.index('--jobs') + 1]) if '--jobs' in a else 8
    force = '--force' in a
    sel = a[0]
    if sel == 'all':
        ids = [i for i, b in BRIEFS.items() if not b['is_sample']]
    elif sel.startswith('file:'):
        ids = [l.strip() for l in open(sel[5:]) if l.strip()]
    else:
        ids = sel.split(',')
    status_path = os.path.join(P, 'status.jsonl')
    with ThreadPoolExecutor(jobs) as ex, open(status_path, 'a') as st:
        for hid, res, sec in ex.map(lambda i: run(i, force), ids):
            st.write(json.dumps({'id': hid, 'res': res, 'sec': sec}) + '\n'); st.flush()
            print(hid, res, sec, flush=True)


if __name__ == '__main__':
    main()
