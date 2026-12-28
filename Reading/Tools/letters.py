"""Reading rule: what a character sees instead of a text.

Reading level 0: the letters of every word are shuffled, numbers too.   1 (Reading I): the first letter stays in place, numbers are right.
2 (Reading II): only longer words (SHUFFLE_FROM), and their first and last letter stay.   3 (Reading III): clean text.
RUNES: a book in a language the character does not know; every letter and digit is a sign, whatever the reading level.

Signs are ordinary characters (SIGNS) that Polish and English do not use; the font `reading.ttf` draws them as signs.
Runs offline: the TLK build stores the versions of every text, per language. Integer math stays below 2^31, so the
rule also ports 1:1 to NWScript when a text is written in the game.   Self-check: python letters.py
The five rows of one text, in the order of the TLK: python letters.py en "Text of the page"   (pl or en)
"""
import re
import sys

SIGNS = "áâäçéëíîôöúüýßšžÁÂÄÇÉËÍÎ"        # 24 slots, the same byte in cp1250 and cp1252
RUNES = 4
VERSIONS = 5                               # rows per text in the TLK: levels 0 to 3 and RUNES
SHUFFLE_FROM = {"pl": 5, "en": 4}          # English words are shorter: this shuffles about half of them in both
SALT = "reading"
WORD = re.compile(r"[^\W_]+")


def seed(word):
    h = 7
    for b in (SALT + word.lower()).encode("cp1250"):
        h = (h * 251 + b) % 65521
    return h


def step(s):
    return (s * 251 + 97) % 65521


def encode_word(word, level, lang="pl"):
    if level == 3:
        return word
    s = step(seed(word))
    if level == RUNES:
        out, last = "", -1
        for _ in word:
            s = step(s)
            i = s % len(SIGNS)
            last = (i + 1) % len(SIGNS) if i == last else i      # no doubled signs
            out += SIGNS[last]
        return out
    if level and any(c.isdigit() for c in word) or level == 2 and len(word) < SHUFFLE_FROM[lang]:
        return word
    a, b = min(level, 1), len(word) - (level == 2)               # the letters from a to b move
    low = word.lower()
    mid = list(low[a:b])
    for i in range(len(mid) - 1, 0, -1):
        s = step(s)
        j = s % (i + 1)
        mid[i], mid[j] = mid[j], mid[i]
    if "".join(mid) == low[a:b]:
        mid = mid[1:] + mid[:1]
    out = low[:a] + "".join(mid) + low[b:]
    return out[0].upper() + out[1:] if word[0].isupper() else out


def rune_number(n):
    """Page numbers get signs of their own: hashed ones may repeat on facing pages."""
    return SIGNS[n * 5 % len(SIGNS)]


def encode(text, level, lang="pl"):
    bad = set(text) & set(SIGNS)
    if bad:
        raise ValueError(f"letters reserved for signs: {sorted(bad)}")
    return WORD.sub(lambda m: encode_word(m[0], level, lang), text)


def selfcheck():
    t = "Trzeciej nocy mgła podeszła pod same mury. W roku 1312 strażnik zgasił latarnię i zamknął bramę."
    e = [encode(t, n) for n in range(VERSIONS)]
    assert e[3] == t and all(len(x) == len(t) for x in e)
    assert not any(c.isalnum() and c not in SIGNS for c in e[RUNES])                   # nothing leaks in runes
    for n in range(3):                                                                 # letters only move
        assert all(sorted(a.lower()) == sorted(b.lower()) for a, b in zip(t.split(), e[n].split()))
    changed = [sum(a != b for a, b in zip(t.split(), x.split())) for x in e[:4]]
    assert changed[0] >= changed[1] > changed[2] > changed[3] == 0, changed            # every level reads better
    assert all(a[0] == b[0] for a, b in zip(t.split(), e[1].split())) and "1312" in e[1] and "1312" not in e[0]
    assert "strażnik" not in e[2] and "nocy" in e[2] and "1312" in e[2]
    assert encode("mur i mur", 0)[:3] == encode("mur i mur", 0)[-3:]                   # same word, same look
    assert encode("aaaaaa", 2) == "aaaaaa" and encode("w", 0) == "w"                   # nothing to shuffle, no crash
    assert not set(SIGNS) & set("ąćęłńóśźżĄĆĘŁŃÓŚŹŻ") and SIGNS.encode("cp1250") == SIGNS.encode("cp1252")
    en = "The guard don't open the gate after dark."
    assert encode(en, 3, "en") == en and encode(en, 2, "en").startswith("The g") and "gate" not in encode(en, 2, "en")
    assert "gate" in encode(en, 2, "pl")
    for n in range(VERSIONS):
        encode(t, n).encode("cp1250"), encode(en, n, "en").encode("cp1252")            # every version fits its TLK edition
    try:
        encode("café", 0, "en")
        raise SystemExit("FAIL: reserved letter accepted")
    except ValueError:
        pass
    print("PASS")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if len(sys.argv) == 3 and sys.argv[1] in SHUFFLE_FROM:
        for n in range(VERSIONS): print(encode(sys.argv[2], n, sys.argv[1]))
    elif len(sys.argv) > 1: raise SystemExit(__doc__)
    else: selfcheck()
