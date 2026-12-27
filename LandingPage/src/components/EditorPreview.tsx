import { useEffect, useRef, useState } from 'react'
import { useInView, useReducedMotion } from 'framer-motion'
import { Loader2, Play, Terminal } from 'lucide-react'
import { SNIPPETS } from '../data/snippets'
import { CodeLines } from './Code'
import { RemoteCursor } from './RemoteCursor'
import { Avatars, PEOPLE, Window } from './Window'

export function EditorPreview() {
  const [index, setIndex] = useState(0)
  const [step, setStep] = useState(0)
  const [run, setRun] = useState<'idle' | 'running' | 'done'>('done')
  const ref = useRef<HTMLDivElement>(null)
  const visible = useInView(ref)
  const reduced = useReducedMotion()
  const timer = useRef<number>(undefined)
  const snippet = SNIPPETS[index]

  // Cursors move only while the preview is on screen and motion is allowed.
  useEffect(() => {
    if (!visible || reduced) return
    const id = window.setInterval(() => setStep((s) => s + 1), 1800)
    return () => window.clearInterval(id)
  }, [visible, reduced])

  useEffect(() => () => window.clearTimeout(timer.current), [])

  const select = (i: number) => {
    window.clearTimeout(timer.current)
    setIndex(i)
    setRun('idle')
  }
  const execute = () => {
    setRun('running')
    timer.current = window.setTimeout(() => setRun('done'), 700)
  }
  const cursor = (person: number) => {
    const line = (step * (person + 2) + person * 3) % snippet.lines.length
    return { ...PEOPLE[person], line, col: snippet.lines[line].length }
  }

  return (
    <div ref={ref}>
      <Window title={`codelink-11x.vercel.app/demo  ·  ${snippet.file}`} right={
        <>
          <Avatars />
          <button type="button" onClick={execute} disabled={run === 'running'} className="ml-2 inline-flex h-7 items-center gap-1.5 rounded-md bg-white px-3 text-xs font-semibold text-black transition hover:bg-zinc-200 disabled:opacity-60">
            {run === 'running' ? <Loader2 className="size-3 animate-spin" /> : <Play className="size-3 fill-current" />}
            <span>Run<span className="max-sm:sr-only"> Code</span></span>
          </button>
        </>
      }>
        <div className="grid md:grid-cols-[1fr_17rem]">
          <div className="min-w-0">
            <div className="h-[15rem] overflow-x-auto py-4 sm:h-[17rem]">
              <CodeLines lines={snippet.lines}>
                <RemoteCursor {...cursor(0)} />
                <RemoteCursor {...cursor(1)} />
              </CodeLines>
            </div>
            <div role="group" aria-label="Language" className="flex gap-1 overflow-x-auto border-t border-line p-2">
              {SNIPPETS.map((s, i) => (
                <button key={s.label} type="button" aria-pressed={i === index} onClick={() => select(i)}
                  className={`shrink-0 rounded-full border px-3 py-1 text-xs transition ${i === index ? 'border-white/25 bg-white/10 text-white' : 'border-transparent text-faint hover:text-white'}`}>
                  {s.label}
                </button>
              ))}
            </div>
          </div>
          <div className="min-h-40 border-t border-line bg-ink/60 p-4 md:border-t-0 md:border-l">
            <div className="mb-3 flex items-center gap-2 text-xs text-muted"><Terminal className="size-3.5" /> Output</div>
            <div role="status" className="font-mono text-xs leading-6">
              {run === 'idle' && <p className="text-faint">Press Run Code to see output.</p>}
              {run === 'running' && <p className="text-faint">running...</p>}
              {run === 'done' && (
                <>
                  {snippet.output.map((l) => <p key={l} className="text-mint">{l}</p>)}
                  <p className="mt-2 text-faint">exit code 0</p>
                </>
              )}
            </div>
          </div>
        </div>
      </Window>
      <p className="mt-3 text-center text-xs text-faint">Interactive illustration. Pick a language and press Run; output here is sample data.</p>
    </div>
  )
}
