// Leitura diária. Os livros vêm do app (lista enviada no chat) e ficam em ctx.state.lib.
const BOOK = "Livro atual", GOAL = 20, STEP = 10;
const P = (light, dark) => ({ light, dark });

// datas e sequência (funções testadas, como estão)
const DAY = 86400000;
const dayAt = (year, month, day) => Date.UTC(year, month - 1, day) / DAY;
const FORMATS = new Map(), formatOf = (locale, options) => { const key = locale + JSON.stringify(options); if (!FORMATS.has(key)) FORMATS.set(key, new Intl.DateTimeFormat(locale, options)); return FORMATS.get(key); };
const dayOf = (when, zone) => {
  if (typeof when === "number" && Math.abs(when) < 1e7) return when;
  const date = new Date(when ?? NaN), p = {};
  if (isNaN(date)) return NaN;
  for (const { type, value } of formatOf("en-US", { timeZone: zone, year: "numeric", month: "numeric", day: "numeric" }).formatToParts(date)) p[type] = +value;
  return dayAt(p.year, p.month, p.day);
};
const partsOf = day => { const d = new Date(day * DAY); return { weekday: d.getUTCDay() }; };
const daysFrom = (first, n) => Array.from({ length: n }, (_, i) => first + i);
const weekOf = (day, firstWeekday = 0) => daysFrom(day - (partsOf(day).weekday - firstWeekday + 7) % 7, 7);
const sayDay = (day, locale, options) => formatOf(locale, { ...options, timeZone: "UTC" }).format(new Date(day * DAY));
const streak = (markOf, today) => { if (markOf(today) === false) return 0; let n = 0; for (let day = markOf(today) ? today : today - 1; markOf(day) && n < 3660; day--) n++; return n; };
const bestStreak = (markOf, first, today) => { let best = 0, run = 0; for (let day = first; day <= today; day++) { run = markOf(day) ? run + 1 : 0; best = Math.max(best, run); } return best; };
const count = (n, one, many) => n + " " + (n === 1 ? one : many);
const hourOf = ctx => Number(formatOf("en-US", { timeZone: ctx.timeZone, hour: "numeric", hourCycle: "h23" }).format(new Date(ctx.now)));

// sistema visual (cartão calmo)
const FULL = { maxWidth: "infinity", maxHeight: "infinity" };
const system = ({ ground, well, ink, gray, accent, muted }) => {
  const t = (s, font, weight, o = {}) => Text(String(s), { font, weight, color: ink, lineLimit: 1, ...o }), pill = (label, color, { font = 15, ...o }) => HStack({ spacing: 6, clip: "capsule", ...o }, t(label, font, "semibold", { color, maxWidth: "infinity", textAlign: "center" }));
  return { ink, gray, accent, t, second: (s, font = 15, o = {}) => t(s, font, "regular", { color: gray, ...o }),
    main: (label, action, args, o = {}) => Button({ action, args }, pill(label, ground, { height: 40, padding: { horizontal: 12 }, background: ink, ...o })),
    quiet: (label, action, args, o = {}) => Button({ action, args }, pill(label, ink, { height: 32, padding: { horizontal: 10 }, border: { color: { color: ink, opacity: 0.5 }, width: 1 }, font: 13, ...o })),
    hero: (label, value, font = 34, o = {}) => VStack({ align: "leading", spacing: 2 }, t(label, 15, "regular", { color: gray }), t(value, font, "bold", { contentTransition: "numericText", accentable: true, ...o })),
    pair: (title, line, o = {}) => VStack({ align: "leading", spacing: 6, maxWidth: "infinity", frameAlign: "leading" }, t(title, 15, "semibold", o), t(line, 15, "regular", { color: gray, ...o })),
    root: { containerBackground: { linear: [ground, ground] }, tint: accent, color: ink, lineGap: 3, padding: 4, design: "rounded", ...FULL } };
};
const INK = "#FFFFFF", CREAM = "#FFE3C4", FAINT = { color: INK, opacity: 0.25 };
const S = system({ ground: P("#B84A2A", "#4A1F12"), ink: INK, gray: "#FFFFFFD9", accent: CREAM });
const { t, second, hero, pair } = S, LEFT = { maxWidth: "infinity", frameAlign: "leading" };

// livros: lib = [{id, t: título, tp: total de págs, cur: pág. atual, fin: dia em que terminou (0 = lendo), r: nota}]
const lib = ctx => ctx.state.lib ?? [{ id: "b0", t: BOOK, tp: 0, cur: ctx.state.cur ?? 0, fin: 0, r: 0 }, ...ctx.state.books.map((b, i) => ({ id: "o" + i, t: b.t, tp: b.p, cur: b.p, fin: b.d, r: 0 }))];
const own = ctx => (ctx.state.lib = lib(ctx));
const open = ctx => lib(ctx).filter(b => !b.fin), done = ctx => lib(ctx).filter(b => b.fin);
const act = ctx => open(ctx).find(b => b.id === ctx.state.act) ?? open(ctx)[0] ?? null;
// estado
const key = ctx => dayOf(ctx.now, ctx.timeZone);
const mins = ctx => ctx.state.log[key(ctx)]?.m ?? 0;
const marked = ctx => d => (ctx.state.log[d] ? true : undefined);
const days = ctx => streak(marked(ctx), key(ctx));
const totals = ctx => { const s = ctx.state, o = { m: s.old.m, p: s.old.p, n: s.old.n, b: done(ctx).length }; for (const e of Object.values(s.log)) { o.m += e.m; o.p += e.p; o.n++; } return o; };
const best = ctx => { const ks = Object.keys(ctx.state.log).map(Number); return ks.length ? bestStreak(marked(ctx), Math.min(...ks), key(ctx)) : 0; };
function heroText(ctx) {
  const m = mins(ctx), s = days(ctx);
  if (m >= GOAL) return ["Meta batida", m + " min"];
  if (m) return ["Faltam " + (GOAL - m) + " min", m + " min"];
  return [s && hourOf(ctx) >= 18 ? "Em risco" : "Meta: " + GOAL + " min", GOAL + " min"];
}
const bookLine = ctx => { const b = act(ctx); return !b ? "Adicione no app" : b.cur ? "pág. " + b.cur + (b.tp ? " de " + b.tp : "") : "Sem páginas"; };
const streakChip = ctx => HStack({ spacing: 4 }, Icon("fire", { font: 17, style: "fill", color: CREAM, label: "Sequência" }), t(days(ctx) || "0", 17, "semibold"));
const undo = ctx => Button({ action: "undo", hidden: !ctx.state.last }, Icon("arrow-bend-up-left", { label: "Desfazer", font: 17, weight: "semibold", color: S.ink, width: 32, height: 32, border: { color: { color: S.ink, opacity: 0.3 }, width: 1 }, clip: "circle" }));
const controls = ctx => HStack({ spacing: 8, align: "center", margin: { horizontal: -4, bottom: -4 } },
  S.main("+" + STEP + " min", "addMin", null, { maxWidth: "infinity" }), S.quiet("+" + STEP + " págs", "addPages"), undo(ctx));
const heatmap = (ctx, weeks) => {
  const today = key(ctx), first = weekOf(today)[0] - (weeks - 1) * 7;
  const data = daysFrom(first, weeks * 7).map(d => { const e = d <= today ? ctx.state.log[d] : null; return e ? Math.max(0.35, Math.min(1, e.m / GOAL)) : 0; });
  return Dots({ data, rows: 7, gap: 0.3, color: CREAM, today: today - first, maxWidth: "infinity", label: "Dias de leitura" });
};
const ring = (ctx, d) => { const m = mins(ctx), p = Math.min(1, m / GOAL), w = d >= 100 ? 12 : 9, big = d >= 100;
  return ZStack({ width: d, height: d, label: m + " de " + GOAL + " minutos hoje" },
    Circle({ stroke: FAINT, lineWidth: w, width: d, height: d, padding: w / 2 }),
    m ? Circle({ stroke: CREAM, lineWidth: w, trim: [0, p], rotation: -90, lineCap: "round", width: d, height: d, padding: w / 2, accentable: true }) : null,
    VStack({ spacing: 0 }, t(m || GOAL, big ? 34 : 28, "bold", { contentTransition: "numericText", accentable: true }), big ? second("min", 15) : null));
};
const COLORS = ["#FFE3C4", "#F6C177", "#CFE3C3", "#F4B8A6", "#E8D5B7", "#F9D6A0", "#D9E6D2"];
const shelf = (ctx, h, w) => { const today = key(ctx), ds = daysFrom(today - 6, 7), row = f => HStack({ spacing: 0, align: "bottom" }, ds.map((d, i) => [i ? Spacer({ minLength: 0 }) : null, f(d)]));
  return VStack({ spacing: 4, ...LEFT },
    row(d => { const m = ctx.state.log[d]?.m ?? 0, hh = m ? Math.max(h * 0.4, h * Math.min(1, m / (GOAL * 1.5))) : 8, on = d === today;
      return ZStack({ align: "bottom", width: w, height: h, label: sayDay(d, ctx.locale, { weekday: "long" }) + ", " + m + " min" },
        RoundedRectangle({ radius: 4, fill: m ? COLORS[d % 7] : FAINT, width: w, height: hh, border: on ? { color: INK, width: 2 } : null }),
        m ? Rectangle({ fill: { color: "#B84A2A", opacity: 0.4 }, width: w, height: 3, offset: { y: -(hh - 8) } }) : null); }),
    Rectangle({ fill: INK, height: 3, maxWidth: "infinity" }),
    row(d => t(sayDay(d, ctx.locale, { weekday: "narrow" }).toUpperCase(), 13, d === today ? "bold" : "regular", { width: w, frameAlign: "leading", color: d === today ? INK : S.gray })));
};
const nextBtn = ctx => open(ctx).length > 1 ? Button({ action: "next" }, Icon("arrows-clockwise", { label: "Trocar de livro", font: 17, color: S.ink, width: 32, height: 32, border: { color: { color: S.ink, opacity: 0.3 }, width: 1 }, clip: "circle" })) : null;
const stars = ctx => HStack({ spacing: 2 }, [1, 2, 3, 4, 5].map(n => Button({ action: "rate", args: { n } }, Icon("star", { label: n + (n === 1 ? " estrela" : " estrelas"), font: 20, style: "fill", color: CREAM, width: 32, height: 32 }))));
const side = ctx => { const rb = ctx.state.rate && lib(ctx).find(b => b.id === ctx.state.rate), chip = HStack({ spacing: 8 }, streakChip(ctx), Spacer(), second(heroText(ctx)[0], 13, { minScale: 0.8 }));
  return rb ? VStack({ align: "leading", spacing: 12, ...LEFT }, chip, pair(rb.t, "Qual a sua nota?", { minScale: 0.87 }), stars(ctx))
    : VStack({ align: "leading", spacing: 12, ...LEFT }, chip, pair(act(ctx)?.t ?? "Sem livro", bookLine(ctx), { minScale: 0.87 }), HStack({ spacing: 8 }, S.quiet("Terminei", "finish", null, { width: 104, hidden: !act(ctx) }), nextBtn(ctx))); };
const stats = ctx => { const o = totals(ctx), h = o.m >= 60 ? Math.round(o.m / 6) / 10 + " h" : o.m + " min";
  return HStack({ spacing: 8 }, [[o.b, o.b === 1 ? "livro" : "livros"], [o.p, "páginas"], [h, "lendo"], [best(ctx), "maior seq."]].map(([v, l]) => VStack({ align: "leading", spacing: 8, maxWidth: "infinity", frameAlign: "leading" }, t(v, 15, "bold", { minScale: 0.7 }), second(l, 13, { minScale: 0.8 })))); };
const finShelf = (ctx, h, n) => { const ds = done(ctx).slice(-n);
  return ds.length ? VStack({ spacing: 4, ...LEFT }, HStack({ spacing: 6, align: "bottom", height: h }, ds.map((b, i) => ZStack({ align: "bottom", width: 24, height: h, label: b.t + ", " + b.r + " estrelas" }, RoundedRectangle({ radius: 4, fill: COLORS[i % 7], width: 24, height: Math.min(h, 24 + (b.tp || 200) / 14) }),
      Rectangle({ fill: { color: "#B84A2A", opacity: 0.4 }, width: 24, height: 3, offset: { y: -(Math.min(h, 24 + (b.tp || 200) / 14) - 8) } }))), Spacer()), Rectangle({ fill: INK, height: 3, maxWidth: "infinity" }))
    : second("Nenhum livro terminado ainda", 15, { minScale: 0.8 }); };
const head = s => t(s, 17, "semibold", { ...LEFT, padding: { bottom: 6 } });
widget = {
  layout: 2,
  initialState: { log: {}, books: [], cur: 0, last: null, old: { m: 0, p: 0, n: 0 }, lib: null, act: null, rate: null }, refreshMinutes: 720,
  async load(ctx) {
    const d = storage.get("data", null), L = own(ctx);
    for (const fb of d?.books ?? []) { const b = L.find(x => x.id === fb.id); if (b) { b.t = fb.title; if (fb.total != null) b.tp = fb.total; } else L.push({ id: fb.id, t: fb.title, tp: fb.total || 0, cur: fb.page || 0, fin: 0, r: 0 }); }
    if (d?.books?.length) { const p = L.findIndex(b => b.id === "b0" && !b.cur && !b.fin); if (p >= 0) L.splice(p, 1); }
    while (L.length > 60) L.splice(L.findIndex(b => b.fin), 1);
  },
  timeline(ctx) { const d = new Date(ctx.now); return [0, 12, 18, 21].flatMap(h => [0, 1].map(i => new Date(d.getFullYear(), d.getMonth(), d.getDate() + i, h).getTime() + 1000)).filter(at => at > ctx.now && at < ctx.now + 30 * 3600000).map(at => ({ at, state: {} })); },
  actions: {
    addMin(ctx, a) { add(ctx, a?.by ?? STEP, 0); },
    addPages(ctx, a) { add(ctx, 0, a?.by ?? STEP); },
    next(ctx) { const o = open(ctx), i = o.findIndex(b => b.id === act(ctx)?.id); if (o.length) ctx.state.act = o[(i + 1) % o.length].id; },
    rate(ctx, a) { const b = own(ctx).find(x => x.id === ctx.state.rate); if (b) b.r = a?.n ?? 0; ctx.state.rate = null; ctx.state.last = null; },
    undo(ctx) {
      const l = ctx.state.last, L = own(ctx); if (!l) return;
      if (l.fin) { const b = L.find(x => x.id === l.fin); if (b) { b.fin = 0; b.r = 0; b.cur = l.cur; } ctx.state.rate = null; ctx.state.act = l.fin; }
      else { const e = ctx.state.log[l.k], b = L.find(x => x.id === l.id); if (e) { e.m = Math.max(0, e.m - l.m); e.p = Math.max(0, e.p - l.p); if (e.by?.[l.id]) { e.by[l.id].m -= l.m; e.by[l.id].p -= l.p; } if (!e.m && !e.p) delete ctx.state.log[l.k]; } if (b) b.cur = Math.max(0, b.cur - l.p); }
      ctx.state.last = null;
    },
    finish(ctx) { const b = act(ctx), L = own(ctx); if (!b) return; ctx.state.last = { fin: b.id, cur: b.cur }; b.fin = key(ctx); if (b.tp) b.cur = b.tp; ctx.state.rate = b.id; ctx.state.act = open(ctx)[0]?.id ?? null; },
  },
  lockScreen: {
    circular: ctx => Gauge({ value: Math.min(mins(ctx), GOAL), max: GOAL, valueLabel: String(mins(ctx)), label: "min", style: "circularCapacity" }),
    rectangular: ctx => VStack({ align: "leading", spacing: 0, ...LEFT }, HStack({ spacing: 4 }, Icon("book-open", { font: 14, style: "fill" }), Text("Leitura", { font: 15, weight: "semibold", lineLimit: 1 })), Text(mins(ctx) + " de " + GOAL + " min", { font: 15, lineLimit: 1 }), Progress({ value: Math.min(mins(ctx), GOAL), total: GOAL })),
    inline: ctx => Text("Leitura " + mins(ctx) + "/" + GOAL + " min", { lineLimit: 1 }),
  },
  control: ctx => ({ title: "Ler +" + STEP + " min", value: mins(ctx) + " de " + GOAL + " min", icon: "book-open", action: "addMin" }),
  extraWide: ctx => widget.render(ctx),
  leftOut: { small: ["addPages", "finish", "next", "rate"], medium: ["finish", "rate"] },
  render(ctx) {
    const f = ctx.family, gap = Spacer({ minLength: 12 }), o = totals(ctx);
    let body;
    if (f === "small") body = [HStack({ spacing: 8 }, ring(ctx, 72), VStack({ spacing: 6, maxWidth: "infinity" }, Icon("fire", { font: 17, style: "fill", color: CREAM, label: "Sequência" }), t(days(ctx), 20, "bold"), second("dias", 15))), Spacer({ minLength: 8 }),
      HStack({ spacing: 8, margin: { horizontal: -4, bottom: -4 } }, S.main("+" + STEP + " min", "addMin", null, { maxWidth: "infinity", height: 36 }), undo(ctx))];
    else if (f === "medium") body = [HStack({ align: "top", spacing: 12 }, ring(ctx, 72), VStack({ align: "leading", spacing: 4, ...LEFT }, HStack({ spacing: 8 }, t(act(ctx)?.t ?? "Sem livro", 15, "semibold", { ...LEFT, minScale: 0.7 }), streakChip(ctx), nextBtn(ctx)), shelf(ctx, 24, 20))), Spacer({ minLength: 8 }), controls(ctx)];
    else if (f === "large") body = [HStack({ spacing: 16, align: "center" }, ring(ctx, 104), side(ctx)), gap, shelf(ctx, 64, 30), Spacer({ minLength: 8 }), second(count(o.n, "dia", "dias") + " · " + o.p + " págs lidas", 13, { minScale: 0.8 }), Spacer({ minLength: 8 }), controls(ctx)];
    else if (f === "extraLarge") body = [HStack({ spacing: 16, align: "center" }, ring(ctx, 104), side(ctx)), gap, shelf(ctx, 52, 30), gap, heatmap(ctx, 22), gap, stats(ctx), gap, head("Estante"), finShelf(ctx, 44, 10), Spacer({ minLength: 8 }), controls(ctx)];
    else body = [HStack({ spacing: 32, align: "top", ...FULL },
      VStack({ align: "leading", spacing: 0, width: 335, ...FULL }, HStack({ spacing: 16, align: "center" }, ring(ctx, 104), side(ctx)), gap, shelf(ctx, 64, 30), Spacer({ minLength: 8 }), controls(ctx)),
      VStack({ align: "leading", spacing: 0, width: 335, ...FULL }, heatmap(ctx, 24), gap, stats(ctx), gap, head("Estante"), finShelf(ctx, 64, 12)))];
    return VStack({ align: "leading", spacing: 0, ...S.root }, body);
  },
};
function add(ctx, m, p) {
  const k = key(ctx), e = ctx.state.log[k] ?? { m: 0, p: 0 }, b = act(ctx); own(ctx);
  e.m = Math.min(1440, e.m + m); e.p += p; ctx.state.log[k] = e;
  if (b) { b.cur += p; ctx.state.act = b.id; e.by = e.by ?? {}; const x = e.by[b.id] ?? { m: 0, p: 0 }; x.m += m; x.p += p; e.by[b.id] = x; }
  ctx.state.last = { k, m, p, id: b?.id };
  const ks = Object.keys(ctx.state.log);
  if (ks.length > 400) { const old = ctx.state.old, first = ks.map(Number).sort((a, c) => a - c)[0], d = ctx.state.log[first]; old.m += d.m; old.p += d.p; old.n++; delete ctx.state.log[first]; }
}
