const TOKEN = /(\/\/.*|^\s*#.*)|("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|`[^`]*`)|\b(def|return|for|in|const|public|class|static|void|int|auto|final|String|include)\b|\b(\d+)\b|([A-Za-z_]\w*)(?=\()/g
const COLORS = ['text-faint', 'text-[#a5d68a]', 'text-[#b4a7ff]', 'text-[#f5b76b]', 'text-[#6fb8ff]']

/** Tiny highlighter for the fixed snippets on this page. Not a general parser. */
export function Code({ line }: { line: string }) {
  const out = []
  let last = 0
  for (const match of line.matchAll(TOKEN)) {
    const group = match.slice(1).findIndex(Boolean)
    out.push(line.slice(last, match.index), <span key={match.index} className={COLORS[group]}>{match[0]}</span>)
    last = match.index + match[0].length
  }
  out.push(line.slice(last))
  return <>{out}</>
}

export function CodeLines({ lines, children }: { lines: string[]; children?: React.ReactNode }) {
  return (
    <div className="relative font-mono text-[11px] leading-6 sm:text-[13px]">
      {lines.map((line, i) => (
        <div key={i} className="flex">
          <span aria-hidden="true" className="w-8 shrink-0 pr-3 text-right text-faint select-none sm:w-11">{i + 1}</span>
          <code className="whitespace-pre text-zinc-300"><Code line={line} /></code>
        </div>
      ))}
      {children && <div aria-hidden="true" className="pointer-events-none absolute inset-y-0 right-0 left-8 sm:left-11">{children}</div>}
    </div>
  )
}
