// Acomoda las fotos de pantallas.lua como lo haría Roblox, revisa que todo quepa y guarda una imagen de cada una.
const fs = require('fs'), path = require('path'), { chromium } = require('playwright')
const dir = process.argv[2], fotos = JSON.parse(fs.readFileSync(path.join(dir, 'fotos.json'), 'utf8'))
const datos = p => 'data:image/' + (p.endsWith('jpg') ? 'jpeg' : 'png') + ';base64,' + fs.readFileSync(p).toString('base64')
const retratos = {}, R = process.env.RETRATOS
if (R) for (const f of fs.readdirSync(R)) { const m = /^r_(\w+)\.png$/.exec(f); if (m) retratos[m[1]] = datos(path.join(R, f)) }
const fondo = process.env.FONDO ? `url(${datos(process.env.FONDO)}) center/cover` : 'linear-gradient(#9ecbd8,#d9b26a 45%,#c99a55)'
let css = ''
if (process.env.FUENTES) for (const w of [500, 700, 900]) for (const f of [`montserrat-latin-${w}-normal.woff2`, `montserrat-latin-800-normal.woff2`]) {
  const p = path.join(process.env.FUENTES, f)
  if (fs.existsSync(p)) { css += `@font-face{font-family:G;font-weight:${w};src:url(data:font/woff2;base64,${fs.readFileSync(p).toString('base64')})}`; break }
}
function pintar({ foto, retratos }) {
  const { tam } = foto, mal = [], orden = { valor: 0 }, tocables = []
  const cuerpo = document.body, X0 = (tam.VW - tam.W) / 2, Y0 = tam.barra
  const pone = (estilo, padre = cuerpo) => { const d = document.createElement('div'); Object.assign(d.style, { position: 'absolute', boxSizing: 'border-box' }, estilo); padre.appendChild(d); return d }
  for (const x of [X0 + 4, X0 + 52]) pone({ left: x + 'px', top: '11px', width: '40px', height: '40px', borderRadius: '20px', background: '#12121599' })
  const u = (d, t) => d[0] * t + d[1]
  const caja = (o, p) => { const w = u(o.Size.slice(0, 2), p.w), h = u(o.Size.slice(2), p.h); return { w, h, x: p.x + u(o.Position.slice(0, 2), p.w) - o.AnchorPoint[0] * w, y: p.y + u(o.Position.slice(2), p.h) - o.AnchorPoint[1] * h } }
  const camino = []
  function dibuja(o, r, recorte, sombraDe) {
    if (o.Visible === false) return
    camino.push(o.nombre)
    const quien = () => camino.filter(n => !['Cara', 'Todo', 'Adentro', 'TextLabel'].includes(n)).join(' > ')
    const rec = recorte && { l: Math.max(recorte.l, r.x), t: Math.max(recorte.t, r.y), r: Math.min(recorte.r, r.x + r.w), b: Math.min(recorte.b, r.y + r.h) }
    const clip = b => recorte ? `inset(${Math.max(0, recorte.t - b.y)}px ${Math.max(0, b.x + b.w - recorte.r)}px ${Math.max(0, b.y + b.h - recorte.b)}px ${Math.max(0, recorte.l - b.x)}px)` : ''
    const base = { left: r.x + 'px', top: r.y + 'px', width: Math.max(0, r.w) + 'px', height: Math.max(0, r.h) + 'px', clipPath: clip(r) }
    if (o.BackgroundTransparency < 1) pone({ ...base, background: o.BackgroundColor3 || '#a3a2a5', opacity: 1 - o.BackgroundTransparency })
    if (o.clase === 'ViewportFrame') {
      const d = pone({ ...base })
      if (retratos[o.figura]) { const lado = Math.min(r.w / 1.238, r.h); d.style.background = `url(${retratos[o.figura]}) center/${lado * 1.238}px ${lado}px no-repeat` } else d.style.border = '1px dashed #fff5'
      if (o.ImageColor3 && o.ImageColor3 !== '#FFFFFF') d.style.filter = 'brightness(.45)'
      if (!o.figura) mal.push('sin figura: ' + quien())
    }
    if (o.Text) {
      const d = pone({ ...base, display: 'flex', alignItems: 'center', color: o.TextColor3, opacity: 1 - (o.TextTransparency || 0), fontFamily: 'G,Montserrat,sans-serif', fontWeight: { GothamBlack: 900, GothamBold: 700, GothamMedium: 500 }[o.Font] || 500, lineHeight: 1.2 * (o.LineHeight || 1), overflow: o.TextTruncate === 'AtEnd' ? 'hidden' : 'visible',
        justifyContent: { Left: 'flex-start', Right: 'flex-end' }[o.TextXAlignment] || 'center', textAlign: { Left: 'left', Right: 'right' }[o.TextXAlignment] || 'center', whiteSpace: o.TextWrapped ? 'pre-wrap' : 'pre' })
      const s = document.createElement('span')
      if (o.RichText) s.innerHTML = o.Text.replace(/<font color="(.*?)">/g, '<span style="color:$1">').replace(/<\/font>/g, '</span>'); else s.textContent = o.Text
      if (o.TextTruncate === 'AtEnd') Object.assign(s.style, { overflow: 'hidden', textOverflow: 'ellipsis' })
      d.appendChild(s)
      const tope = (o.hijos.find(h => h.clase === 'UITextSizeConstraint') || {}).MaxTextSize || o.TextSize
      let n = o.TextScaled ? tope : o.TextSize
      const fija = () => { s.style.fontSize = n + 'px'; const b = s.getBoundingClientRect(); return b.width <= r.w + 1 && b.height <= r.h + 2 }
      let cabe = fija()
      while (o.TextScaled && !cabe && n > 5) { n -= 0.5; cabe = fija() }
      if (o.nombre !== 'Sombra') {
        if (!cabe && o.TextTruncate !== 'AtEnd') mal.push(`no cabe el texto "${o.Text}" (${Math.round(s.getBoundingClientRect().width)}x${Math.round(s.getBoundingClientRect().height)} en ${Math.round(r.w)}x${Math.round(r.h)}): ${quien()}`)
        if (n < 8.5) mal.push(`letra de ${n}: "${o.Text}"`)
      }
    }
    if (o.clase === 'TextButton' && !['Atras', 'Lista', 'Cuadro'].includes(o.nombre)) {
      const v = { x: Math.max(r.x, recorte ? recorte.l : -1e9), y: Math.max(r.y, recorte ? recorte.t : -1e9) }
      v.w = Math.min(r.x + r.w, recorte ? recorte.r : 1e9) - v.x; v.h = Math.min(r.y + r.h, recorte ? recorte.b : 1e9) - v.y
      if (v.w > 2 && v.h > 2) tocables.push({ ...v, n: quien(), capa: camino.includes('Lista') ? 2 : camino.includes('TeInvitan') ? 1 : 0 })
      if (r.w < 30 || r.h < 21) mal.push(`botón muy chico (${Math.round(r.w)}x${Math.round(r.h)}): ${quien()}`)
    }
    let dentro = { ...r }, hijos = o.hijos.filter(h => !h.clase.startsWith('UI'))
    const reja = o.hijos.find(h => h.clase === 'UIGridLayout'), lista = o.hijos.find(h => h.clase === 'UIListLayout')
    const corte = o.ClipsDescendants || o.clase === 'ScrollingFrame' ? (rec || { l: r.x, t: r.y, r: r.x + r.w, b: r.y + r.h }) : recorte
    hijos = hijos.map((h, i) => [h, i])
    if (reja) {
      hijos.sort((a, b) => a[0].LayoutOrder - b[0].LayoutOrder)
      const cw = u(reja.CellSize.slice(0, 2), r.w), ch = u(reja.CellSize.slice(2), r.h), sx = reja.CellPadding[1], sy = reja.CellPadding[3], m = reja.FillDirectionMaxCells || 1e9
      const porFila = reja.FillDirection === 'Vertical' ? Math.ceil(hijos.length / m) : Math.min(m, Math.max(1, Math.floor((r.w + sx) / (cw + sx))))
      if (reja.FillDirection !== 'Vertical' && porFila < m && hijos.length >= m) mal.push(`caben ${porFila} columnas y no ${m}: ${quien()}`)
      const ancho = porFila * (cw + sx) - sx, x0 = reja.HorizontalAlignment === 'Right' ? r.w - ancho : 0, alto = Math.ceil(hijos.length / porFila) * (ch + sy) - sy
      if (hijos.length <= 4 && (alto > r.h + 1 || ancho > r.w + 1)) mal.push(`con ${hijos.length} ya se desliza (${ancho}x${alto} en ${Math.round(r.w)}x${Math.round(r.h)}): ${quien()}`)
      hijos.forEach(([h], k) => { h.caja = { x: r.x + x0 + (k % porFila) * (cw + sx), y: r.y + Math.floor(k / porFila) * (ch + sy), w: cw, h: ch } })
    }
    if (lista) { hijos.sort((a, b) => a[0].LayoutOrder - b[0].LayoutOrder); let y = r.y; for (const [h] of hijos) { h.caja = { ...caja(h, r), x: r.x, y }; y += h.caja.h + lista.Padding[1] } }
    if (!reja && !lista) hijos.sort((a, b) => a[0].ZIndex - b[0].ZIndex || a[1] - b[1])
    for (const [h] of hijos) dibuja(h, h.caja || caja(h, dentro), corte)
    camino.pop()
  }
  for (const p of foto.pantallas) if (p.hijos) { const r = { x: X0, y: Y0, w: tam.W, h: tam.H }; for (const h of p.hijos.sort((a, b) => a.ZIndex - b.ZIndex)) dibuja(h, caja(h, r)) }
  const dentroDe = (a, b) => a.n.startsWith(b.n + ' > ') || b.n.startsWith(a.n + ' > ')
  for (const a of tocables) {
    if (a.x < X0 - 1 || a.x + a.w > X0 + tam.W + 1 || a.y < 2 || a.y + a.h > tam.VH - 1) mal.push(`se sale de la pantalla: ${a.n} (${[a.x, a.y, a.w, a.h].map(Math.round)})`)
    if (a.y < Y0 && a.x < X0 + tam.libre && !a.n.includes('Lista')) mal.push(`se encima con los botones de Roblox: ${a.n}`)
    for (const b of tocables) if (a !== b && a.n < b.n && a.capa === b.capa && !dentroDe(a, b) && a.x < b.x + b.w - 1 && b.x < a.x + a.w - 1 && a.y < b.y + b.h - 1 && b.y < a.y + a.h - 1) mal.push(`encimados: ${a.n} / ${b.n}`)
  }
  return mal
}
;(async () => {
  const nav = await chromium.launch(), pag = await nav.newPage({ deviceScaleFactor: 1 })
  let malas = 0
  const juntos = {}
  for (const foto of fotos) {
    await pag.setViewportSize({ width: foto.tam.VW, height: foto.tam.VH })
    await pag.setContent(`<meta charset=utf8><style>${css}body{margin:0;overflow:hidden;background:${fondo}}</style><span style="font-family:G;font-weight:500">.</span><span style="font-family:G;font-weight:700">.</span><span style="font-family:G;font-weight:900">.</span>`)
    await pag.evaluate(() => document.fonts.ready)
    for (const m of await pag.evaluate(pintar, { foto, retratos })) { malas++; (juntos[m.replace(/\d+(\.\d+)?/g, '#')] ||= []).push(foto.foto + ': ' + m) }
    await pag.screenshot({ path: path.join(dir, foto.foto + '.png') })
  }
  for (const l of Object.values(juntos)) console.log('  MAL', l[0], l.length > 1 ? `(y ${l.length - 1} más: ${l.slice(1, 9).map(x => x.split(':')[0]).join(', ')})` : '')
  console.log(fotos.length, 'imágenes, mal', malas)
  await nav.close()
  process.exit(malas ? 1 : 0)
})()
