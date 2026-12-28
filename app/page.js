'use client';
import { useEffect, useMemo, useState } from 'react';
import { findMatches, normalizeTitle } from '../lib/match';

const DECADES = [
  ['pre-1980', 'Pre-1980', "The classics before his time, mostly IMDb royalty. The Graduate is in there, and yes, he has seen that one."],
  ['1980s', "The '80s", "Born in 1984, raised on everyone else's references. The Brat Pack decade is the famous blind spot."],
  ['1990s', "The '90s", 'Peak video-store decade: the quotes everyone his age assumes he knows.'],
  ['2000s', 'The 2000s', 'Where Bryan starts showing up fluent, at least in comedy. Office Space, Zoolander, Anchorman: covered.'],
  ['2010s', 'The 2010s', 'Newly added. Unticked here just means not ticked yet, so Bryan has some homework before anyone judges.'],
  ['2020s', 'The 2020s', 'The current decade, still being written. Also freshly added and waiting on his ticks.'],
];
const decadeOf = (y) => (y < 1980 ? 'pre-1980' : `${Math.floor(y / 10) * 10}s`);
const fingerprint = () => {
  let f = localStorage.getItem('imdb-fp');
  if (!f) { f = Math.random().toString(36).slice(2) + Date.now().toString(36); localStorage.setItem('imdb-fp', f); }
  return f;
};

export default function Page() {
  const [data, setData] = useState(null);
  const [filter, setFilter] = useState('all');
  const [search, setSearch] = useState('');
  const [name, setName] = useState('');
  const [form, setForm] = useState({ title: '', year: '', runtime: '', pitch: '', context: 'any', website: '' });
  const [notice, setNotice] = useState('');
  const [openComments, setOpenComments] = useState({});
  const [pendingMatch, setPendingMatch] = useState(null); // did-you-mean choice
  const [seenPrompt, setSeenPrompt] = useState(null);     // already-seen film + note offer
  const [commentText, setCommentText] = useState({});

  const load = () => fetch('/api/data').then((r) => r.json()).then(setData).catch(() => setNotice("Couldn't load the list. Pull to retry in a moment."));
  useEffect(load, []);

  const stats = useMemo(() => {
    if (!data) return null;
    const c = data.checklist, q = data.queue;
    const imdb = c.filter((i) => i.imdb_rank), award = c.filter((i) => i.awards?.length);
    const canon = c.filter((i) => i.sources?.includes('popular-canon'));
    const sports = c.filter((i) => i.sources?.includes('sports'));
    return {
      ticked: c.filter((i) => i.seen).length, total: c.length,
      imdb: imdb.filter((i) => i.seen).length, imdbTotal: imdb.length,
      award: award.filter((i) => i.seen).length, awardTotal: award.length,
      canon: canon.filter((i) => i.seen).length, canonTotal: canon.length,
      sports: sports.filter((i) => i.seen).length, sportsTotal: sports.length,
      unseen: q.filter((m) => m.status !== 'watched').length,
      watched: q.filter((m) => m.status === 'watched').length,
    };
  }, [data]);

  if (!data) return <main style={{ textAlign: 'center', padding: 40, color: 'var(--dim)' }}>Dimming the lights…</main>;
  const featured = data.queue.find((m) => m.featured && m.status !== 'watched')
    || [...data.queue].filter((m) => m.status !== 'watched').sort((a, b) => b.votes.length - a.votes.length)[0];
  const queueTitles = new Set(data.queue.map((m) => m.title.toLowerCase()));
  const queuedChecklistIds = new Set(data.queue.map((m) => m.checklist_item_id).filter(Boolean));
  const inQueue = (i) => queuedChecklistIds.has(i.id)
    || data.queue.some((m) => normalizeTitle(m.title) === normalizeTitle(i.title) && (!m.year || m.year === i.year));
  const sortedQueue = [...data.queue].sort((a, b) => b.votes.length - a.votes.length);

  async function post(url, body) {
    const r = await fetch(url, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(body) });
    if (!r.ok) { const e = await r.json().catch(() => ({})); throw new Error(e.error || 'failed'); }
    return r.json();
  }
  function ensureName() {
    if (name.trim()) return name.trim();
    const entered = prompt('Your name first, so Bryan knows who to blame:');
    if (entered?.trim()) { setName(entered.trim()); return entered.trim(); }
    setNotice('Add your name first, so Bryan knows who to blame.');
    return null;
  }
  async function nominate(title, pitch = form.pitch, opts = {}) {
    const who = ensureName(); if (!who) return;
    if (!title.trim()) return setNotice("Name the movie he hasn't seen.");
    const year = opts.year ?? (form.year ? Number(form.year) : null);
    // Instant duplicate check against the list already on screen; the server
    // runs the same check authoritatively on submit.
    if (!opts.matchChoice && !opts.confirmDifferent) {
      const matches = findMatches(title, year, data.checklist, data.queue);
      const seen = matches.find((m) => m.kind === 'checklist' && m.seen && m.strength === 'strong');
      if (seen) { setSeenPrompt({ title: seen.title, year: seen.year, pitch, who }); return; }
      const strong = matches.find((m) => m.strength === 'strong');
      const uncertain = matches.filter((m) => m.strength === 'uncertain');
      if (!strong && uncertain.length) {
        setPendingMatch({ title, pitch, year, who, candidates: uncertain });
        return;
      }
    }
    try {
      const r = await post('/api/public', { type: 'nominate', name: who, title, pitch, year, website: form.website, fingerprint: fingerprint(), matchChoice: opts.matchChoice, confirmDifferent: opts.confirmDifferent });
      if (r.needsConfirm) { setPendingMatch({ title, pitch, year, who, candidates: r.candidates }); return; }
      if (r.seen) { setSeenPrompt({ title: r.matchedTitle, year: r.matchedYear, pitch, who }); return; }
      setPendingMatch(null); setSeenPrompt(null);
      setForm({ title: '', year: '', runtime: '', pitch: '', context: 'any', website: '' });
      setNotice(r.message || `On the marquee: ${title} is in the queue below.`); load();
    } catch (e) { setNotice(e.message); }
  }
  async function sendNote() {
    if (!seenPrompt) return;
    const body = seenPrompt.pitch?.trim() || `Re: ${seenPrompt.title} — no pitch, just checking.`;
    try {
      await post('/api/public', { type: 'note', name: seenPrompt.who, title: seenPrompt.title, body, website: '' });
      setNotice('Note sent to Bryan.'); setSeenPrompt(null);
      setForm({ title: '', year: '', runtime: '', pitch: '', context: 'any', website: '' });
    } catch (e) { setNotice(e.message); }
  }
  async function admin(body) { try { await post('/api/admin', body); load(); } catch (e) { setNotice(e.message); } }
  async function login() {
    const passcode = prompt('Bryan only: passcode');
    if (!passcode) return;
    try { await post('/api/auth', { passcode }); load(); } catch { setNotice('Nope.'); }
  }

  const match = (i) =>
    (filter === 'all' || (filter === 'ticked' && i.seen) || (filter === 'unticked' && !i.seen)
      || (filter === 'award' && i.awards?.length) || (filter === 'sports' && i.sources?.includes('sports'))
      || (filter === 'queue' && inQueue(i)))
    && i.title.toLowerCase().includes(search.toLowerCase());

  const renderRow = (i) => (
    <div className="row" key={i.id}>
      {data.admin
        ? <input type="checkbox" style={{ width: 20, height: 20, accentColor: 'var(--accent)' }} checked={i.seen} onChange={(e) => admin({ action: 'tick', id: i.id, seen: e.target.checked })} />
        : <span style={{ color: i.seen ? 'var(--amber)' : 'var(--dim)', width: 20, textAlign: 'center' }}>{i.seen ? '✓' : '·'}</span>}
      <span style={{ fontSize: 12, fontWeight: 800, color: 'var(--dim)', width: 40, textAlign: 'right' }}>{i.year}</span>
      <span style={{ flex: 1, fontSize: 14, fontWeight: i.seen ? 400 : 600 }} className={i.seen ? 'seen' : ''}>
        {i.title} {i.imdb_rank && <span style={{ fontSize: 10, fontWeight: 800, textTransform: 'uppercase', color: 'var(--dim)' }}>IMDb #{i.imdb_rank}</span>}
        {i.awards?.map((a) => <span key={a} className="badge award" style={{ marginLeft: 6 }}>★ {a}</span>)}
      </span>
      {inQueue(i)
        ? <span className="badge">In queue</span>
        : !i.seen && <button className="pill" style={{ fontSize: 12, padding: '2px 10px' }} onClick={() => nominate(i.title, '', { year: i.year })}>Nominate</button>}
    </div>
  );

  return (
    <div>
      <header style={{ background: 'var(--marquee)', color: 'var(--marquee-text)', textAlign: 'center', padding: '24px 16px 20px' }}>
        <div className="bulbs" />
        <p className="eyebrow" style={{ color: 'var(--amber)', letterSpacing: '.3em' }}>Now showing · 52 films in 2027 · One a week</p>
        <h1 className="font-display" style={{ fontSize: 72, lineHeight: 1, margin: 0 }}>IMDB</h1>
        <div className="font-display" style={{ fontSize: 30 }}>I Mean, Damnit, Bryan</div>
        <p style={{ maxWidth: 560, margin: '14px auto', fontSize: 'clamp(20px, 5vw, 26px)', fontWeight: 600, lineHeight: 1.35, opacity: .95 }}>Bryan hasn't seen the movies everyone else has. Add one, vote up the worst offenses.</p>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: '12px 24px', justifyContent: 'center' }}>
          {[[stats.unseen, 'Still unseen'], [stats.watched, 'Of 52 watched'], [stats.ticked, `Of ${stats.total} ticked, all decades`], [stats.imdb, `Of ${stats.imdbTotal} IMDb 100 ticked`]].map(([n, l]) => (
            <div key={l}><div className="font-display" style={{ fontSize: 36, color: 'var(--amber)' }}>{n}</div>
            <div style={{ fontSize: 11, textTransform: 'uppercase', letterSpacing: '.1em', opacity: .75 }}>{l}</div></div>
          ))}
        </div>
        <div className="bar" style={{ maxWidth: 448, margin: '14px auto 6px', background: 'rgba(255,255,255,.15)' }}>
          <i style={{ width: `${Math.min(100, stats.watched / 52 * 100)}%` }} /></div>
        <div style={{ fontSize: 12, opacity: .75 }}>{stats.watched} of 52 watched · {52 - stats.watched} to go, one a week</div>
        <div className="bulbs" style={{ marginTop: 16 }} />
      </header>

      <main style={{ maxWidth: 768, margin: '0 auto', padding: '16px 16px 40px' }}>
        <nav style={{ display: 'flex', flexWrap: 'wrap', gap: 8, justifyContent: 'center' }}>
          {[['Add a film', '#add'], ['Seen by decade', '#by-decade'], ["The '80s", '#decade-1980s'], ['The 2020s', '#decade-2020s'], ['Sports', '#sports'], ['The queue', '#queue']].map(([l, h]) => (
            <a key={h} className="pill" href={h} style={{ textDecoration: 'none' }}>{l}</a>))}
          {!data.admin && <button className="pill" onClick={login}>Bryan?</button>}
        </nav>
        {notice && <p style={{ color: 'var(--accent)', fontWeight: 600, fontSize: 14 }}>{notice}</p>}

        {featured && (
          <section className="ticket" style={{ marginTop: 24, borderLeft: '8px solid var(--accent)' }}>
            <div className="eyebrow">Tonight's feature</div>
            <div className="font-display" style={{ fontSize: 48 }}>{featured.title} <span style={{ fontSize: 24, color: 'var(--dim)' }}>({featured.year})</span></div>
            {data.admin && featured.pitch && <p style={{ fontStyle: 'italic' }}>“{featured.pitch}”</p>}
            <p style={{ fontSize: 14, color: 'var(--dim)' }}>{featured.votes.length} {featured.votes.length === 1 ? 'person says' : 'people say'} damnit, Bryan{featured.tier === 'must' ? ' · Must-see in 2027' : ''}</p>
          </section>
        )}

        <details className="ticket" id="add" open style={{ marginTop: 24 }}>
          <summary className="font-display" style={{ fontSize: 30 }}>He hasn't seen <span style={{ color: 'var(--accent)' }}>what?!</span> <span className="chev">▸</span></summary>
          <p style={{ fontSize: 14, color: 'var(--dim)' }}>Anything goes. Cultural-reference value beats prestige; musicals, less so.</p>
          <label style={{ fontSize: 14, fontWeight: 600 }}>Your name
            <input value={name} onChange={(e) => setName(e.target.value)} placeholder="Who is doing the shaming?" /></label>
          <label style={{ fontSize: 14, fontWeight: 600 }}>Movie title
            <input value={form.title} onChange={(e) => setForm({ ...form, title: e.target.value })} placeholder="The one he can't believe he's missed" /></label>
          <p style={{ fontSize: 13, color: 'var(--dim)' }}>Just the title is enough. Add the year or runtime only if you happen to know them.</p>
          <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
            <label style={{ width: 128, fontSize: 14, fontWeight: 600 }}>Year (optional)
              <input value={form.year} onChange={(e) => setForm({ ...form, year: e.target.value })} placeholder="e.g. 1972" inputMode="numeric" /></label>
            <label style={{ width: 128, fontSize: 14, fontWeight: 600 }}>Runtime, min (optional)
              <input value={form.runtime} onChange={(e) => setForm({ ...form, runtime: e.target.value })} placeholder="105" inputMode="numeric" /></label>
          </div>
          <label style={{ fontSize: 14, fontWeight: 600 }}>Why it's a scandal (optional, only Bryan sees this)
            <textarea rows={2} value={form.pitch} onChange={(e) => setForm({ ...form, pitch: e.target.value })} placeholder="You quote it weekly. He nods along. He has no idea." /></label>
          <input value={form.website} onChange={(e) => setForm({ ...form, website: e.target.value })} tabIndex={-1} autoComplete="off" style={{ display: 'none' }} aria-hidden="true" />
          <button className="pill on" style={{ padding: '12px 24px', marginTop: 10 }} onClick={() => nominate(form.title)}>Put it on the marquee</button>
        </details>

        <details className="ticket" id="by-decade" open style={{ marginTop: 32 }}>
          <summary>
            <div className="eyebrow">The scoreboard</div>
            <span className="font-display" style={{ fontSize: 36 }}>Seen, by decade</span> <span className="chev">▸</span>
          </summary>
          <p style={{ fontSize: 14, color: 'var(--dim)' }}>A popular-canon checklist and the IMDb Top 100, merged and sorted by decade so the gaps show up where they live. Every Oscar Best Picture winner and every Golden Globe Best Drama and Best Musical/Comedy winner from 1980 on is in there too, noted on its row. Bryan ticks what he's seen; nominate the blanks. Tap any section title to expand or collapse its list.</p>
          <div style={{ display: 'flex', alignItems: 'baseline', gap: 12, flexWrap: 'wrap' }}>
            <span className="font-display" style={{ fontSize: 60, color: 'var(--amber)' }}>{stats.ticked}</span>
            <span className="font-display" style={{ fontSize: 30, color: 'var(--dim)' }}>/ {stats.total}</span>
            <span style={{ fontSize: 14, fontWeight: 600 }}>ticked overall · {Math.round(stats.ticked / stats.total * 100)}%</span>
          </div>
          <p style={{ fontSize: 14, color: 'var(--dim)' }}>Popular canon: {stats.canon}/{stats.canonTotal} ticked · Award winners 1980–2025: {stats.award}/{stats.awardTotal} ticked · IMDb Top 100: {stats.imdb}/{stats.imdbTotal} ticked · Sports: {stats.sports}/{stats.sportsTotal} ticked</p>
          <div className="bar"><i style={{ width: `${stats.ticked / stats.total * 100}%` }} /></div>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(150px,1fr))', gap: 8, marginTop: 14 }}>
            {DECADES.map(([key, label]) => {
              const items = data.checklist.filter((i) => decadeOf(i.year) === key);
              const t = items.filter((i) => i.seen).length;
              return <a key={key} href={`#decade-${key}`} style={{ textDecoration: 'none', border: '1.5px solid var(--border)', borderRadius: 8, background: 'var(--bg)', padding: '10px 12px' }}>
                <div className="font-display" style={{ fontSize: 24 }}>{label}</div>
                <div style={{ fontSize: 14, fontWeight: 800 }}>{t}/{items.length} <span style={{ color: 'var(--dim)' }}>ticked · {items.length ? Math.round(t / items.length * 100) : 0}%</span></div>
                <div className="bar" style={{ height: 6, marginTop: 6 }}><i style={{ width: `${items.length ? t / items.length * 100 : 0}%` }} /></div></a>;
            })}
          </div>
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginTop: 14, alignItems: 'center' }}>
            {[['all', `All ${stats.total}`], ['unticked', `Not ticked (${stats.total - stats.ticked})`], ['ticked', `Ticked (${stats.ticked})`], ['award', `Award winners (${stats.awardTotal})`], ['sports', `Sports (${stats.sportsTotal})`], ['queue', 'In the queue']].map(([k, l]) => (
              <button key={k} className={`pill ${filter === k ? 'on' : ''}`} onClick={() => setFilter(k)}>{l}</button>))}
            <input style={{ width: 160, marginLeft: 'auto' }} placeholder="Search titles…" value={search} onChange={(e) => setSearch(e.target.value)} />
          </div>
        </details>

        {DECADES.map(([key, label, blurb]) => {
          const items = data.checklist.filter((i) => decadeOf(i.year) === key);
          const shown = items.filter(match);
          const t = items.filter((i) => i.seen).length;
          return (
            <details className="ticket" id={`decade-${key}`} key={key} open={filter !== 'all' || Boolean(search)} style={{ marginTop: 16 }}>
              <summary style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
                <span className="font-display" style={{ fontSize: 36 }}>{label}</span>
                <span><span className="font-display" style={{ fontSize: 30, color: 'var(--amber)' }}>{t}</span>
                <span style={{ color: 'var(--dim)' }}> / {items.length} ticked · {items.length ? Math.round(t / items.length * 100) : 0}%</span> <span className="chev">▸</span></span>
              </summary>
              <div className="bar" style={{ height: 8, margin: '8px 0' }}><i style={{ width: `${items.length ? t / items.length * 100 : 0}%` }} /></div>
              <p style={{ fontSize: 14, color: 'var(--dim)' }}>{blurb}</p>
              {shown.length === 0 && <p style={{ color: 'var(--dim)' }}>Nothing matches that filter.</p>}
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(260px,1fr))', columnGap: 20, maxHeight: '60vh', overflowY: 'auto' }}>
                {shown.map(renderRow)}
              </div>
            </details>
          );
        })}

        {(() => {
          const items = data.checklist.filter((i) => i.sources?.includes('sports'));
          const shown = items.filter(match);
          const t = items.filter((i) => i.seen).length;
          return (
            <details className="ticket" id="sports" open={filter !== 'all' || Boolean(search)} style={{ marginTop: 16 }}>
              <summary style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
                <span className="font-display" style={{ fontSize: 36 }}>Sports</span>
                <span><span className="font-display" style={{ fontSize: 30, color: 'var(--amber)' }}>{t}</span>
                <span style={{ color: 'var(--dim)' }}> / {items.length} ticked · {items.length ? Math.round(t / items.length * 100) : 0}%</span> <span className="chev">▸</span></span>
              </summary>
              <div className="bar" style={{ height: 8, margin: '8px 0' }}><i style={{ width: `${items.length ? t / items.length * 100 : 0}%` }} /></div>
              <p style={{ fontSize: 14, color: 'var(--dim)' }}>{stats.sportsTotal} of the greatest sports movies of all time, drawn from Rotten Tomatoes' 150 Best Sports Movies list and Esquire's 50 Best Sports Movies list. Same films, same ticks as the decade sections above: check one here and it checks there too.</p>
              {shown.length === 0 && <p style={{ color: 'var(--dim)' }}>Nothing matches that filter.</p>}
              <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit,minmax(260px,1fr))', columnGap: 20, maxHeight: '60vh', overflowY: 'auto' }}>
                {shown.map(renderRow)}
              </div>
            </details>
          );
        })()}

        <details id="queue" open style={{ marginTop: 40 }}>
          <summary>
            <div className="eyebrow">Nominated by friends and family</div>
            <span className="font-display" style={{ fontSize: 48 }}>The queue</span>
            <span className="font-display" style={{ fontSize: 30, color: 'var(--dim)' }}> ({data.queue.length})</span> <span className="chev">▸</span>
          </summary>
          <p style={{ fontSize: 14, color: 'var(--dim)' }}>Every film someone has demanded Bryan finally see, ranked by how many people are demanding it. Pitches and notes go to Bryan only.</p>
          <ol style={{ listStyle: 'none', padding: 0, display: 'grid', gap: 8 }}>
            {sortedQueue.map((m, idx) => (
              <li className="ticket" key={m.id} style={{ opacity: m.status === 'watched' ? .8 : 1, padding: '12px 16px' }}>
                <div style={{ display: 'flex', gap: 12 }}>
                  <div className="font-display" style={{ fontSize: 28, color: 'var(--amber)', width: 32, textAlign: 'center' }}>{idx + 1}</div>
                  <div style={{ flex: 1 }}>
                    <div className="font-display" style={{ fontSize: 26 }}>{m.title} {m.year && <span style={{ fontSize: 16, color: 'var(--dim)' }}>({m.year})</span>}
                      {m.status === 'watched' && <span style={{ fontSize: 12, fontWeight: 800, color: 'var(--amber)' }}> Seen ✓</span>}</div>
                    <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap' }}>
                      {m.tier === 'must' && <span className="badge must">Must-see in 2027</span>}
                      {m.tier !== 'must' && m.tier !== 'unranked' && <span className="badge">{m.tier}</span>}
                      <span className="badge">{m.added_by === 'Bryan' ? "Bryan's own confession" : `Nominated by ${m.added_by || 'someone'}`}</span>
                      {m.runtime_min && <span className="badge">⏱ {Math.floor(m.runtime_min / 60)}h {m.runtime_min % 60}m</span>}
                      {m.watch_context === 'plane' && <span className="badge plane">✈ Plane-friendly</span>}
                      {m.watch_context === 'home' && <span className="badge">Save for home</span>}
                    </div>
                    {data.admin && m.pitch && <p style={{ fontStyle: 'italic', fontSize: 15, margin: '6px 0' }}>“{m.pitch}”</p>}
                    {data.admin && (m.bryan_rating || m.bryan_note) && (
                      <p style={{ fontSize: 14, margin: '6px 0' }}>{m.bryan_rating ? `${'★'.repeat(m.bryan_rating)} ` : ''}{m.bryan_note}</p>)}
                    {m.votes.length > 0 && <p style={{ fontSize: 12, color: 'var(--dim)', margin: '6px 0' }}>Demanded by {m.votes.map((v) => v.voter_name).filter(Boolean).join(', ')}</p>}
                    <button className="pill" style={{ fontSize: 13, padding: '4px 12px' }} onClick={() => setOpenComments({ ...openComments, [m.id]: !openComments[m.id] })}>
                      {data.admin ? (m.comments.length ? `Notes (${m.comments.length})` : 'Notes') : 'Add a note for Bryan'}</button>
                    {openComments[m.id] && (
                      <div style={{ borderTop: '1px dashed var(--border)', marginTop: 10, paddingTop: 10 }}>
                        {data.admin && m.comments.length === 0 && <p style={{ fontSize: 14, color: 'var(--dim)' }}>No notes yet.</p>}
                        {data.admin && m.comments.map((c, i) => <p key={i} style={{ fontSize: 14 }}><b>{c.author || 'Anonymous'}</b> {c.body}</p>)}
                        {!data.admin && <p style={{ fontSize: 13, color: 'var(--dim)', marginTop: 0 }}>Only Bryan sees this.</p>}
                        <div style={{ display: 'flex', gap: 8 }}>
                          <input placeholder={data.admin ? 'Add a note…' : 'Where should he start? What will he love?'} value={commentText[m.id] || ''} onChange={(e) => setCommentText({ ...commentText, [m.id]: e.target.value })} />
                          <button className="pill on" onClick={async () => {
                            const who = ensureName(); if (!who) return;
                            await post('/api/public', { type: 'comment', name: who, movieId: m.id, body: commentText[m.id], website: '' }).then(() => setNotice(data.admin ? 'Note posted.' : 'Note sent to Bryan.')).catch((e) => setNotice(e.message));
                            setCommentText({ ...commentText, [m.id]: '' }); load();
                          }}>{data.admin ? 'Post' : 'Send'}</button>
                        </div>
                      </div>
                    )}
                    {data.admin && (
                      <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginTop: 10 }}>
                        <select style={{ width: 150 }} value={m.tier} onChange={(e) => admin({ action: 'tier', id: m.id, tier: e.target.value })}>
                          {['must', 'soon', 'someday', 'unranked'].map((t) => <option key={t}>{t}</option>)}</select>
                        <select style={{ width: 150 }} value={m.watch_context} onChange={(e) => admin({ action: 'context', id: m.id, watchContext: e.target.value })}>
                          {['plane', 'home', 'any'].map((t) => <option key={t}>{t}</option>)}</select>
                        <button className="pill" onClick={() => admin({ action: 'watched', id: m.id, watched: m.status !== 'watched', rating: m.bryan_rating, note: m.bryan_note })}>
                          {m.status === 'watched' ? 'Back to the queue' : 'Mark watched'}</button>
                        <button className="pill" onClick={() => admin({ action: 'featured', id: m.id })}>Feature tonight</button>
                        <button className="pill" onClick={() => confirm(`Remove ${m.title}?`) && admin({ action: 'delete', id: m.id })}>Remove</button>
                      </div>
                    )}
                  </div>
                  <button onClick={async () => {
                    const who = ensureName(); if (!who) return;
                    await post('/api/public', { type: 'vote', name: who, movieId: m.id, fingerprint: fingerprint(), website: '' }).then(() => setNotice(`Damnit, Bryan: vote counted for ${m.title}.`)).catch((e) => setNotice(e.message)); load();
                  }} style={{ alignSelf: 'flex-start', border: '1.5px solid var(--border)', background: 'var(--bg)', borderRadius: 12, padding: '8px 12px', cursor: 'pointer', color: 'var(--text)' }}>
                    <div className="font-display" style={{ fontSize: 24 }}>{m.votes.length}</div>
                    <div style={{ fontSize: 10, textTransform: 'uppercase' }}>Damnit,<br />Bryan</div>
                  </button>
                </div>
              </li>
            ))}
          </ol>
        </details>
        {data.demo && <p style={{ fontSize: 12, color: 'var(--dim)', textAlign: 'center' }}>Preview data from the Space — Supabase not connected yet.</p>}
      </main>
      {(pendingMatch || seenPrompt) && (
        <div role="dialog" style={{ position: 'fixed', left: 16, right: 16, bottom: notice ? 96 : 16, zIndex: 51, maxWidth: 560, margin: '0 auto', background: 'var(--ticket)', color: 'var(--text)', border: '2px solid var(--amber)', borderRadius: 12, padding: '16px 18px', boxShadow: '0 8px 30px rgba(0,0,0,.35)' }}>
          {pendingMatch && (<>
            <p style={{ margin: '0 0 10px', fontWeight: 700 }}>Did you mean one of these? They're already on the list.</p>
            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
              {pendingMatch.candidates.map((c) => (
                <button key={`${c.kind}-${c.id}`} className="pill on"
                  onClick={() => nominate(pendingMatch.title, pendingMatch.pitch, { year: pendingMatch.year, matchChoice: { kind: c.kind, id: c.id } })}>
                  {c.title}{c.year ? ` (${c.year})` : ''}{c.seen ? ' — Bryan has seen it' : c.kind === 'queue' ? ' — in the queue' : ''}
                </button>))}
              <button className="pill" onClick={() => nominate(pendingMatch.title, pendingMatch.pitch, { year: pendingMatch.year, confirmDifferent: true })}>
                No, it's different
              </button>
              <button className="pill" onClick={() => setPendingMatch(null)}>Cancel</button>
            </div>
          </>)}
          {seenPrompt && (<>
            <p style={{ margin: '0 0 10px', fontWeight: 700 }}>Bryan's already seen {seenPrompt.title}{seenPrompt.year ? ` (${seenPrompt.year})` : ''}.</p>
            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
              <button className="pill on" onClick={sendNote}>Send Bryan a note instead</button>
              <button className="pill" onClick={() => setSeenPrompt(null)}>Never mind</button>
            </div>
          </>)}
        </div>
      )}
      {notice && (
        <div role="status" onClick={() => setNotice('')} style={{ position: 'fixed', left: 16, right: 16, bottom: 16, zIndex: 50, maxWidth: 560, margin: '0 auto', background: 'var(--marquee)', color: 'var(--marquee-text)', border: '2px solid var(--amber)', borderRadius: 12, padding: '14px 18px', fontWeight: 700, textAlign: 'center', boxShadow: '0 8px 30px rgba(0,0,0,.35)', cursor: 'pointer' }}>
          {notice}
        </div>
      )}
    </div>
  );
}
