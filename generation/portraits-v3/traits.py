"""Уникальная внешность героя внутри расы: оси признаков и раздача с максимальным различием.

traits.py assign [--keep keep.json]  -> looks.json {id: {axis: value, ...}}
Сохранённые портреты (keep.json: {id: {axis: value}}) участвуют как занятые сочетания.
"""
import json, os, random, re, sys
from gen import BRIEFS, gender

P = os.path.dirname(os.path.abspath(__file__))

AGE = ['young (about 20)', 'adult (about 30)', 'middle-aged (about 45)', 'old (about 65, deep wrinkles)']
FACE = ['narrow long face, high cheekbones', 'broad square jaw', 'round soft face', 'gaunt hollow cheeks',
        'heart-shaped face, pointed chin', 'heavy brow, wide flat nose', 'hooked nose, thin lips', 'button nose, full cheeks']
EYES = ['ice-blue eyes', 'dark brown eyes', 'green eyes', 'amber eyes', 'grey eyes', 'hazel eyes', 'violet eyes',
        'heterochromia (one blue, one brown eye)', 'black eyes']
MARK = ['a diagonal scar across the nose', 'a scar through one eyebrow', 'a missing ear tip / notched ear', 'freckles',
        'a black eyepatch over one eye', 'tribal face paint stripes', 'a burn mark on one cheek', 'a nose ring and ear piercings',
        'a small facial tattoo under one eye', 'a split lip scar', 'a beauty mark and painted lips' , 'no marks, clean face',
        'a crooked once-broken nose', 'blind milky eyes (one or both)']
OUTFIT_COL = ['crimson', 'forest green', 'navy blue', 'mustard yellow', 'teal', 'plum purple', 'black', 'ivory white',
              'burnt orange', 'sky blue', 'chestnut brown leather', 'steel grey', 'rose pink', 'olive drab']
HEAD = ['bare head', 'a metal circlet', 'a leather headband', 'a wide-brimmed hat', 'a feathered cap', 'a helmet without visor',
        'a bandana', 'a fur hat', 'a hood pushed back', 'a jewelled hair pin', 'a wreath / laurel', 'a turban or head wrap']
CLASS_STYLE = {
    'tank': ['full plate with a tower shield', 'scale mail with a round shield', 'brigandine with a kite shield', 'heavy lamellar with a spiked shield'],
    'warrior': ['chainmail and a sword hilt at the hip', 'leather harness with axe heads at the belt', 'padded gambeson and a spear shaft held low', 'half-plate with a hammer at the belt', 'bare-armed with leather bracers'],
    'archer': ['green ranger cloak and a quiver strap', 'light scale vest and crossbow', 'fur-trimmed hunter coat and recurve bow', 'quilted jacket and a bowstring across the chest'],
    'rogue': ['dark leather with many straps and daggers', 'long coat and a rapier', 'scarf over the neck and throwing knives', 'patched street clothes and a stiletto'],
    'mage': ['embroidered high-collar robe with a glowing orb pendant', 'layered silk robe with a crystal amulet', 'travel coat with spell scrolls', 'ornate mantle with glowing rune embroidery'],
    'summoner': ['robe with a small spirit beast on the shoulder', 'bone charms and a summoning circle glow', 'feathered cloak and a spirit bird', 'chains and a bound elemental wisp'],
    'healer': ['white vestments with a glowing holy symbol', 'herbalist apron and a vial', 'monk robe and prayer beads', 'priestly stole and a sun pendant'],
    'buffer': ['war horn and banner', 'lute and colourful bard outfit', 'drum and tribal sash', 'herald tabard with a banner emblem', 'flute and travelling minstrel cape'],
    'debuffer': ['dark tome and hex sigils', 'voodoo charms and a bone staff', 'plague mask hanging on the neck and a censer', 'cursed chains and violet glow'],
    'crafter': ['leather apron and smith hammer', 'goggles and brass tools', 'jeweller loupe and fine tools', 'carpenter belt and saw', 'alchemist gloves and flasks'],
    'treasure_hunter': ['satchel of coins and keys', 'rolled map and lantern', 'climbing rope and pickaxe', 'compass and treasure pouch'],
    None: ['the ragged travel clothes of a wanderer'],
}
HUMAN_SKIN = ['very fair skin', 'freckled pale skin', 'olive skin', 'tanned skin', 'light brown skin', 'deep brown skin', 'ruddy weathered skin', 'golden-tan skin']
HAIR_M = ['shaved head', 'short cropped hair', 'long loose hair', 'topknot', 'braided warrior plaits', 'curly mop', 'slicked-back hair',
          'mohawk', 'ponytail', 'receding hairline', 'wild unkempt mane', 'side-shaved undercut']
HAIR_F = ['long straight hair', 'short pixie cut', 'high ponytail', 'single long braid', 'twin buns', 'curly voluminous hair',
          'shaved sides with a braid', 'bob cut', 'crown braid', 'wavy shoulder-length hair', 'loose hair with small braids']
HAIR_COL = ['black', 'dark brown', 'chestnut', 'copper red', 'blond', 'platinum', 'ash grey', 'white', 'auburn', 'sandy']
# Св-112, замечание владельца 07.12: без длинных висячих усов, бакенбард и козлиных бородок; большинство мужчин бритые или с короткой бородой
BEARD = ['clean-shaven'] * 5 + ['stubble'] * 2 + ['short trimmed beard'] * 2 + ['full thick beard', 'long grey beard']

R = {
    'human': {'skin': HUMAN_SKIN},
    'half_elf': {'skin': HUMAN_SKIN, 'ears': ['short slightly pointed ears', 'medium pointed ears with earrings']},
    'halfling': {'skin': HUMAN_SKIN, 'build': ['plump', 'wiry', 'stocky', 'slender']},
    'high_elf': {'skin': ['porcelain skin', 'golden-tan skin', 'warm brown skin', 'pale ivory skin', 'olive skin'],
                 'ears': ['very long swept-back ears', 'long upright ears', 'long ears with gold cuffs']},
    'dark_elf': {'skin': ['ash-grey skin', 'slate-blue skin', 'dusky lilac skin', 'charcoal skin', 'pale moon-white skin', 'smoky violet skin'],
                 'ears': ['very long swept-back ears', 'long ears with silver rings', 'long notched ears'],
                 'hair_col': ['white', 'silver', 'black', 'deep red', 'pale lavender', 'ash blond']},
    'dwarf': {'skin': HUMAN_SKIN, 'beard': ['huge forked beard', 'beard braided with metal rings', 'short square beard', 'long beard tucked into belt',
                                         'red bushy beard', 'twin-braided beard', 'beard with beads', 'singed short beard']},
    'gnome': {'skin': HUMAN_SKIN, 'hair_col': ['bright pink', 'teal', 'snow white', 'orange', 'lavender', 'green', 'copper', 'silver'],
              'ears': ['huge round ears', 'long droopy ears', 'pointy upright ears']},
    'orc': {'skin': ['olive-green skin', 'dark moss-green skin', 'grey-green skin', 'brown-green skin', 'pale jade skin', 'swamp-teal skin'],
            'tusks': ['small tusks', 'huge curved tusks', 'one broken tusk', 'tusks with gold caps', 'filed sharp tusks']},
    'minotaur': {'skin': ['white fur', 'piebald brown-and-white fur', 'red-brown fur', 'golden dun fur', 'ash-grey fur', 'cream fur', 'brindle striped fur', 'strawberry roan fur'],
                 'horns': ['long sweeping horns', 'short thick horns', 'one horn broken', 'horns curled forward', 'ringed ridged horns',
                           'horns capped with bronze', 'horns swept back', 'horns with carved runes', 'very wide flat horns'],
                 'extra': ['nose ring', 'no nose ring', 'braided forelock', 'shaggy mane', 'beaded chin tuft', 'ear tags and rings']},
    'centaur': {'skin': HUMAN_SKIN, 'coat': ['black horse coat', 'grey dappled coat', 'chestnut coat', 'palomino coat', 'bay coat', 'pinto coat']},
    'dryad': {'skin': ['white birch bark skin', 'dark oak bark skin', 'red cherry bark skin', 'grey willow bark skin', 'pine bark skin with resin', 'mossy green bark skin'],
              'foliage': ['spring leaves and blossoms', 'autumn red-orange leaves', 'pine needles and cones', 'mushrooms and moss', 'white flowers', 'ivy vines', 'cherry blossoms', 'bare twigs with berries']},
    'triton': {'skin': ['pearl-white skin with blue scales', 'sea-green skin', 'coral-pink scales', 'deep-blue skin', 'silver scales', 'golden scales'],
               'hair_col': ['teal', 'sea-green', 'deep ocean blue', 'coral pink', 'pearl white', 'black', 'silver', 'kelp brown'],
               'fins': ['large translucent ear fins', 'small spiky ear fins', 'frilled ear fins with spots', 'fin crest on the head']},
    'lizardfolk': {'skin': ['emerald scales', 'sand-yellow scales', 'black scales', 'red-orange scales', 'blue-grey scales', 'striped brown scales'],
                   'crest': ['tall frill crest', 'spiky horn crest', 'small rounded crest', 'feathered crest', 'double fin crest']},
    'naga': {'skin': ['cobra gold-black scales', 'emerald scales', 'crimson scales', 'white albino scales', 'blue banded scales', 'brown diamond pattern'],
             'hood': ['wide hood with eye spots', 'narrow hood', 'hood with jewelled rim', 'hood with tattoos']},
    'ifrit': {'skin': ['ash-grey skin with bright orange ember cracks', 'crimson-red skin with yellow ember cracks', 'smoky blue-grey skin with blue flame cracks',
                       'polished bronze skin with white-gold cracks', 'pale stone-white skin with green flame cracks', 'deep red-orange skin like cooling lava'],
              'hair_col': ['living flame hair', 'smoke hair', 'black hair with ember tips', 'white-hot hair', 'blue flame hair']},
    'draconid': {'skin': ['red scales', 'black scales', 'bronze scales', 'green scales', 'white scales', 'blue scales', 'gold scales'],
                 'horns': ['long backswept horns', 'curved ram horns', 'multiple small horns crown', 'short stubby horns', 'one long and one broken horn']},
    'demigod': {'skin': ['storm aura with lightning', 'sun aura golden', 'moon aura silver', 'sea aura with water', 'forest aura with leaves', 'frost aura', 'fire aura', 'starlight aura']},
    'astral': {'skin': ['indigo starfield body', 'teal nebula body', 'golden nebula body', 'rose nebula body', 'white starlight body', 'emerald nebula body', 'crimson nebula body'],
               'shape': ['humanoid face with starry skin', 'smooth faceless head with glowing eyes', 'crystalline facets', 'halo of orbiting stars', 'face like a mask of light', 'horned silhouette of stars']},
    'giant': {'skin': ['grey granite with cracks', 'white marble with veins', 'blue-grey slate with layers', 'mossy green stone', 'pale limestone with fossils', 'sparkling quartzite'],
              'crystal': ['cyan crystal veins', 'amber crystal veins', 'violet crystal veins', 'red lava veins', 'green crystal veins', 'no veins, runes carved']},
}
HUMANLIKE = {'human', 'half_elf', 'halfling', 'high_elf', 'dark_elf', 'dwarf', 'centaur'}
NONHUMAN_BAN = {'a turban or head wrap', 'a bandana', 'a feathered cap', 'tribal face paint stripes', 'heavy brow, wide flat nose',
                'drum and tribal sash', 'bone charms and a summoning circle glow', 'voodoo charms and a bone staff', 'a nose ring and ear piercings',
                'a small facial tattoo under one eye'}
NO_HAIR = {'minotaur', 'lizardfolk', 'naga', 'astral', 'giant'}


def axes(race, sex):
    r = R[race]
    a = {'age': AGE, 'face': FACE, 'eyes': EYES, 'mark': MARK, 'outfit_colour': OUTFIT_COL, 'headwear': HEAD, 'skin': r['skin']}
    for k in ('ears', 'build', 'tusks', 'horns', 'extra', 'coat', 'foliage', 'fins', 'crest', 'hood', 'shape', 'crystal'):
        if k in r:
            a[k] = r[k]
    if race not in NO_HAIR and race != 'dryad':
        a['hair'] = HAIR_F if sex == 'woman' else HAIR_M
        a['hair_colour'] = r.get('hair_col', HAIR_COL)
        if sex != 'woman' and race not in ('dark_elf', 'high_elf', 'half_elf', 'triton', 'gnome'):
            a['beard'] = r.get('beard', BEARD)
    if race in ('astral', 'giant', 'demigod', 'ifrit', 'dryad'):
        a.pop('face', None) if race in ('astral', 'giant') else None
    return a


OLD = re.compile(r'\b(старик|старуха|старый|старая|старого|старой|пожил\w*|седой|седая|седин\w*|седобород\w*|дряхл\w*)', re.I)
YOUNG = re.compile(r'\b(юн\w*|юноша|молод\w+|мальчишк\w*|девчонк\w*|подросток)', re.I)


def bio_overrides(b):
    t = b['bio'] + ' ' + b['line_ru']
    o = {}
    if OLD.search(t):
        o['age'] = AGE[3]
    elif YOUNG.search(t):
        o['age'] = AGE[0]
    if re.search(r'\bслеп', t, re.I):
        o['mark'] = 'blind milky eyes (one or both)'
    elif re.search(r'одноглаз|без глаза|выбит\w* глаз', t, re.I):
        o['mark'] = 'a black eyepatch over one eye'
    if re.search(r'рыж', t, re.I):
        o['hair_colour'] = 'copper red'
    if re.search(r'\bлыс', t, re.I):
        o['hair'] = 'shaved head'
    return o


def distance(a, b):
    return sum(1 for k in a if k in b and a[k] != b[k])


def assign(ids, keep, seed=7):
    rnd = random.Random(seed)
    looks = {i: keep[i] for i in ids if i in keep}
    for hid in [i for i in ids if i not in keep]:
        b = BRIEFS[hid]
        sex = gender(b)
        ax = axes(b['race'], sex)
        ax['class_style'] = CLASS_STYLE[b['cls']]
        ax['headwear'] = HEAD + ['bare head'] * 8
        if b['race'] not in HUMANLIKE:
            # Св-112, разбор 07.12: у нечеловеческих рас эти признаки вместе с тёмной кожей читаются как карикатура
            ax['headwear'] = [h for h in ax['headwear'] if h not in NONHUMAN_BAN]
            ax['mark'] = [m for m in ax['mark'] if m not in NONHUMAN_BAN]
            if 'face' in ax:
                ax['face'] = [f for f in ax['face'] if f not in NONHUMAN_BAN]
            ax['class_style'] = [c for c in ax['class_style'] if c not in NONHUMAN_BAN] or ax['class_style']
        ax['mark'] = [m for m in MARK if not m.startswith('blind') and (sex == 'woman' or 'lips' not in m)
                      and (b['race'] in HUMANLIKE or m not in NONHUMAN_BAN)]
        fixed = {k: v for k, v in bio_overrides(b).items() if k in ax}
        best, best_score = None, -1
        for _ in range(400):
            cand = {k: (fixed[k] if k in fixed else rnd.choice(v)) for k, v in ax.items()}
            others = [looks[o] for o in looks]
            score = min((distance(cand, o) for o in others), default=99)
            # редкие значения лучше: штраф за частоту
            freq = sum(sum(1 for o in others if o.get(k) == v) for k, v in cand.items())
            s = score * 1000 - freq
            if s > best_score:
                best, best_score = cand, s
        looks[hid] = best
    return looks


def describe(look):
    order = ['age', 'skin', 'face', 'build', 'eyes', 'ears', 'hair', 'hair_colour', 'beard', 'tusks', 'horns', 'extra', 'coat',
             'foliage', 'fins', 'crest', 'hood', 'shape', 'crystal', 'mark', 'headwear', 'class_style', 'outfit_colour']
    parts = []
    for k in order:
        if k in look:
            v = look[k]
            if k == 'hair_colour':
                v = f'{v} hair'
            elif k == 'outfit_colour':
                v = f'dominant outfit colour {v}'
            elif k == 'class_style':
                v = f'outfit and props: {v}'
            parts.append(v)
    return '; '.join(parts)


if __name__ == '__main__':
    keep = json.load(open(sys.argv[sys.argv.index('--keep') + 1])) if '--keep' in sys.argv else {}
    by_race = {}
    for i, b in BRIEFS.items():
        by_race.setdefault(b['race'], []).append(i)
    looks = {}
    for race, ids in sorted(by_race.items()):
        looks.update(assign(ids, keep))
    json.dump(looks, open(os.path.join(P, 'looks.json'), 'w'), ensure_ascii=False, indent=1)
    import statistics
    for race, ids in sorted(by_race.items()):
        d = [min(distance(looks[a], looks[b]) for b in ids if b != a) for a in ids if a not in keep]
        print(race, len(ids), 'min-dist', min(d) if d else '-', 'mean', round(statistics.mean(d), 1) if d else '-')
