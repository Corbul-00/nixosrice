//! greatlovefetch - a random Fang Yuan quote, Chinese over English.
//! Part of the hyprdao rice. No external crates: random, terminal
//! width, and CJK display width are handled by hand.

use std::env;
use std::fs;
use std::io::IsTerminal;
use std::path::PathBuf;
use std::process::ExitCode;
use std::time::{SystemTime, UNIX_EPOCH};

// (chinese, english, chapter)
const QUOTES: &[(&str, &str, &str)] = &[
    ("人类只活百年，如梦幻泡影。人活在这个世界上是为了什么？无非是走上一遭，见证精彩罢了。我虽然不想死，但却不畏惧死亡。我已走在路上，纵死无悔。这世上唯一缺少的，就是后悔药。", "Humans only live for a hundred years, like a dream, an illusion, a bubble. What is the point of living in this world? Nothing more than walking the road once and witnessing its splendor. Although I do not want to die, I do not fear death. I am already on my path; even if I die, I have no regrets. The only thing this world lacks is a medicine for regret.", "~169"),
    ("因为艰苦能磨砺意志，意志坚定之人不会被世俗之事所诱惑。今天我踏草地，以后我将踏山河！从今日起，我将走上至尊之路！扫荡大地，笑傲世间。", "Because hardship tempers the will, and those with a firm will are not lured by worldly affairs. Today I step on grass; later I shall step on mountains and rivers! From today, I walk the path of supremacy! Sweep the earth, and laugh at the world.", "~291"),
    ("我宁可负天下人，也不愿天下人负我！", "I would rather betray the whole world than let the whole world betray me!", "~127"),
    ("只有永恒生命，这个宏伟而遥不可及的目标，才能让人生旅途变得有趣。这就是我赋予此生的意义！追求永恒生命，并非害怕死亡或失败。我平静地接受死亡和失败。", "Only eternal life, this grand and unreachable goal, can make the journey of life interesting. This is the meaning I give this life! To pursue eternal life is not to fear death or failure. I accept death and failure calmly.", "~567"),
    ("人如孤岛，漂浮在命运之海中。人类的相遇如同这些孤岛的碰撞，最终会分离，走向毁灭。这就是人生的真相。", "Humans are like isolated islands, floating in the sea of fate. Human encounters are like the collisions of these lonely islands; in the end they separate, and head toward destruction. This is the truth of life.", "~131"),
    ("做魔头就是要无情残酷，杀人毁灭。天地不容——与世为敌，仍要承担后果。", "To be a demon is to be merciless and cruel, a murderer and destroyer. Heaven and earth will not tolerate it: becoming an enemy of the world, and still bearing the consequences.", "1"),
    ("我喜欢无足鸟，你知道为什么吗？因为它没有腿，只有翅膀，因此它别无选择，只能飞翔。当它落地时，那便意味着它的毁灭。", "I like the footless bird, do you know why? Because it has no legs, only wings, so it has no choice but to fly. When it lands, that means its destruction.", "~227"),
    ("不要低估旁人的智慧，只有蠢材才会认为别人愚蠢。", "Never underestimate the wisdom of those around you. Only a fool thinks other people are stupid.", ""),
    ("人生在世，征服为本。征服敌人，征服自己……", "To live in this world is to conquer: conquer the enemy, conquer oneself...", "~542"),
    ("态度是心的面具。心胸浅薄之人，常会因为咒骂而愤怒，因为夸赞而喜悦。但其实这些都不过是旁人对你的看法罢了。", "Attitude is the mask of the heart. Shallow-hearted people grow angry at curses and joyful at praise. But in truth, those are nothing but other people's opinions of you.", ""),
    ("曾经我呐喊，渐渐失去了声音。曾经我哭泣，渐渐失去了眼泪。曾经我悲伤，渐渐能够承受一切。曾经我振作，渐渐变得对世界漠然。如今，我只剩下一张毫无表情的脸。我的目光坚硬如磐石，只有坚持留存在心中。这就是我这个小人物，方源的——坚持！", "Once I screamed, and gradually lost my voice. Once I cried, and gradually lost my tears. Once I grieved, and gradually became able to bear everything. Once I rallied, and gradually became indifferent to the world. Now all that remains is an expressionless face. My gaze is hard as a monolith; only perseverance remains in my heart. This is the perseverance of me, an insignificant little character: Fang Yuan!", "~1285"),
    ("我挣扎着在凡间生存，我来到这个世界，加入这个世界。我活出了自己的人生，我按照自己的心意去活。即使风浪把我抛上抛下，将我送到死亡的边缘，我也绝不悲伤、哀叹、恐惧或担忧。我会细细品味这些滋味，我会狂笑到最后。我忠于自己的本性。我是一个真人！", "I struggle to survive in the mortal world. I came into this world, and joined this world. I lived my own life, I lived according to my own heart. Even if the waves throw me up and down, sending me to the edge of death, I will never grieve, lament, fear, or worry. I will savor these tastes to the full. I will laugh madly to the very end. I am loyal to my own nature. I am a true man!", ""),
    ("在这个世界上，任何人都可以活，任何人都可以死，但没有人是无辜的。", "In this world, anybody can live, anybody can die, but nobody is innocent.", ""),
    ("凡夫俗子岂识我，非到末路不甘休。", "How could ordinary mortals know me? I will not rest until the very end of the road.", ""),
    ("落魄谷中寒风吹，春秋蝉鸣少年归。", "In the valley of despair, cold winds blow. The Spring Autumn Cicada cries, and the youth returns.", ""),
    ("人是万物之灵，蛊是天地真精。", "Man is the spirit of all living beings; Gu are the true essence of heaven and earth.", "1"),
    ("有人的地方，就有利益；有利益的地方，就有争斗。", "Where there are people, there are benefits. Where there are benefits, there is conflict.", "~172"),
    ("制度都是上位者维护利益的工具。", "Systems are tools that those above use to protect their benefits.", "~172"),
    ("万物平衡，这个世界上没有全方面强盛的蛊，有优点必有缺点。", "All things are balanced. In this world there is no Gu that is strong in every aspect; where there are advantages, there must be flaws.", "~177"),
    ("人年轻的时候，总以为自己能改变世界。但当人长大之后，才会渐渐发现，自己保持本色，而没有被这个世界改变，已经算得上伟大的成功了。", "When people are young, they always think they can change the world. But when they grow up, they gradually discover that keeping their true nature, and not being changed by this world, is already a great success.", "~178"),
    ("春秋蝉若是有效，我来生仍是魔！", "If the Spring Autumn Cicada is effective, in my next life I shall still be a demon!", "1"),
    ("为了永生，恐惧不能阻挡我，我将勇往直前！懒惰不能阻挡我，我将永不懈怠！痛苦不能阻挡我，神魔不能阻挡我，天地也不能阻挡我！", "For the sake of immortality, fear cannot stop me, I will charge forward relentlessly! Laziness cannot stop me, I will never slack for even a moment! Pain cannot stop me, gods and demons cannot stop me, even heaven and earth cannot stop me!", "289"),
    ("若不能永生，九转蛊仙与沟渠中的一堆粪土有何区别？", "If one cannot live forever, what difference is there between a rank nine Gu Immortal and a pile of shit in the gutter?", "464"),
    ("青山落日，秋月春风。回首成败，一切成空。", "The sun sets over the blue mountain; autumn moon, spring wind. Looking back on success and failure, everything is empty.", "1"),
    ("白雪茫茫，我独行天地间。无牵无挂，孤影自在。", "White snow blankets the land as I travel alone through heaven and earth. Without attachments, my solitary shadow moves freely.", "123"),
    ("在这个世界上生存，靠的是拳头，是实力。实力强，那就有资格占据更多的利益。实力弱，那就低调行事，暗暗积蓄力量。", "To survive in this world, you rely on your fists, on strength. If you are strong, you have the right to occupy more benefits. If you are weak, keep a low profile and quietly accumulate strength.", "~186"),
];

// Demonic Seal palette, truecolor
const SEAL: &str = "\x1b[38;2;74;127;181m";
const BRIGHT: &str = "\x1b[38;2;159;195;232m";
const MIST: &str = "\x1b[38;2;169;200;228m";
const INK: &str = "\x1b[38;2;242;244;246m";
const RESET: &str = "\x1b[0m";

fn char_width(ch: char) -> usize {
    let c = ch as u32;
    let wide = matches!(c,
        0x1100..=0x115F | 0x2E80..=0x303E | 0x3041..=0x33FF
        | 0x3400..=0x4DBF | 0x4E00..=0x9FFF | 0xA000..=0xA4CF
        | 0xAC00..=0xD7A3 | 0xF900..=0xFAFF | 0xFE30..=0xFE6F
        | 0xFF00..=0xFF60 | 0xFFE0..=0xFFE6 | 0x20000..=0x2FFFD
        | 0x30000..=0x3FFFD);
    if wide { 2 } else { 1 }
}

fn text_width(text: &str) -> usize {
    text.chars().map(char_width).sum()
}

/// Wrap by display width; CJK chars count double and may break anywhere,
/// but closing punctuation never starts a line.
fn wrap(text: &str, width: usize) -> Vec<String> {
    let mut lines: Vec<String> = Vec::new();
    let mut line = String::new();
    let mut line_w = 0usize;
    for word in text.split(' ') {
        let chunks: Vec<String> = if text_width(word) <= width {
            vec![word.to_string()]
        } else {
            let mut v: Vec<String> = Vec::new();
            for ch in word.chars() {
                if !v.is_empty() && "，。！？；：、…—」』）".contains(ch) {
                    v.last_mut().unwrap().push(ch);
                } else {
                    v.push(ch.to_string());
                }
            }
            v
        };
        let single = chunks.len() == 1;
        for chunk in chunks {
            let cw = text_width(&chunk);
            let sep = if !line.is_empty() && !line.ends_with(' ') && single {
                1
            } else {
                0
            };
            if !line.is_empty() && line_w + sep + cw > width {
                lines.push(line.trim_end().to_string());
                line = chunk;
                line_w = cw;
            } else {
                if sep == 1 {
                    line.push(' ');
                }
                line.push_str(&chunk);
                line_w += sep + cw;
            }
        }
    }
    if !line.is_empty() {
        lines.push(line.trim_end().to_string());
    }
    lines
}

fn state_path() -> PathBuf {
    let cache = env::var_os("XDG_CACHE_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            let home = env::var_os("HOME").map(PathBuf::from).unwrap_or_default();
            home.join(".cache")
        });
    cache.join("greatlovefetch").join("last")
}

fn pick_quote(index: Option<usize>) -> &'static (&'static str, &'static str, &'static str) {
    if let Some(i) = index {
        return &QUOTES[i % QUOTES.len()];
    }
    let last = fs::read_to_string(state_path())
        .ok()
        .and_then(|s| s.trim().parse::<usize>().ok());
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_nanos())
        .unwrap_or(0);
    // xorshift over time + pid: plenty random for a quote picker.
    let mut x = (nanos as u64) ^ ((std::process::id() as u64) << 32) ^ 0x9E3779B97F4A7C15;
    x ^= x << 13;
    x ^= x >> 7;
    x ^= x << 17;
    let choices: Vec<usize> = (0..QUOTES.len())
        .filter(|i| Some(*i) != last)
        .collect();
    let chosen = choices[(x as usize) % choices.len()];
    let path = state_path();
    if let Some(parent) = path.parent() {
        let _ = fs::create_dir_all(parent);
    }
    let _ = fs::write(&path, chosen.to_string());
    &QUOTES[chosen]
}

#[repr(C)]
struct Winsize {
    ws_row: u16,
    ws_col: u16,
    ws_xpixel: u16,
    ws_ypixel: u16,
}

fn terminal_width() -> usize {
    #[cfg(unix)]
    unsafe {
        extern "C" {
            fn ioctl(fd: i32, request: u64, ...) -> i32;
        }
        let mut ws = Winsize {
            ws_row: 0,
            ws_col: 0,
            ws_xpixel: 0,
            ws_ypixel: 0,
        };
        // TIOCGWINSZ on Linux
        if ioctl(1, 0x5413, &mut ws as *mut Winsize) == 0 && ws.ws_col > 0 {
            return ws.ws_col as usize;
        }
    }
    env::var("COLUMNS")
        .ok()
        .and_then(|s| s.parse::<usize>().ok())
        .unwrap_or(88)
}

fn render(quote: &(&str, &str, &str), width: usize, color: bool) -> String {
    let (chinese, english, chapter) = quote;
    let inner = width - 4; // border + one space each side
    let paint = |text: &str, code: &str| -> String {
        if color {
            format!("{code}{text}{RESET}")
        } else {
            text.to_string()
        }
    };
    let row = |text: &str, code: &str| -> String {
        let pad = inner - text_width(text);
        format!(
            "{} {}{}{} {}",
            paint("│", SEAL),
            paint(text, code),
            " ".repeat(pad),
            paint("│", SEAL)
        )
    };
    let title = "「大爱」 GREAT LOVE FETCH";
    let title_pad = width - 5 - text_width(title);
    let mut lines: Vec<String> = vec![
        paint(
            &format!("┌─ {title} {}┐", "─".repeat(title_pad)),
            SEAL,
        ),
        row("", INK),
    ];
    for line in wrap(chinese, inner) {
        lines.push(row(&line, BRIGHT));
    }
    lines.push(row("", INK));
    for line in wrap(english, inner) {
        lines.push(row(&line, INK));
    }
    lines.push(row("", INK));
    let attribution = if chapter.is_empty() {
        "— 方源 Fang Yuan".to_string()
    } else {
        format!("— 方源 Fang Yuan · ch. {chapter}")
    };
    let pad = inner - text_width(&attribution);
    lines.push(format!(
        "{} {}{} {}",
        paint("│", SEAL),
        " ".repeat(pad),
        paint(&attribution, MIST),
        paint("│", SEAL)
    ));
    lines.push(paint(&format!("└{}┘", "─".repeat(width - 2)), SEAL));
    lines.join("\n")
}

fn print_help() {
    println!("greatlovefetch - a random Fang Yuan quote, Chinese over English");
    println!();
    println!("USAGE:");
    println!("    greatlovefetch [INDEX] [--width N] [--no-color]");
    println!("    greatlovefetch --list");
    println!();
    println!("ARGS:");
    println!("    INDEX        quote number instead of random");
    println!("    --list       list all {} quotes", QUOTES.len());
    println!("    --width N    box width (default: terminal, max 88)");
    println!("    --no-color   disable colors");
}

fn main() -> ExitCode {
    let mut index: Option<usize> = None;
    let mut list = false;
    let mut width_arg: Option<usize> = None;
    let mut no_color = false;
    let mut args = env::args().skip(1);
    while let Some(arg) = args.next() {
        match arg.as_str() {
            "--list" => list = true,
            "--no-color" => no_color = true,
            "--help" | "-h" => {
                print_help();
                return ExitCode::SUCCESS;
            }
            "--width" => {
                width_arg = args.next().and_then(|s| s.parse::<usize>().ok());
                if width_arg.is_none() {
                    eprintln!("greatlovefetch: --width needs a number");
                    return ExitCode::FAILURE;
                }
            }
            other => match other.parse::<usize>() {
                Ok(i) => index = Some(i),
                Err(_) => {
                    eprintln!("greatlovefetch: unknown argument {other}");
                    print_help();
                    return ExitCode::FAILURE;
                }
            },
        }
    }
    if list {
        for (i, (chinese, _, chapter)) in QUOTES.iter().enumerate() {
            let head: String = chinese.chars().take(24).collect();
            let ch = if chapter.is_empty() {
                String::new()
            } else {
                format!("ch. {chapter}")
            };
            println!("{i:2}  {head}...  {ch}");
        }
        return ExitCode::SUCCESS;
    }
    let term = terminal_width();
    let mut width = width_arg.unwrap_or_else(|| term.min(88));
    if term >= 40 {
        width = width.min(term);
    }
    width = width.max(40);
    let color = std::io::stdout().is_terminal()
        && !no_color
        && env::var_os("NO_COLOR").is_none();
    println!("{}", render(pick_quote(index), width, color));
    ExitCode::SUCCESS
}
