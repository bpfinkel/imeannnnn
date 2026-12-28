// Duplicate detection for nominations (Dec 28, 2026).
// Pure functions shared by the client (instant "did you mean" check) and the
// server (authoritative check in /api/public), so API submissions can't
// create duplicates either.
//
// A match is "strong" (>= 0.9) when titles are the same film: exact after
// normalization, a subtitle variant (Anchorman vs Anchorman: The Legend of
// Ron Burgundy), or a small typo (Million dollar babie). "Uncertain"
// (0.78-0.9) asks the submitter. Sequels are never duplicates: if the only
// token difference is a sequel marker (Part II, 2, Chapter 4...), the score
// is capped so Godfather never matches Godfather: Part II.

const ARTICLES = new Set(['the', 'a', 'an']);
const SEQUEL_TOKENS = new Set([
  'part', 'chapter', 'volume', 'vol', 'episode', 'sequel',
  'ii', 'iii', 'iv', 'v', 'vi', 'vii', 'viii', 'ix', 'x',
  '2', '3', '4', '5', '6', '7', '8', '9', '10',
  'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten',
]);

export function normalizeTitle(title) {
  const ascii = String(title ?? '')
    .normalize('NFKD').replace(/[̀-ͯ]/g, '')
    .toLowerCase()
    .replace(/&/g, ' and ')
    .replace(/\(\s*(19|20)\d{2}\s*\)\s*$/, '') // trailing "(1972)"
    .replace(/['’]s\b/g, 's')                  // Lampoon's -> lampoons
    .replace(/[^a-z0-9]+/g, ' ')
    .trim();
  const NUMERALS = { 2: 'ii', 3: 'iii', 4: 'iv', 5: 'v', 6: 'vi', 7: 'vii', 8: 'viii', 9: 'ix', 10: 'x',
    two: 'ii', three: 'iii', four: 'iv', five: 'v', six: 'vi', seven: 'vii', eight: 'viii', nine: 'ix', ten: 'x' };
  return ascii.split(' ').filter((w) => w && !ARTICLES.has(w)).map((w) => NUMERALS[w] || w).join(' ');
}

const tokens = (norm) => (norm ? norm.split(' ') : []);

function levenshtein(a, b) {
  const m = a.length, n = b.length;
  if (!m || !n) return Math.max(m, n);
  let prev = Array.from({ length: n + 1 }, (_, j) => j);
  for (let i = 1; i <= m; i++) {
    const cur = [i];
    for (let j = 1; j <= n; j++) {
      cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
    }
    prev = cur;
  }
  return prev[n];
}

// 0..1 similarity between two raw titles.
export function titleSimilarity(a, b) {
  const na = normalizeTitle(a), nb = normalizeTitle(b);
  if (!na || !nb) return 0;
  if (na === nb) return 1;
  const ta = tokens(na), tb = tokens(nb);
  const setA = new Set(ta), setB = new Set(tb);
  const onlyA = ta.filter((t) => !setB.has(t));
  const onlyB = tb.filter((t) => !setA.has(t));
  const diff = [...onlyA, ...onlyB];
  // Sequel guard: differing only by sequel markers = different films.
  if (diff.length && diff.every((t) => SEQUEL_TOKENS.has(t))) return 0.5;
  // Subtitle variant: one title is a token-prefix of the other and the extra
  // tokens aren't a sequel marker (Anchorman / Anchorman: The Legend...).
  const [short, long] = ta.length <= tb.length ? [ta, tb] : [tb, ta];
  const isPrefix = short.every((t, i) => long[i] === t);
  if (isPrefix && short.length >= 1 && long.length - short.length >= 2
      && !SEQUEL_TOKENS.has(long[short.length])) return 0.95;
  // Single distinctive word contained in a longer title ("shawshank"):
  // close enough to ask, not to auto-merge.
  if ((ta.length === 1 && setB.has(ta[0]) && ta[0].length >= 5)
      || (tb.length === 1 && setA.has(tb[0]) && tb[0].length >= 5)) return 0.85;
  const lev = 1 - levenshtein(na, nb) / Math.max(na.length, nb.length);
  const inter = ta.filter((t) => setB.has(t)).length;
  const dice = (2 * inter) / (ta.length + tb.length);
  return Math.max(lev, dice);
}

// Find candidate matches for a submitted title against checklist + queue.
// Returns [{ kind: 'queue'|'checklist', id, title, year, seen, score, strength }]
// sorted best-first. Year, when both sides have one, breaks same-title ties
// (Ghostbusters 1984 vs 2016) and downgrades far-apart years to uncertain.
export function findMatches(title, year, checklist = [], queue = []) {
  const out = [];
  const consider = (kind, item) => {
    let score = titleSimilarity(title, item.title);
    if (score < 0.78) return;
    if (year && item.year && Math.abs(year - item.year) > 2 && score >= 0.9) {
      score = 0.85; // same name, different era: remake or different film?
    }
    out.push({
      kind, id: item.id, title: item.title, year: item.year ?? null,
      seen: Boolean(item.seen), checklistItemId: item.checklist_item_id ?? null,
      score: Math.round(score * 100) / 100,
      strength: score >= 0.9 ? 'strong' : 'uncertain',
    });
  };
  queue.forEach((m) => consider('queue', m));
  checklist.forEach((i) => consider('checklist', i));
  // Prefer queue entries, then exact year, then score.
  out.sort((x, y) =>
    y.score - x.score
    || (x.kind === y.kind ? 0 : x.kind === 'queue' ? -1 : 1)
    || Math.abs((year ?? x.year ?? 0) - (x.year ?? 0)) - Math.abs((year ?? y.year ?? 0) - (y.year ?? 0)));
  // An exact match makes weaker lookalikes noise (Star Wars vs Clone Wars).
  const exact = out.some((m) => m.score === 1);
  return (exact ? out.filter((m) => m.score >= 0.97 || (m.seen && m.score >= 0.9)) : out).slice(0, 5);
}
