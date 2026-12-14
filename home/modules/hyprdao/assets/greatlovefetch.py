#!/usr/bin/env python3
"""greatlovefetch - a random Fang Yuan quote, Chinese over English.

Part of the hyprdao rice. Quotes are short excerpts; chapter notes are
approximate where the source collection marked them so.
"""

import argparse
import os
import random
import shutil
import sys
import unicodedata
from pathlib import Path

# (chinese, english, chapter)
QUOTES = [
    (
        "人类只活百年，如梦幻泡影。人活在这个世界上是为了什么？无非是走上一遭，见证精彩罢了。我虽然不想死，但却不畏惧死亡。我已走在路上，纵死无悔。这世上唯一缺少的，就是后悔药。",
        "Humans only live for a hundred years, like a dream, an illusion, a bubble. What is the point of living in this world? Nothing more than walking the road once and witnessing its splendor. Although I do not want to die, I do not fear death. I am already on my path; even if I die, I have no regrets. The only thing this world lacks is a medicine for regret.",
        "~169",
    ),
    (
        "因为艰苦能磨砺意志，意志坚定之人不会被世俗之事所诱惑。今天我踏草地，以后我将踏山河！从今日起，我将走上至尊之路！扫荡大地，笑傲世间。",
        "Because hardship tempers the will, and those with a firm will are not lured by worldly affairs. Today I step on grass; later I shall step on mountains and rivers! From today, I walk the path of supremacy! Sweep the earth, and laugh at the world.",
        "~291",
    ),
    (
        "我宁可负天下人，也不愿天下人负我！",
        "I would rather betray the whole world than let the whole world betray me!",
        "~127",
    ),
    (
        "只有永恒生命，这个宏伟而遥不可及的目标，才能让人生旅途变得有趣。这就是我赋予此生的意义！追求永恒生命，并非害怕死亡或失败。我平静地接受死亡和失败。",
        "Only eternal life, this grand and unreachable goal, can make the journey of life interesting. This is the meaning I give this life! To pursue eternal life is not to fear death or failure. I accept death and failure calmly.",
        "~567",
    ),
    (
        "人如孤岛，漂浮在命运之海中。人类的相遇如同这些孤岛的碰撞，最终会分离，走向毁灭。这就是人生的真相。",
        "Humans are like isolated islands, floating in the sea of fate. Human encounters are like the collisions of these lonely islands; in the end they separate, and head toward destruction. This is the truth of life.",
        "~131",
    ),
    (
        "做魔头就是要无情残酷，杀人毁灭。天地不容——与世为敌，仍要承担后果。",
        "To be a demon is to be merciless and cruel, a murderer and destroyer. Heaven and earth will not tolerate it: becoming an enemy of the world, and still bearing the consequences.",
        "1",
    ),
    (
        "我喜欢无足鸟，你知道为什么吗？因为它没有腿，只有翅膀，因此它别无选择，只能飞翔。当它落地时，那便意味着它的毁灭。",
        "I like the footless bird, do you know why? Because it has no legs, only wings, so it has no choice but to fly. When it lands, that means its destruction.",
        "~227",
    ),
    (
        "不要低估旁人的智慧，只有蠢材才会认为别人愚蠢。",
        "Never underestimate the wisdom of those around you. Only a fool thinks other people are stupid.",
        "",
    ),
    (
        "人生在世，征服为本。征服敌人，征服自己……",
        "To live in this world is to conquer: conquer the enemy, conquer oneself...",
        "~542",
    ),
    (
        "态度是心的面具。心胸浅薄之人，常会因为咒骂而愤怒，因为夸赞而喜悦。但其实这些都不过是旁人对你的看法罢了。",
        "Attitude is the mask of the heart. Shallow-hearted people grow angry at curses and joyful at praise. But in truth, those are nothing but other people's opinions of you.",
        "",
    ),
    (
        "曾经我呐喊，渐渐失去了声音。曾经我哭泣，渐渐失去了眼泪。曾经我悲伤，渐渐能够承受一切。曾经我振作，渐渐变得对世界漠然。如今，我只剩下一张毫无表情的脸。我的目光坚硬如磐石，只有坚持留存在心中。这就是我这个小人物，方源的——坚持！",
        "Once I screamed, and gradually lost my voice. Once I cried, and gradually lost my tears. Once I grieved, and gradually became able to bear everything. Once I rallied, and gradually became indifferent to the world. Now all that remains is an expressionless face. My gaze is hard as a monolith; only perseverance remains in my heart. This is the perseverance of me, an insignificant little character: Fang Yuan!",
        "~1285",
    ),
    (
        "我挣扎着在凡间生存，我来到这个世界，加入这个世界。我活出了自己的人生，我按照自己的心意去活。即使风浪把我抛上抛下，将我送到死亡的边缘，我也绝不悲伤、哀叹、恐惧或担忧。我会细细品味这些滋味，我会狂笑到最后。我忠于自己的本性。我是一个真人！",
        "I struggle to survive in the mortal world. I came into this world, and joined this world. I lived my own life, I lived according to my own heart. Even if the waves throw me up and down, sending me to the edge of death, I will never grieve, lament, fear, or worry. I will savor these tastes to the full. I will laugh madly to the very end. I am loyal to my own nature. I am a true man!",
        "",
    ),
    (
        "在这个世界上，任何人都可以活，任何人都可以死，但没有人是无辜的。",
        "In this world, anybody can live, anybody can die, but nobody is innocent.",
        "",
    ),
    (
        "凡夫俗子岂识我，非到末路不甘休。",
        "How could ordinary mortals know me? I will not rest until the very end of the road.",
        "",
    ),
    (
        "落魄谷中寒风吹，春秋蝉鸣少年归。",
        "In the valley of despair, cold winds blow. The Spring Autumn Cicada cries, and the youth returns.",
        "",
    ),
    (
        "人是万物之灵，蛊是天地真精。",
        "Man is the spirit of all living beings; Gu are the true essence of heaven and earth.",
        "1",
    ),
    (
        "有人的地方，就有利益；有利益的地方，就有争斗。",
        "Where there are people, there are benefits. Where there are benefits, there is conflict.",
        "~172",
    ),
    (
        "制度都是上位者维护利益的工具。",
        "Systems are tools that those above use to protect their benefits.",
        "~172",
    ),
    (
        "万物平衡，这个世界上没有全方面强盛的蛊，有优点必有缺点。",
        "All things are balanced. In this world there is no Gu that is strong in every aspect; where there are advantages, there must be flaws.",
        "~177",
    ),
    (
        "人年轻的时候，总以为自己能改变世界。但当人长大之后，才会渐渐发现，自己保持本色，而没有被这个世界改变，已经算得上伟大的成功了。",
        "When people are young, they always think they can change the world. But when they grow up, they gradually discover that keeping their true nature, and not being changed by this world, is already a great success.",
        "~178",
    ),
    (
        "春秋蝉若是有效，我来生仍是魔！",
        "If the Spring Autumn Cicada is effective, in my next life I shall still be a demon!",
        "1",
    ),
    (
        "为了永生，恐惧不能阻挡我，我将勇往直前！懒惰不能阻挡我，我将永不懈怠！痛苦不能阻挡我，神魔不能阻挡我，天地也不能阻挡我！",
        "For the sake of immortality, fear cannot stop me, I will charge forward relentlessly! Laziness cannot stop me, I will never slack for even a moment! Pain cannot stop me, gods and demons cannot stop me, even heaven and earth cannot stop me!",
        "289",
    ),
    (
        "若不能永生，九转蛊仙与沟渠中的一堆粪土有何区别？",
        "If one cannot live forever, what difference is there between a rank nine Gu Immortal and a pile of shit in the gutter?",
        "464",
    ),
    (
        "青山落日，秋月春风。回首成败，一切成空。",
        "The sun sets over the blue mountain; autumn moon, spring wind. Looking back on success and failure, everything is empty.",
        "1",
    ),
    (
        "白雪茫茫，我独行天地间。无牵无挂，孤影自在。",
        "White snow blankets the land as I travel alone through heaven and earth. Without attachments, my solitary shadow moves freely.",
        "123",
    ),
    (
        "在这个世界上生存，靠的是拳头，是实力。实力强，那就有资格占据更多的利益。实力弱，那就低调行事，暗暗积蓄力量。",
        "To survive in this world, you rely on your fists, on strength. If you are strong, you have the right to occupy more benefits. If you are weak, keep a low profile and quietly accumulate strength.",
        "~186",
    ),
]

# Demonic Seal palette, truecolor
SEAL = "\033[38;2;74;127;181m"
BRIGHT = "\033[38;2;159;195;232m"
MIST = "\033[38;2;169;200;228m"
INK = "\033[38;2;242;244;246m"
GRAY = "\033[38;2;89;102;116m"
RESET = "\033[0m"


def char_width(ch):
    return 2 if unicodedata.east_asian_width(ch) in ("W", "F") else 1


def text_width(text):
    return sum(char_width(ch) for ch in text)


def wrap(text, width):
    """Wrap by display width; CJK chars count double and may break anywhere."""
    lines, line, line_w = [], "", 0
    for word in text.split(" "):
        # Long CJK runs have no spaces: break them character by character.
        if text_width(word) <= width:
            chunks = [word]
        else:
            # Character chunks, but closing punctuation never starts a line.
            chunks = []
            for ch in word:
                if chunks and ch in "，。！？；：、…—」』）":
                    chunks[-1] += ch
                else:
                    chunks.append(ch)
        for chunk in chunks:
            cw = text_width(chunk)
            sep = 1 if line and not line.endswith(" ") and len(chunks) == 1 else 0
            if line and line_w + sep + cw > width:
                lines.append(line.rstrip())
                line, line_w = chunk, cw
            else:
                line += (" " if sep else "") + chunk
                line_w += sep + cw
    if line:
        lines.append(line.rstrip())
    return lines


def pick_quote(index=None):
    if index is not None:
        return QUOTES[index % len(QUOTES)]
    state = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache"))
    state = state / "greatlovefetch" / "last"
    last = None
    try:
        last = int(state.read_text().strip())
    except (OSError, ValueError):
        pass
    choices = [i for i in range(len(QUOTES)) if i != last]
    chosen = random.choice(choices)
    try:
        state.parent.mkdir(parents=True, exist_ok=True)
        state.write_text(str(chosen))
    except OSError:
        pass
    return QUOTES[chosen]


def render(quote, width, color=True):
    chinese, english, chapter = quote
    inner = width - 4  # border + one space each side

    def paint(text, code):
        return f"{code}{text}{RESET}" if color else text

    def row(text, code=INK):
        pad = inner - text_width(text)
        return paint("│", SEAL) + " " + paint(text, code) + " " * pad + " " + paint("│", SEAL)

    title = "「大爱」 GREAT LOVE FETCH"
    title_pad = width - 5 - text_width(title)
    lines = [
        paint("┌─ " + title + " " + "─" * max(title_pad, 0) + "┐", SEAL),
        row(""),
    ]
    lines += [row(line, BRIGHT) for line in wrap(chinese, inner)]
    lines.append(row(""))
    lines += [row(line, INK) for line in wrap(english, inner)]
    lines.append(row(""))
    attribution = "— 方源 Fang Yuan" + (f" · ch. {chapter}" if chapter else "")
    pad = inner - text_width(attribution)
    lines.append(
        paint("│", SEAL) + " " + " " * pad + paint(attribution, MIST) + " " + paint("│", SEAL)
    )
    lines.append(paint("└" + "─" * (width - 2) + "┘", SEAL))
    return "\n".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(
        prog="greatlovefetch",
        description="A random Fang Yuan quote, Chinese over English.",
    )
    parser.add_argument("index", nargs="?", type=int, help="quote number instead of random")
    parser.add_argument("--list", action="store_true", help="list quote count and first lines")
    parser.add_argument("--width", type=int, help="box width (default: terminal, max 88)")
    parser.add_argument("--no-color", action="store_true", help="disable colors")
    args = parser.parse_args(argv)

    if args.list:
        for i, (chinese, _, chapter) in enumerate(QUOTES):
            print(f"{i:2d}  {chinese[:24]}...  {('ch. ' + chapter) if chapter else ''}")
        return 0

    term = shutil.get_terminal_size((88, 24)).columns
    width = args.width or min(term, 88)
    width = max(40, min(width, term if term >= 40 else 88))
    color = sys.stdout.isatty() and not args.no_color and "NO_COLOR" not in os.environ
    print(render(pick_quote(args.index), width, color))
    return 0


if __name__ == "__main__":
    sys.exit(main())
